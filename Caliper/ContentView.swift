import SwiftUI

struct ContentView: View {
    @ObservedObject var sync: HealthSync
    @ObservedObject var food: FoodStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            FoodView(store: food)
                .tabItem { Label("Food", systemImage: "fork.knife") }
            BodyView(sync: sync)
                .tabItem { Label("Body", systemImage: "scalemass") }
        }
        .task {
            food.startWatching()
            await sync.start()
            await food.refresh()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { food.scheduleRefresh() }
            if phase == .background { FoodSyncTask.schedule() }
        }
    }
}

struct BodyView: View {
    @ObservedObject var sync: HealthSync

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 28) {
                metrics
                meta
                Spacer()
                actions
            }
            .padding(24)
            .navigationTitle("Body")
        }
    }

    private var metrics: some View {
        HStack(alignment: .top, spacing: 24) {
            metric(title: "Weight", value: formatKg(sync.latestMassKg))
            metric(title: "Body fat", value: formatPercent(sync.latestFatRatio))
            metric(title: "Lean", value: formatKg(sync.latestLeanKg))
        }
    }

    private var meta: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(sync.status.label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(statusColor)
            if let source = sync.latestSource {
                Text(source)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(exportSummary)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(cloudSummary)
                .font(.footnote)
                .foregroundStyle(cloudColor)
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                Task { await sync.syncNow() }
            } label: {
                Text("Sync now")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(sync.status == .syncing)

            if FileManager.default.fileExists(atPath: sync.exportURL.path) {
                ShareLink(item: sync.exportURL) {
                    Text("Share JSON")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.monospacedDigit())
        }
    }

    private var exportSummary: String {
        let counts = "\(sync.massCount) weight · \(sync.fatCount) fat · \(sync.leanCount) lean"
        guard let exportedAt = sync.exportedAt else { return "No export yet · last 30 days" }
        return "\(exportedAt.formatted(date: .abbreviated, time: .shortened)) · \(counts)"
    }

    private var cloudSummary: String {
        switch sync.cloud {
        case .unavailable: "iCloud Drive: off (sign in to iCloud, enable iCloud Drive)"
        case .mirrored(let date): "iCloud Drive: synced \(date.formatted(date: .omitted, time: .shortened))"
        case .failed(let message): "iCloud Drive: \(message)"
        }
    }

    private var cloudColor: Color {
        switch sync.cloud {
        case .mirrored: .secondary
        case .unavailable: .orange
        case .failed: .red
        }
    }

    private var statusColor: Color {
        switch sync.status {
        case .failed: .red
        case .waitingForUnlock: .orange
        case .syncing: .secondary
        default: .primary
        }
    }

    private func formatKg(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(.number.precision(.fractionLength(1))) + " kg"
    }

    private func formatPercent(_ ratio: Double?) -> String {
        guard let ratio else { return "—" }
        return (ratio * 100).formatted(.number.precision(.fractionLength(1))) + " %"
    }

}

#Preview {
    ContentView(sync: .shared, food: .shared)
}
