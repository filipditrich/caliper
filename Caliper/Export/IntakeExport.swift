import Foundation

/// Food logged into Apple Health by other apps (Cal AI, etc.), as daily totals and raw entries.
///
/// `days` are Europe/Prague calendar days. Totals come from HealthKit statistics, which
/// de-duplicate overlapping sources by the user's Health source priority. `entries` are the raw
/// samples for context (food name, time, writing app) and are not meant to be summed by hand.
struct IntakeExport: Codable, Equatable, Sendable {
    var schemaVersion: Int
    var exportedAt: Date
    var source: String
    var timeZone: String
    var days: [Day]
    var entries: [Entry]

    struct Day: Codable, Equatable, Sendable {
        var date: String
        var energyKcal: Double?
        var proteinG: Double?
        var carbsG: Double?
        var fatG: Double?

        enum CodingKeys: String, CodingKey {
            case date
            case energyKcal = "energy_kcal"
            case proteinG = "protein_g"
            case carbsG = "carbs_g"
            case fatG = "fat_g"
        }
    }

    struct Entry: Codable, Equatable, Sendable {
        var start: Date
        var nutrient: String
        var value: Double
        var unit: String
        var food: String?
        var source: String?
    }

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case exportedAt = "exported_at"
        case source
        case timeZone = "time_zone"
        case days
        case entries
    }
}

enum IntakeExportStore {
    static let fileName = "caliper-intake.json"

    static var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)
    }

    static func write(_ export: IntakeExport) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(export)
        try data.write(to: fileURL, options: .atomic)
        return data
    }

    static func read() -> IntakeExport? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(IntakeExport.self, from: Data(contentsOf: fileURL))
    }
}
