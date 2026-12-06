import Foundation

/// Copies export files into Caliper's iCloud Drive container so they reach the Mac without a
/// manual share. On the Mac they appear in iCloud Drive → Caliper, i.e.
/// `~/Library/Mobile Documents/iCloud~me~ditrich~caliper/Documents/`.
///
/// The local Documents copy stays the source of truth; a missing iCloud account only means the
/// mirror is skipped.
actor CloudMirror {
    static let shared = CloudMirror()
    static let containerID = "iCloud.me.ditrich.caliper"

    enum State: Equatable, Sendable {
        case unavailable
        case mirrored(Date)
        case failed(String)
    }

    private var documentsURL: URL?

    func write(_ data: Data, fileName: String) -> State {
        guard let documents = resolveDocuments() else { return .unavailable }
        let target = documents.appendingPathComponent(fileName)
        var coordinationError: NSError?
        var writeError: Error?
        NSFileCoordinator().coordinate(writingItemAt: target, options: .forReplacing, error: &coordinationError) { url in
            do {
                try data.write(to: url, options: .atomic)
            } catch {
                writeError = error
            }
        }
        if let error = coordinationError ?? writeError {
            return .failed(error.localizedDescription)
        }
        return .mirrored(.now)
    }

    private func resolveDocuments() -> URL? {
        if let documentsURL { return documentsURL }
        // Blocking call; this actor keeps it off the main thread.
        guard let container = FileManager.default.url(forUbiquityContainerIdentifier: Self.containerID) else {
            return nil
        }
        let documents = container.appendingPathComponent("Documents", isDirectory: true)
        try? FileManager.default.createDirectory(at: documents, withIntermediateDirectories: true)
        documentsURL = documents
        return documents
    }
}
