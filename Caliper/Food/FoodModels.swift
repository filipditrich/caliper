import Foundation

/// Food data shared with the Mac (`scripts/food.py` in the fitness repo). The JSON shape is the
/// contract: snake_case keys, nutrition per 100 g, one entry per file. Totals are always computed
/// from items and never stored, exactly like the Python side.

struct Nutrients: Equatable, Sendable {
    var kcal = 0.0
    var protein = 0.0
    var carbs = 0.0
    var fat = 0.0

    static let zero = Nutrients()

    static func + (lhs: Nutrients, rhs: Nutrients) -> Nutrients {
        Nutrients(kcal: lhs.kcal + rhs.kcal, protein: lhs.protein + rhs.protein,
                  carbs: lhs.carbs + rhs.carbs, fat: lhs.fat + rhs.fat)
    }

    func scaled(_ factor: Double) -> Nutrients {
        Nutrients(kcal: kcal * factor, protein: protein * factor, carbs: carbs * factor, fat: fat * factor)
    }
}

struct Per100g: Codable, Equatable, Sendable {
    var kcal: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double

    var nutrients: Nutrients { Nutrients(kcal: kcal, protein: proteinG, carbs: carbsG, fat: fatG) }

    enum CodingKeys: String, CodingKey {
        case kcal
        case proteinG = "protein_g"
        case carbsG = "carbs_g"
        case fatG = "fat_g"
    }
}

struct Food: Codable, Equatable, Sendable {
    var name: String
    var per100g: Per100g?
    var servingG: Double?
    var source: String?

    enum CodingKeys: String, CodingKey {
        case name
        case per100g = "per_100g"
        case servingG = "serving_g"
        case source
    }
}

struct ItemRef: Codable, Equatable, Hashable, Sendable {
    var food: String
    var g: Double
}

struct Meal: Codable, Equatable, Sendable {
    var name: String
    var items: [ItemRef]
    var notes: String?
}

struct Habit: Codable, Equatable, Sendable {
    var name: String
    var items: [ItemRef]
    var schedule: String?
    var notes: String?

    /// Mirrors `habit_due` in food.py: weekday habits rest on weekends, as-needed never nags.
    func isDue(on date: Date, calendar: Calendar) -> Bool {
        switch schedule ?? "daily" {
        case "weekdays": return !calendar.isDateInWeekend(date)
        case "daily": return true
        default: return false
        }
    }
}

struct FoodLibrary: Codable, Equatable, Sendable {
    var schemaVersion: Int
    var foods: [String: Food]
    var meals: [String: Meal]
    var habits: [String: Habit]

    static let empty = FoodLibrary(schemaVersion: 1, foods: [:], meals: [:], habits: [:])

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case foods, meals, habits
    }
}

struct AdhocRow: Codable, Equatable, Sendable {
    var name: String
    var kcal: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double

    enum CodingKeys: String, CodingKey {
        case name, kcal
        case proteinG = "protein_g"
        case carbsG = "carbs_g"
        case fatG = "fat_g"
    }
}

struct FoodEntry: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var date: String  // yyyy-MM-dd, Europe/Prague
    var time: String  // HH:mm
    var label: String
    var basis: String
    var meal: String?
    var habit: String?
    var items: [ItemRef]?
    var adhoc: [AdhocRow]?
    var scale: Double?
    var notes: String?
    var source: String?

    /// nil when an item points at a food the library does not have (or has no values for);
    /// the caller shows that instead of silently counting it as zero.
    func nutrients(in library: FoodLibrary) -> Nutrients? {
        var total = Nutrients.zero
        for item in items ?? [] {
            guard let per = library.foods[item.food]?.per100g else { return nil }
            total = total + per.nutrients.scaled(item.g / 100)
        }
        for row in adhoc ?? [] {
            total = total + Nutrients(kcal: row.kcal, protein: row.proteinG, carbs: row.carbsG, fat: row.fatG)
        }
        return total.scaled(scale ?? 1)
    }
}

enum Prague {
    static let timeZone = TimeZone(identifier: "Europe/Prague")!

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.firstWeekday = 2
        return calendar
    }

    private static func formatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter
    }

    static func dayString(_ date: Date) -> String { formatter("yyyy-MM-dd").string(from: date) }
    static func timeString(_ date: Date) -> String { formatter("HH:mm").string(from: date) }

    /// Start time of an entry; falls back to the start of its day if the time is malformed.
    static func date(day: String, time: String) -> Date? {
        formatter("yyyy-MM-dd HH:mm").date(from: "\(day) \(time)")
            ?? formatter("yyyy-MM-dd").date(from: day)
    }

    static func slug(_ text: String) -> String {
        text.lowercased()
            .map { $0.isLetter || $0.isNumber ? String($0) : " " }
            .joined()
            .split(separator: " ")
            .joined(separator: "-")
    }
}
