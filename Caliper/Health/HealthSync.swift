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
    @Published var exportURL = BodyExportStore.fileURL

    private let store = HKHealthStore()
    private var didRegisterObservers = false
    private var unlockObserver: NSObjectProtocol?
    private var pendingObserverCompletions: [HKObserverQueryCompletionHandler] = []
    private var exportTask: Task<Void, Never>?
    private var needsAnotherExport = false

    private static let lookbackDays = 30

    private static let bodyTypes: [HKQuantityType] = [
        HKQuantityType(.bodyMass),
        HKQuantityType(.bodyFatPercentage),
        HKQuantityType(.leanBodyMass),
    ]

    private init() {
        apply(BodyExportStore.read())
    }

    /// Foreground entry point: asks for Health access (read body comp, write the food log),
    /// then observes and exports.
    func start() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            status = .failed("Health data is not available on this device.")
            return
        }
        do {
            try await store.requestAuthorization(toShare: FoodHealthWriter.shareTypes, read: Set(Self.bodyTypes))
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
        // Builds up to 2026-12 observed dietary types (Cal AI); the registration outlives the app
        // version, and Caliper now writes those types itself, so stop being woken by them.
        for type in FoodHealthWriter.shareTypes {
            try? await store.disableBackgroundDelivery(for: type)
        }
        for type in Self.bodyTypes {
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
        // A background wake is also a chance to push food entries logged on the Mac to Health.
        await FoodStore.shared.refresh()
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

    /// Several observers fire together after one weigh-in (mass, fat, lean); coalesce them. A request that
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
            let start = Prague.calendar.date(
                byAdding: .day,
                value: -Self.lookbackDays,
                to: Prague.calendar.startOfDay(for: .now)
            ) ?? .now

            let body = try await bodyExport(since: start)
            let bodyData = try BodyExportStore.write(body)
            apply(body)

            cloud = await CloudMirror.shared.write(bodyData, fileName: BodyExportStore.fileName)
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
}
