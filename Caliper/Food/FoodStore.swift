import Foundation
import SwiftUI
import UIKit

/// The food log as the UI sees it: the library, the selected day's entries, and the state of the
/// iCloud files and the Apple Health mirror.
@MainActor
final class FoodStore: ObservableObject {
    static let shared = FoodStore()

    static let proteinTarget = 140.0...160.0
    private static let healthWindowDays = 7

    @Published private(set) var library = FoodLibrary.empty
    @Published private(set) var entries: [FoodEntry] = []
    @Published private(set) var pendingDownloads = 0
    @Published private(set) var filesError: String?
    @Published private(set) var health: FoodHealthWriter.Outcome?
    @Published var day = Date()

    private let files = FoodFiles.shared
    private var query: NSMetadataQuery?
    private var observers: [NSObjectProtocol] = []
    private var reloadTask: Task<Void, Never>?

    private init() {}

    var dayString: String { Prague.dayString(day) }
    var isToday: Bool { dayString == Prague.dayString(.now) }

    var totals: Nutrients {
        entries.reduce(.zero) { $0 + ($1.nutrients(in: library) ?? .zero) }
    }

    /// Entries whose food is missing from the library; their totals are left out and flagged.
    var unresolved: [FoodEntry] { entries.filter { $0.nutrients(in: library) == nil } }

    var habitsShown: [(id: String, habit: Habit, done: Bool)] {
        let done = Set(entries.compactMap(\.habit))
        return library.habits
            .sorted { $0.value.name < $1.value.name }
            .filter { done.contains($0.key) || $0.value.isDue(on: day, calendar: Prague.calendar) }
            .map { ($0.key, $0.value, done.contains($0.key)) }
    }

    /// Watches the iCloud folder while the app runs, so entries logged on the Mac show up (and
    /// reach Apple Health) within seconds.
    func startWatching() {
        guard query == nil else { return }
        let query = NSMetadataQuery()
        query.searchScopes = [NSMetadataQueryUbiquitousDocumentsScope]
        query.predicate = NSPredicate(format: "%K LIKE[c] '*.json'", NSMetadataItemFSNameKey)
        for name in [Notification.Name.NSMetadataQueryDidFinishGathering, .NSMetadataQueryDidUpdate] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: query, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.scheduleRefresh() }
            })
        }
        query.start()
        self.query = query
    }

    func scheduleRefresh() {
        reloadTask?.cancel()
        reloadTask = Task {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await refresh()
        }
    }

    func refresh() async {
        do {
            library = try await files.library()
            let loaded = try await files.entries(day: dayString)
            entries = loaded.entries
            pendingDownloads = loaded.pending
            filesError = nil
        } catch {
            filesError = error.localizedDescription
            return
        }
        await syncHealth()
    }

    func select(day newDay: Date) {
        day = newDay
        Task { await refresh() }
    }

    func logHabit(_ id: String) async {
        guard let habit = library.habits[id] else { return }
        await add(label: habit.name, time: .now, basis: "label", meal: nil, habit: id, items: habit.items, adhoc: nil, scale: nil)
    }

    func add(label: String, time: Date, basis: String, meal: String?, habit: String?,
             items: [ItemRef]?, adhoc: [AdhocRow]?, scale: Double?) async {
        let date = Prague.dayString(isToday ? time : day)
        let hhmm = Prague.timeString(time)
        do {
            let taken = try await files.existingIDs(day: date)
            let base = "\(hhmm.replacingOccurrences(of: ":", with: ""))-\(Prague.slug(label))"
            var id = base
            var n = 2
            while taken.contains(id) {
                id = "\(base)-\(n)"
                n += 1
            }
            let entry = FoodEntry(id: id, date: date, time: hhmm, label: label, basis: basis, meal: meal,
                                  habit: habit, items: items, adhoc: adhoc, scale: scale, notes: nil, source: "caliper")
            try await files.write(entry)
        } catch {
            filesError = error.localizedDescription
        }
        await refresh()
    }

    func delete(_ entry: FoodEntry) async {
        do {
            try await files.delete(entry)
        } catch {
            filesError = error.localizedDescription
        }
        await refresh()
    }

    /// Writes the last week of entries to Apple Health. Also called from background wakes.
    func syncHealth() async {
        guard UIApplication.shared.isProtectedDataAvailable else { return }
        let calendar = Prague.calendar
        let today = calendar.startOfDay(for: .now)
        let days = (0..<Self.healthWindowDays).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
            .map(Prague.dayString)
        var all: [FoodEntry] = []
        for day in days {
            guard let loaded = try? await files.entries(day: day) else { return }
            // A day with files still downloading would look like deletions; skip the whole sync.
            if loaded.pending > 0 { return }
            all += loaded.entries
        }
        health = await FoodHealthWriter.shared.reconcile(entries: all, days: Set(days), library: library)
    }
}
