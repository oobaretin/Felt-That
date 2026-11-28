import SwiftUI
import FeltThatCore

struct EventDetailView: View {
    @Environment(AppStore.self) private var store
    let match: ZoneEventMatch
    var zoomNamespace: Namespace.ID?
    var zoomEnabled = true

    @State private var feltNote = ""
    @State private var intensity = 3
    @State private var showFelt = false
    @State private var savedFelt = false

    private var matchID: String { match.id }

    var body: some View {
        List {
            Section {
                VStack(spacing: FTSpacing.sm) {
                    MagBadge(magnitude: match.event.magnitude)
                        .ftMatchedGeometry(
                            id: EventZoomID.magnitude(matchID),
                            in: zoomNamespace,
                            enabled: zoomEnabled
                        )
                    Text(match.event.place)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .ftMatchedGeometry(
                            id: EventZoomID.place(matchID),
                            in: zoomNamespace,
                            enabled: zoomEnabled
                        )
                    Text(match.event.time.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, FTSpacing.sm)
                .ftMatchedGeometry(
                    id: EventZoomID.card(matchID),
                    in: zoomNamespace,
                    enabled: zoomEnabled
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "\(match.event.place), magnitude \(String(format: "%.1f", match.event.magnitude))"
                )
                .accessibilityValue(match.event.time.formatted(date: .abbreviated, time: .shortened))
            }
            .listRowBackground(Color.clear)

            Section("Details") {
                LabeledContent("Depth", value: String(format: "%.1f km", match.event.depthKm))
                LabeledContent("Distance") {
                    Text(
                        String(
                            format: "%.0f %@ from %@",
                            match.distanceInZoneUnit,
                            match.zone.unit.displayName,
                            match.zone.name
                        )
                    )
                }
                if match.event.tsunami {
                    Label("Tsunami flag on USGS feed", systemImage: "water.waves")
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Tsunami advisory on USGS feed")
                }
            }

            Section {
                if let url = match.event.detailURL {
                    Link("Open USGS event page", destination: url)
                }
                if let dyfi = URL(string: "https://earthquake.usgs.gov/data/dyfi/") {
                    Link("USGS Did You Feel It?", destination: dyfi)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: FTSpacing.sm) {
                    Text("Private felt log")
                        .font(.headline)
                    Text("Saved only on this device — not shared with USGS.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button {
                        showFelt = true
                    } label: {
                        Label(savedFelt ? "Update felt log" : "Log how it felt", systemImage: "square.and.pencil")
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(minHeight: FTSpacing.minTouchTarget)
                    .accessibilityHint("Saves a private note on this device only")
                }
                .padding(.vertical, FTSpacing.xs)
            }
        }
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
        .ftNavigationZoom(sourceID: EventZoomID.card(matchID), in: zoomNamespace, enabled: zoomEnabled)
        .sheet(isPresented: $showFelt) {
            NavigationStack {
                Form {
                    Stepper(value: $intensity, in: 1 ... 5) {
                        Text("Intensity: \(intensity)")
                    }
                    .accessibilityValue("Intensity \(intensity) of 5")
                    TextField("Note (local only)", text: $feltNote, axis: .vertical)
                        .lineLimit(3 ... 6)
                        .accessibilityHint("Optional note stored only on this device")
                }
                .navigationTitle("Felt journal")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showFelt = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            store.addJournalEntry(
                                for: match.event.id,
                                note: feltNote,
                                intensity: intensity
                            )
                            savedFelt = true
                            FTHaptic.success()
                            showFelt = false
                        }
                    }
                }
            }
        }
    }
}