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
    @Published var status: SyncStatus = .idle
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

    private static let lookbackDays = 30

    private var quantityTypes: [HKQuantityType] {
        [
            HKQuantityType(.bodyMass),
            HKQuantityType(.bodyFatPercentage),
            HKQuantityType(.leanBodyMass),
        ]
    }

    func start() async {
        apply(BodyExportStore.read())
        guard HKHealthStore.isHealthDataAvailable() else {
            status = .failed("Health data is not available on this device.")
            return
        }
        do {
            try await store.requestAuthorization(toShare: [], read: Set(quantityTypes))
        } catch {
            status = .failed(error.localizedDescription)
            return
        }
        registerUnlockObserver()
        await registerObserversIfNeeded()
        await export()
    }

    func syncNow() async {
        await export()
    }

    private func registerObserversIfNeeded() async {
        guard !didRegisterObservers else { return }
        didRegisterObservers = true
        for type in quantityTypes {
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

    private func handleObserver(error: Error?, completion: @escaping HKObserverQueryCompletionHandler) {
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
        Task {
            await export()
            completion()
        }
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

    private func export() async {
        if !UIApplication.shared.isProtectedDataAvailable {
            status = .waitingForUnlock
            return
        }
        status = .syncing
        do {
            let start = Calendar.current.date(byAdding: .day, value: -Self.lookbackDays, to: .now) ?? .now
            let predicate = HKQuery.predicateForSamples(withStart: start, end: .now, options: .strictStartDate)
            let mass = try await quantitySamples(HKQuantityType(.bodyMass), predicate: predicate)
            let fat = try await quantitySamples(HKQuantityType(.bodyFatPercentage), predicate: predicate)
            let lean = try await quantitySamples(HKQuantityType(.leanBodyMass), predicate: predicate)

            let payload = BodyExport(
                schemaVersion: 1,
                exportedAt: .now,
                source: "caliper",
                samples: .init(
                    bodyMass: mass.map {
                        .init(
                            start: $0.startDate,
                            kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)),
                            source: $0.sourceRevision.source.name
                        )
                    },
                    bodyFatPercentage: fat.map {
                        .init(
                            start: $0.startDate,
                            ratio: $0.quantity.doubleValue(for: .percent()),
                            source: $0.sourceRevision.source.name
                        )
                    },
                    leanBodyMass: lean.map {
                        .init(
                            start: $0.startDate,
                            kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)),
                            source: $0.sourceRevision.source.name
                        )
                    }
                )
            )
            try BodyExportStore.write(payload)
            apply(payload)
            status = .watching
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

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
