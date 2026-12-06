import SwiftUI

struct ContentView: View {
    @ObservedObject var sync: HealthSync

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 28) {
                metrics
                intake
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
        HStack(alignment: .top, spacing: 24) {
            metric(title: "Weight", value: formatKg(sync.latestMassKg))
            metric(title: "Body fat", value: formatPercent(sync.latestFatRatio))
            metric(title: "Lean", value: formatKg(sync.latestLeanKg))
        }
    }

    private var intake: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today")
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 24) {
                metric(title: "kcal", value: formatNumber(sync.today?.energyKcal))
                metric(title: "Protein", value: formatGrams(sync.today?.proteinG))
                metric(title: "Carbs", value: formatGrams(sync.today?.carbsG))
                metric(title: "Fat", value: formatGrams(sync.today?.fatG))
            }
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
                ShareLink(items: [sync.exportURL, sync.intakeURL].filter { FileManager.default.fileExists(atPath: $0.path) }) {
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
        let counts = "\(sync.massCount) weight · \(sync.fatCount) fat · \(sync.leanCount) lean · \(sync.intakeDays) food days"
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

    private func formatGrams(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(.number.precision(.fractionLength(0))) + " g"
    }

    private func formatNumber(_ value: Double?) -> String {
        guard let value else { return "—" }
        return value.formatted(.number.precision(.fractionLength(0)))
    }
}

#Preview {
    ContentView(sync: .shared)
}
