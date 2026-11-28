import SwiftUI
import FeltThatCore

struct SettingsView: View {
    @Environment(AppStore.self) private var store
    @State private var exportURL: URL?
    @State private var alertsEnabled = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(store.watchSummary)
                        .font(.subheadline.weight(.medium))
                } header: {
                    Text("Watching")
                }

                Section("Alerts") {
                    Toggle("Notify for new nearby events", isOn: $alertsEnabled)
                        .onChange(of: alertsEnabled) { _, on in
                            guard on else { return }
                            if !store.subscriptionService.isPro {
                                alertsEnabled = false
                                store.presentPaywall()
                                return
                            }
                            Task {
                                let granted = await NotificationService.requestAuthorization()
                                if !granted { alertsEnabled = false }
                            }
                        }
                    if !store.subscriptionService.isPro {
                        Text("Alerts on new events require Pro.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Data") {
                    Picker("USGS time window", selection: Bindable(store).preferences.feedPeriod) {
                        ForEach(USGSFeedPeriod.allCases, id: \.self) { period in
                            Text(period.displayName).tag(period)
                        }
                    }
                    .onChange(of: store.preferences.feedPeriod) { _, _ in
                        store.savePreferences()
                        Task { await store.refreshEvents() }
                    }
                }

                Section("Filters") {
                    Slider(
                        value: Bindable(store).preferences.minimumMagnitude,
                        in: store.subscriptionService.isPro ? 1.0 ... 6.0 : 2.5 ... 6.0,
                        step: 0.5
                    ) {
                        Text("Min magnitude")
                    }
                    .accessibilityValue(
                        String(format: "%.1f or greater", store.preferences.minimumMagnitude)
                    )
                    .onChange(of: store.preferences.minimumMagnitude) { _, v in
                        if !store.subscriptionService.isPro {
                            store.preferences.minimumMagnitude = max(v, UserPreferences.freeMinimumMagnitude)
                        }
                        store.savePreferences()
                    }
                }

                Section("Subscription") {
                    if store.subscriptionService.isPro {
                        Label("Pro active", systemImage: "star.fill")
                    } else {
                        Button("Upgrade to Pro") { store.presentPaywall() }
                    }
                }

                if store.subscriptionService.isPro {
                    Section("Pro") {
                        Button("Export history (CSV)") {
                            let csv = store.exportHistoryCSV()
                            let url = FileManager.default.temporaryDirectory
                                .appendingPathComponent("feltthat-export.csv")
                            try? csv.write(to: url, atomically: true, encoding: .utf8)
                            exportURL = url
                        }
                        if let exportURL {
                            ShareLink(item: exportURL) {
                                Text("Share export")
                            }
                        }
                    }
                }

                Section("Journal") {
                    if store.journal.isEmpty {
                        Text("Log how quakes felt from any event’s detail screen.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(store.journal) { entry in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Intensity \(entry.intensity)")
                                    .font(.subheadline.weight(.medium))
                                Text(entry.feltAt.formatted())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !entry.note.isEmpty {
                                    Text(entry.note).font(.footnote)
                                }
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(journalAccessibilityLabel(entry))
                        }
                    }
                }

                Section("Legal") {
                    Link("Privacy Policy", destination: LegalURLs.privacyPolicy)
                    Link("Terms of Use (EULA)", destination: LegalURLs.termsOfUse)
                    Text(store.disclaimerText())
                        .font(.footnote)
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func journalAccessibilityLabel(_ entry: FeltJournalEntry) -> String {
        var parts = [
            "Felt intensity \(entry.intensity) of 5",
            entry.feltAt.formatted(date: .abbreviated, time: .shortened),
        ]
        if !entry.note.isEmpty {
            parts.append(entry.note)
        }
        return parts.joined(separator: ". ")
    }
}