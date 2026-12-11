import Foundation
import HealthKit

/// Mirrors the food log into Apple Health so Whoop and other apps see it.
///
/// Every entry becomes up to four dietary samples (zero values are skipped), each tagged with a
/// sync identifier `caliper.food.<day>.<entry id>.<nutrient>`. A ledger remembers what was
/// written; reconciling a window of days saves new or changed values and deletes samples whose
/// entry (or value) is gone. The sync version is the save time, so it always increases, even
/// after a reinstall wipes the ledger.
actor FoodHealthWriter {
    static let shared = FoodHealthWriter()

    enum Nutrient: String, CaseIterable, Sendable {
        case energy, protein, carbs, fat

        var type: HKQuantityType {
            switch self {
            case .energy: HKQuantityType(.dietaryEnergyConsumed)
            case .protein: HKQuantityType(.dietaryProtein)
            case .carbs: HKQuantityType(.dietaryCarbohydrates)
            case .fat: HKQuantityType(.dietaryFatTotal)
            }
        }

        var unit: HKUnit { self == .energy ? .kilocalorie() : .gram() }

        func value(in nutrients: Nutrients) -> Double {
            switch self {
            case .energy: nutrients.kcal
            case .protein: nutrients.protein
            case .carbs: nutrients.carbs
            case .fat: nutrients.fat
            }
        }
    }

    static var shareTypes: Set<HKSampleType> { Set(Nutrient.allCases.map(\.type)) }

    enum Outcome: Equatable, Sendable {
        case synced(written: Int, deleted: Int)
        case notAllowed
        case failed(String)
    }

    private let store = HKHealthStore()
    private let ledgerKey = "food.health.ledger"  // sync id -> rounded value

    func reconcile(entries: [FoodEntry], days: Set<String>, library: FoodLibrary) async -> Outcome {
        guard Nutrient.allCases.allSatisfy({ store.authorizationStatus(for: $0.type) == .sharingAuthorized }) else {
            return .notAllowed
        }
        var ledger = UserDefaults.standard.dictionary(forKey: ledgerKey) as? [String: Double] ?? [:]

        var desired: [String: (sample: HKQuantitySample, value: Double)] = [:]
        let version = Int(Date().timeIntervalSince1970)
        for entry in entries where days.contains(entry.date) {
            guard let nutrients = entry.nutrients(in: library),
                  let start = Prague.date(day: entry.date, time: entry.time) else { continue }
            for spec in Nutrient.allCases {
                let value = (spec.value(in: nutrients) * 10).rounded() / 10
                guard value > 0 else { continue }
                let syncID = "caliper.food.\(entry.date).\(entry.id).\(spec.rawValue)"
                let sample = HKQuantitySample(
                    type: spec.type,
                    quantity: HKQuantity(unit: spec.unit, doubleValue: value),
                    start: start,
                    end: start,
                    metadata: [
                        HKMetadataKeySyncIdentifier: syncID,
                        HKMetadataKeySyncVersion: version,
                        HKMetadataKeyFoodType: entry.label,
                    ]
                )
                desired[syncID] = (sample, value)
            }
        }

        let inWindow = ledger.keys.filter { key in days.contains(where: { key.hasPrefix("caliper.food.\($0).") }) }
        let stale = inWindow.filter { desired[$0] == nil }
        let changed = desired.filter { ledger[$0.key] != $0.value.value }

        do {
            if !changed.isEmpty {
                try await store.save(changed.map(\.value.sample))
                for (id, item) in changed { ledger[id] = item.value }
            }
            if !stale.isEmpty {
                for spec in Nutrient.allCases {
                    let ids = stale.filter { $0.hasSuffix(".\(spec.rawValue)") }
                    guard !ids.isEmpty else { continue }
                    let predicate = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeySyncIdentifier, allowedValues: ids)
                    _ = try await store.deleteObjects(of: spec.type, predicate: predicate)
                }
                for id in stale { ledger[id] = nil }
            }
        } catch {
            UserDefaults.standard.set(ledger, forKey: ledgerKey)
            return .failed(error.localizedDescription)
        }

        // Forget ledger rows older than the window we keep reconciling; Health keeps the samples.
        if let oldest = days.min() {
            ledger = ledger.filter { key, _ in
                let day = key.split(separator: ".").dropFirst(2).first.map(String.init) ?? ""
                return day >= oldest
            }
        }
        UserDefaults.standard.set(ledger, forKey: ledgerKey)
        return .synced(written: changed.count, deleted: stale.count)
    }
}
