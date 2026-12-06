import Foundation

struct BodyExport: Codable, Equatable, Sendable {
    var schemaVersion: Int
    var exportedAt: Date
    var source: String
    var samples: Samples

    struct Samples: Codable, Equatable, Sendable {
        var bodyMass: [MassSample]
        var bodyFatPercentage: [RatioSample]
        var leanBodyMass: [MassSample]

        enum CodingKeys: String, CodingKey {
            case bodyMass = "body_mass"
            case bodyFatPercentage = "body_fat_percentage"
            case leanBodyMass = "lean_body_mass"
        }
    }

    struct MassSample: Codable, Equatable, Sendable {
        var start: Date
        var kg: Double
        var source: String?
    }

    struct RatioSample: Codable, Equatable, Sendable {
        var start: Date
        var ratio: Double
        var source: String?
    }

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case exportedAt = "exported_at"
        case source
        case samples
    }
}

enum BodyExportStore {
    static let fileName = "caliper-body.json"

    static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    static func write(_ export: BodyExport) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(export)
        try data.write(to: fileURL, options: .atomic)
        return data
    }

    static func read() -> BodyExport? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(BodyExport.self, from: Data(contentsOf: fileURL))
    }
}
