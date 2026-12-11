import SwiftUI

struct FoodView: View {
    @ObservedObject var store: FoodStore
    @State private var showingLog = false

    var body: some View {
        NavigationStack {
            List {
                Section { summary }
                if !store.habitsShown.isEmpty {
                    Section("Habits") { habits }
                }
                Section(store.entries.isEmpty ? "Nothing logged" : "Logged") {
                    ForEach(store.entries) { entry in
                        EntryRow(entry: entry, nutrients: entry.nutrients(in: store.library))
                    }
                    .onDelete { offsets in
                        let doomed = offsets.map { store.entries[$0] }
                        Task { for entry in doomed { await store.delete(entry) } }
                    }
                }
                Section { status }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }
                        .disabled(store.isToday)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingLog = true } label: { Image(systemName: "plus") }
                        .disabled(store.library.foods.isEmpty && store.library.meals.isEmpty)
                }
            }
            .refreshable { await store.refresh() }
            .sheet(isPresented: $showingLog) {
                LogSheet(store: store)
            }
        }
    }

    private var title: String {
        store.isToday ? "Today" : store.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    private func shift(_ days: Int) {
        guard let next = Prague.calendar.date(byAdding: .day, value: days, to: store.day) else { return }
        store.select(day: next)
    }

    private var summary: some View {
        let totals = store.totals
        let target = FoodStore.proteinTarget
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(totals.kcal.formatted(.number.precision(.fractionLength(0))))
                    .font(.system(size: 44, weight: .semibold, design: .rounded).monospacedDigit())
                Text("kcal").foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Protein")
                    Spacer()
                    Text("\(grams(totals.protein)) / \(Int(target.lowerBound))–\(Int(target.upperBound)) g")
                        .monospacedDigit()
                        .foregroundStyle(totals.protein >= target.lowerBound ? .green : .primary)
                }
                .font(.subheadline)
                ProgressView(value: min(totals.protein, target.lowerBound), total: target.lowerBound)
                    .tint(totals.protein >= target.lowerBound ? .green : .accentColor)
            }
            HStack(spacing: 24) {
                macro("Carbs", totals.carbs)
                macro("Fat", totals.fat)
            }
            if !store.unresolved.isEmpty {
                Label("\(store.unresolved.count) entry uses a food missing from the library; not counted",
                      systemImage: "exclamationmark.triangle")
                    .font(.footnote).foregroundStyle(.orange)
            }
            if store.pendingDownloads > 0 {
                Label("\(store.pendingDownloads) entries still downloading from iCloud",
                      systemImage: "icloud.and.arrow.down")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var habits: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(store.habitsShown, id: \.id) { item in
                    Button {
                        Task { await store.logHabit(item.id) }
                    } label: {
                        Label(item.habit.name, systemImage: item.done ? "checkmark.circle.fill" : "circle")
                    }
                    .buttonStyle(.bordered)
                    .tint(item.done ? .green : .secondary)
                    .disabled(item.done)
                }
            }
        }
    }

    private var status: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let error = store.filesError {
                Text("iCloud: \(error)").foregroundStyle(.red)
            }
            switch store.health {
            case .synced(let written, let deleted)?:
                Text("Apple Health: synced (\(written) written, \(deleted) removed)").foregroundStyle(.secondary)
            case .notAllowed?:
                Text("Apple Health: write access off (Settings → Health → Data Access → Caliper)").foregroundStyle(.orange)
            case .failed(let message)?:
                Text("Apple Health: \(message)").foregroundStyle(.red)
            case nil:
                Text("Apple Health: waiting").foregroundStyle(.secondary)
            }
        }
        .font(.footnote)
    }

    private func macro(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.footnote).foregroundStyle(.secondary)
            Text("\(grams(value)) g").font(.title3.monospacedDigit())
        }
    }
}

private func grams(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(0)))
}

private struct EntryRow: View {
    let entry: FoodEntry
    let nutrients: Nutrients?

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.label)
                HStack(spacing: 6) {
                    Text(entry.time)
                    Text(entry.basis)
                    if entry.source == "mac" { Image(systemName: "laptopcomputer") }
                }
                .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if let nutrients {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(grams(nutrients.kcal)) kcal").monospacedDigit()
                    Text("P \(grams(nutrients.protein)) · C \(grams(nutrients.carbs)) · F \(grams(nutrients.fat))")
                        .font(.caption).monospacedDigit().foregroundStyle(.secondary)
                }
            } else {
                Text("unknown food").foregroundStyle(.orange)
            }
        }
    }
}
