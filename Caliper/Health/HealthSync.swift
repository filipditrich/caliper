import HealthKit
import SwiftUI
import UIKit

enum SyncStatus: Equatable {
    case idle
    case watching
    case waitingForUnlock
    case syncing
    case failed(String)

    var label: String {
        switch self {
        case .idle: "idle"
        case .watching: "watching"
        case .waitingForUnlock: "waiting for unlock"
        case .syncing: "syncing"
        case .failed(let message): message
        }
    }
}

@MainActor
final class HealthSync: ObservableObject {
    static let shared = HealthSync()

    @Published var status: SyncStatus = .idle
    @Published var cloud: CloudMirror.State = .unavailable
    @Published var latestMassKg: Double?
    @Published var latestFatRatio: Double?
    @Published var latestLeanKg: Double?
    @Published var latestSource: String?
    @Published var exportedAt: Date?
    @Published var massCount = 0
    @Published var fatCount = 0
    @Published var leanCount = 0
    @Published var today: IntakeExport.Day?
    @Published var intakeDays = 0
    @Published var exportURL = BodyExportStore.fileURL
    @Published var intakeURL = IntakeExportStore.fileURL

    private let store = HKHealthStore()
    private var didRegisterObservers = false
    private var unlockObserver: NSObjectProtocol?
    private var pendingObserverCompletions: [HKObserverQueryCompletionHandler] = []
    private var exportTask: Task<Void, Never>?
    private var needsAnotherExport = false

    private static let lookbackDays = 30
    private static let prague = TimeZone(identifier: "Europe/Prague")!

    private static let bodyTypes: [HKQuantityType] = [
        HKQuantityType(.bodyMass),
        HKQuantityType(.bodyFatPercentage),
        HKQuantityType(.leanBodyMass),
    ]

    private struct Nutrient {
        let type: HKQuantityType
        let key: String
        let unit: HKUnit
        let unitLabel: String
    }

    private static let nutrients: [Nutrient] = [
        .init(type: HKQuantityType(.dietaryEnergyConsumed), key: "energy", unit: .kilocalorie(), unitLabel: "kcal"),
        .init(type: HKQuantityType(.dietaryProtein), key: "protein", unit: .gram(), unitLabel: "g"),
        .init(type: HKQuantityType(.dietaryCarbohydrates), key: "carbs", unit: .gram(), unitLabel: "g"),
        .init(type: HKQuantityType(.dietaryFatTotal), key: "fat", unit: .gram(), unitLabel: "g"),
    ]

    private static var observedTypes: [HKQuantityType] {
        bodyTypes + nutrients.map(\.type)
    }

    private init() {
        apply(BodyExportStore.read())
        apply(IntakeExportStore.read())
    }

