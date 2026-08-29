import SwiftUI

struct ContentView: View {
    @StateObject private var sync = HealthSync()

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 28) {
                metrics
                meta
                Spacer()
                actions
            }
            .padding(24)
            .navigationTitle("Caliper")
            .task { await sync.start() }
        }
    }

    private var metrics: some View {
        VStack(alignment: .leading, spacing: 16) {
            metric(title: "Weight", value: formatKg(sync.latestMassKg))
            metric(title: "Body fat", value: formatPercent(sync.latestFatRatio))
            metric(title: "Lean mass", value: formatKg(sync.latestLeanKg))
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
                .font(.title.monospacedDigit())
        }
    }

    private var exportSummary: String {
        let counts = "\(sync.massCount) weight · \(sync.fatCount) fat · \(sync.leanCount) lean"
        guard let exportedAt = sync.exportedAt else { return "No export yet · last 30 days" }
        return "\(exportedAt.formatted(date: .abbreviated, time: .shortened)) · \(counts)"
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
    ContentView()
}
