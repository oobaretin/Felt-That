import SwiftUI
import FeltThatCore

struct ZonesView: View {
    @Environment(AppStore.self) private var store
    @State private var editing: MonitorZone?
    @State private var showNoLocationAlert = false

    var body: some View {
        NavigationStack {
            Group {
                if store.zones.isEmpty {
                    ContentUnavailableView {
                        Label("No places yet", systemImage: "mappin.and.ellipse")
                    } description: {
                        Text("Add a place to set your watch radius for nearby USGS earthquakes.")
                    } actions: {
                        Button("Add place") { addPlace() }
                            .buttonStyle(.borderedProminent)
                            .tint(FTColor.accent)
                    }
                } else {
                    List {
                        ForEach(store.zones) { zone in
                            Button {
                                editing = zone
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(zone.name).font(.headline)
                                        if zone.isPrimary {
                                            Text("Primary")
                                                .font(.caption2.weight(.semibold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(FTColor.accent.opacity(0.2), in: Capsule())
                                        }
                                    }
                                    Text(zoneSubtitle(zone))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(zoneRowLabel(zone))
                            .accessibilityHint("Opens place editor")
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { store.removeZone(id: store.zones[$0].id) }
                        }
                    }
                }
            }
            .navigationTitle("Places")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addPlace()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .frame(minWidth: FTSpacing.minTouchTarget, minHeight: FTSpacing.minTouchTarget)
                    .accessibilityLabel("Add place")
                }
            }
            .sheet(item: $editing) { zone in
                ZoneEditorView(zone: zone)
            }
            .alert("Location needed", isPresented: $showNoLocationAlert) {
                Button("Open editor") {
                    if let first = store.zones.first {
                        editing = first
                    }
                }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Turn on location or edit a place’s coordinates manually.")
            }
        }
    }

    private func zoneSubtitle(_ zone: MonitorZone) -> String {
        let radius = String(format: "%.0f %@ radius", zone.radius, zone.unit.displayName)
        if let zip = zone.postalCode {
            return "ZIP \(zip) · \(radius)"
        }
        return radius
    }

    private func zoneRowLabel(_ zone: MonitorZone) -> String {
        let primary = zone.isPrimary ? ", primary place" : ""
        let zipPart = zone.postalCode.map { ", ZIP \($0)" } ?? ""
        return "\(zone.name)\(zipPart), \(Int(zone.radius)) \(zone.unit.displayName) radius\(primary)"
    }

    private func addPlace() {
        if store.zones.count >= store.subscriptionService.maxZones {
            store.presentPaywall()
            return
        }
        guard let loc = store.locationService.currentCoordinate else {
            store.locationService.beginLocationUpdates()
            showNoLocationAlert = true
            return
        }
        let name = store.zones.isEmpty ? "Home" : "Work"
        store.addZone(
            MonitorZone(
                name: name,
                coordinate: loc,
                radius: store.zones.first?.radius ?? 75,
                unit: store.preferences.distanceUnit
            )
        )
    }
}

struct ZoneEditorView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State var zone: MonitorZone
    @State private var zipCode: String
    @State private var zipResolvedCoordinate: Coordinate?
    @State private var zipResolvedPostalCode: String?
    @State private var locationNote: String?
    @State private var showLocationDeniedAlert = false

    init(zone: MonitorZone) {
        _zone = State(initialValue: zone)
        _zipCode = State(initialValue: zone.postalCode ?? "")
        _zipResolvedCoordinate = State(initialValue: nil)
        _zipResolvedPostalCode = State(initialValue: zone.postalCode)
    }

    private var isLocating: Bool {
        store.locationService.isFetchingCoordinate
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $zone.name)
                Picker("Unit", selection: $zone.unit) {
                    ForEach(DistanceUnit.allCases, id: \.self) { u in
                        Text(u.displayName).tag(u)
                    }
                }
                Stepper(value: $zone.radius, in: 25 ... 500, step: 25) {
                    Text("Radius: \(Int(zone.radius)) \(zone.unit.displayName)")
                }
                Section {
                    ZipCodeLookupSection(
                        zipCode: $zipCode,
                        resolvedCoordinate: $zipResolvedCoordinate,
                        resolvedPostalCode: $zipResolvedPostalCode
                    ) { _ in }
                    .onChange(of: zipResolvedCoordinate) { _, newValue in
                        guard let newValue else { return }
                        zone.coordinate = newValue
                        zone.postalCode = zipResolvedPostalCode
                    }
                    .onChange(of: zipResolvedPostalCode) { _, newValue in
                        zone.postalCode = newValue
                    }

                    Button {
                        Task { await useCurrentLocation() }
                    } label: {
                        HStack {
                            if isLocating {
                                ProgressView()
                                    .controlSize(.small)
                            }
                            Text(isLocating ? "Getting location…" : "Use current location")
                        }
                    }
                    .disabled(isLocating)

                    if let locationNote {
                        Text(locationNote)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Center point")
                } footer: {
                    Text("ZIP works without GPS. On Simulator, set Features → Location for current location.")
                }
                DisclosureGroup("Advanced coordinates") {
                    LabeledContent("Latitude", value: String(format: "%.4f", zone.coordinate.latitude))
                    LabeledContent("Longitude", value: String(format: "%.4f", zone.coordinate.longitude))
                }
            }
            .navigationTitle("Edit place")
            .onAppear {
                store.locationService.beginLocationUpdates()
            }
            .alert("Location access is off", isPresented: $showLocationDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Turn on location for Felt That, or edit latitude and longitude below.")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateZone(zone)
                        dismiss()
                    }
                }
            }
        }
    }

    private func useCurrentLocation() async {
        locationNote = nil
        if let c = await store.locationService.fetchCurrentCoordinate() {
            zone.coordinate = c
            zone.postalCode = nil
            zipCode = ""
            zipResolvedPostalCode = nil
            locationNote = String(
                format: "Center set to %.4f°, %.4f°",
                c.latitude,
                c.longitude
            )
            FTHaptic.success()
            return
        }

        switch store.locationService.authorizationStatus {
        case .denied, .restricted:
            showLocationDeniedAlert = true
        default:
            locationNote = "No fix yet. Try again, or open Advanced coordinates."
        }
    }
}