    /// Foreground entry point: asks for Health access, then observes and exports.
    func start() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            status = .failed("Health data is not available on this device.")
            return
        }
        do {
            try await store.requestAuthorization(toShare: [], read: Set(Self.observedTypes))
        } catch {
            status = .failed(error.localizedDescription)
            return
        }
        await startObserving()
        await export()
    }

    /// Launch entry point, including background relaunches. Never prompts.
    func startObserving() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        registerUnlockObserver()
        await registerObserversIfNeeded()
    }

    func syncNow() async {
        await export()
    }

    private func registerObserversIfNeeded() async {
        guard !didRegisterObservers else { return }
        didRegisterObservers = true
        for type in Self.observedTypes {
            do {
                try await store.enableBackgroundDelivery(for: type, frequency: .immediate)
            } catch {
                status = .failed(error.localizedDescription)
            }
            let query = HKObserverQuery(sampleType: type, predicate: nil) { [weak self] _, completion, error in
                Task { @MainActor in
                    guard let self else {
                        completion()
                        return
                    }
                    await self.handleObserver(error: error, completion: completion)
                }
            }
            store.execute(query)
        }
    }

    private func handleObserver(error: Error?, completion: @escaping HKObserverQueryCompletionHandler) async {
        if let error {
            status = .failed(error.localizedDescription)
            completion()
            return
        }
        if !UIApplication.shared.isProtectedDataAvailable {
            pendingObserverCompletions.append(completion)
            status = .waitingForUnlock
            return
        }
        await export()
        completion()
    }

    private func registerUnlockObserver() {
        guard unlockObserver == nil else { return }
        unlockObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.protectedDataDidBecomeAvailableNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.handleUnlock()
            }
        }
    }

    private func handleUnlock() async {
        let completions = pendingObserverCompletions
        pendingObserverCompletions.removeAll()
        await export()
        completions.forEach { $0() }
    }

    /// Several observers fire together after one Cal AI meal; coalesce them. A request that
    /// arrives mid-export triggers one more pass so the newest sample is never left out.
    private func export() async {
        if let exportTask {
            needsAnotherExport = true
            await exportTask.value
            return
        }
        let task = Task {
            repeat {
                needsAnotherExport = false
                await performExport()
            } while needsAnotherExport
        }
        exportTask = task
        await task.value
        exportTask = nil
    }

    private func performExport() async {
        if !UIApplication.shared.isProtectedDataAvailable {
            status = .waitingForUnlock
            return
        }
        status = .syncing
        do {
            let start = Self.pragueCalendar.date(
                byAdding: .day,
                value: -Self.lookbackDays,
                to: Self.pragueCalendar.startOfDay(for: .now)
            ) ?? .now

            let body = try await bodyExport(since: start)
            let bodyData = try BodyExportStore.write(body)
            apply(body)

            let intake = try await intakeExport(since: start)
            let intakeData = try IntakeExportStore.write(intake)
            apply(intake)

            let mirror = CloudMirror.shared
            let bodyState = await mirror.write(bodyData, fileName: BodyExportStore.fileName)
            let intakeState = await mirror.write(intakeData, fileName: IntakeExportStore.fileName)
            cloud = intakeState == .unavailable ? bodyState : intakeState
            status = .watching
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

    // MARK: Body

    private func bodyExport(since start: Date) async throws -> BodyExport {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now, options: .strictStartDate)
        let mass = try await quantitySamples(HKQuantityType(.bodyMass), predicate: predicate)
        let fat = try await quantitySamples(HKQuantityType(.bodyFatPercentage), predicate: predicate)
        let lean = try await quantitySamples(HKQuantityType(.leanBodyMass), predicate: predicate)
        return BodyExport(
            schemaVersion: 1,
            exportedAt: .now,
            source: "caliper",
            samples: .init(
                bodyMass: mass.map {
                    .init(start: $0.startDate, kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)), source: $0.sourceRevision.source.name)
                },
                bodyFatPercentage: fat.map {
                    .init(start: $0.startDate, ratio: $0.quantity.doubleValue(for: .percent()), source: $0.sourceRevision.source.name)
                },
                leanBodyMass: lean.map {
                    .init(start: $0.startDate, kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)), source: $0.sourceRevision.source.name)
                }
            )
        )
    }

    // MARK: Intake

    private static var pragueCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = prague
        return calendar
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = pragueCalendar
        formatter.timeZone = prague
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private func intakeExport(since start: Date) async throws -> IntakeExport {
        var totals: [String: [String: Double]] = [:]  // day -> nutrient key -> value
        var entries: [IntakeExport.Entry] = []
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now, options: .strictStartDate)

        for nutrient in Self.nutrients {
            for (day, value) in try await dailySums(nutrient.type, unit: nutrient.unit, since: start) {
                totals[day, default: [:]][nutrient.key] = value
            }
            for sample in try await quantitySamples(nutrient.type, predicate: predicate) {
                entries.append(.init(
                    start: sample.startDate,
                    nutrient: nutrient.key,
                    value: sample.quantity.doubleValue(for: nutrient.unit),
                    unit: nutrient.unitLabel,
                    food: sample.metadata?[HKMetadataKeyFoodType] as? String,
                    source: sample.sourceRevision.source.name
                ))
            }
        }

        let days = totals.keys.sorted(by: >).map { day in
            let values = totals[day] ?? [:]
            return IntakeExport.Day(
                date: day,
                energyKcal: values["energy"].map(Self.round1),
                proteinG: values["protein"].map(Self.round1),
                carbsG: values["carbs"].map(Self.round1),
                fatG: values["fat"].map(Self.round1)
            )
        }
        entries.sort { $0.start > $1.start }

        return IntakeExport(
            schemaVersion: 1,
            exportedAt: .now,
            source: "caliper",
            timeZone: Self.prague.identifier,
            days: days,
            entries: entries
        )
    }

    /// Source-deduplicated daily sums on Prague day boundaries. Days with no samples are absent.
    private func dailySums(_ type: HKQuantityType, unit: HKUnit, since start: Date) async throws -> [(String, Double)] {
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: type, predicate: HKQuery.predicateForSamples(withStart: start, end: .now)),
            options: .cumulativeSum,
            anchorDate: start,
            intervalComponents: DateComponents(day: 1)
        )
        let collection = try await descriptor.result(for: store)
        var result: [(String, Double)] = []
        collection.enumerateStatistics(from: start, to: .now) { statistics, _ in
            guard let sum = statistics.sumQuantity() else { return }
            result.append((Self.dayFormatter.string(from: statistics.startDate), sum.doubleValue(for: unit)))
        }
        return result
    }

    private static func round1(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }

    // MARK: Shared

    private func quantitySamples(_ type: HKQuantityType, predicate: NSPredicate) async throws -> [HKQuantitySample] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: type, predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try await descriptor.result(for: store)
    }

    private func apply(_ payload: BodyExport?) {
        guard let payload else { return }
        exportedAt = payload.exportedAt
        massCount = payload.samples.bodyMass.count
        fatCount = payload.samples.bodyFatPercentage.count
        leanCount = payload.samples.leanBodyMass.count
        latestMassKg = payload.samples.bodyMass.first?.kg
        latestFatRatio = payload.samples.bodyFatPercentage.first?.ratio
        latestLeanKg = payload.samples.leanBodyMass.first?.kg
        latestSource = payload.samples.bodyMass.first?.source
            ?? payload.samples.bodyFatPercentage.first?.source
            ?? payload.samples.leanBodyMass.first?.source
        exportURL = BodyExportStore.fileURL
    }

    private func apply(_ payload: IntakeExport?) {
        guard let payload else { return }
        let todayKey = Self.dayFormatter.string(from: .now)
        today = payload.days.first { $0.date == todayKey }
        intakeDays = payload.days.count
        intakeURL = IntakeExportStore.fileURL
    }
}
