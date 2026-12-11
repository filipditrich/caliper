import Foundation

/// File access to `iCloud Drive/Caliper/food/`, shared with the Mac. Every read and write goes
/// through NSFileCoordinator so iCloud never sees a half-written file. Runs off the main thread.
///
/// Ownership keeps sync conflict-free: the Mac writes `library.json`; each entry is its own file
/// under `log/<day>/`, created by whichever device logged it.
actor FoodFiles {
    static let shared = FoodFiles()

    enum FilesError: LocalizedError {
        case noICloud
        var errorDescription: String? { "iCloud Drive is off (sign in to iCloud, enable iCloud Drive)" }
    }

    private var rootURL: URL?
    private let decoder = JSONDecoder()
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return encoder
    }()

    func root() throws -> URL {
        if let rootURL { return rootURL }
        guard let container = FileManager.default.url(forUbiquityContainerIdentifier: CloudMirror.containerID) else {
            throw FilesError.noICloud
        }
        let root = container.appendingPathComponent("Documents/food", isDirectory: true)
        try FileManager.default.createDirectory(at: root.appendingPathComponent("log"), withIntermediateDirectories: true)
        rootURL = root
        return root
    }

    func library() throws -> FoodLibrary {
        let url = try root().appendingPathComponent("library.json")
        guard let data = try readIfDownloaded(url) else { return .empty }
        return try decoder.decode(FoodLibrary.self, from: data)
    }

    /// Entries of one day. Files iCloud has not downloaded yet are requested and counted in
    /// `pending`, so the UI can say the day may be incomplete instead of showing a wrong total.
    func entries(day: String) throws -> (entries: [FoodEntry], pending: Int) {
        let folder = try root().appendingPathComponent("log/\(day)", isDirectory: true)
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else {
            return ([], 0)
        }
        var entries: [FoodEntry] = []
        var pending = 0
        for name in names {
            if name.hasPrefix("."), name.hasSuffix(".json.icloud") {
                let real = String(name.dropFirst().dropLast(".icloud".count))
                try? FileManager.default.startDownloadingUbiquitousItem(at: folder.appendingPathComponent(real))
                pending += 1
            } else if name.hasSuffix(".json"), !name.hasPrefix(".") {
                guard let data = try readIfDownloaded(folder.appendingPathComponent(name)) else {
                    pending += 1
                    continue
                }
                if let entry = try? decoder.decode(FoodEntry.self, from: data) {
                    entries.append(entry)
                }
            }
        }
        entries.sort { ($0.time, $0.id) < ($1.time, $1.id) }
        return (entries, pending)
    }

    func write(_ entry: FoodEntry) throws {
        let folder = try root().appendingPathComponent("log/\(entry.date)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try encoder.encode(entry)
        try coordinate(writing: folder.appendingPathComponent("\(entry.id).json"), options: .forReplacing) { url in
            try data.write(to: url, options: .atomic)
        }
    }

    func delete(_ entry: FoodEntry) throws {
        let url = try root().appendingPathComponent("log/\(entry.date)/\(entry.id).json")
        try coordinate(writing: url, options: .forDeleting) { url in
            try FileManager.default.removeItem(at: url)
        }
    }

    /// Ids already used on that day, so new ids never collide with a Mac-written file.
    func existingIDs(day: String) throws -> Set<String> {
        let folder = try root().appendingPathComponent("log/\(day)", isDirectory: true)
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        return Set(names.map { name in
            var id = name
            if id.hasPrefix("."), id.hasSuffix(".icloud") { id = String(id.dropFirst().dropLast(".icloud".count)) }
            return id.hasSuffix(".json") ? String(id.dropLast(".json".count)) : id
        })
    }

    private func readIfDownloaded(_ url: URL) throws -> Data? {
        let values = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
        if let status = values?.ubiquitousItemDownloadingStatus, status == .notDownloaded {
            try? FileManager.default.startDownloadingUbiquitousItem(at: url)
            return nil
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        var result: Data?
        try coordinate(reading: url) { url in result = try Data(contentsOf: url) }
        return result
    }

    private func coordinate(reading url: URL, _ body: (URL) throws -> Void) throws {
        var coordinationError: NSError?
        var bodyError: Error?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordinationError) { url in
            do { try body(url) } catch { bodyError = error }
        }
        if let error = coordinationError ?? bodyError { throw error }
    }

    private func coordinate(writing url: URL, options: NSFileCoordinator.WritingOptions, _ body: (URL) throws -> Void) throws {
        var coordinationError: NSError?
        var bodyError: Error?
        NSFileCoordinator().coordinate(writingItemAt: url, options: options, error: &coordinationError) { url in
            do { try body(url) } catch { bodyError = error }
        }
        if let error = coordinationError ?? bodyError { throw error }
    }
}
