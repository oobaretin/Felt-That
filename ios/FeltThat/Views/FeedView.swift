import SwiftUI
import MapKit
import FeltThatCore

struct FeedView: View {
    @Environment(AppStore.self) private var store
    @Environment(NetworkMonitor.self) private var network
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Namespace private var eventZoom
    @State private var selection: ZoneEventMatch?
    @State private var refreshBump = false
    @State private var refreshSymbolTick = 0

    private var zoomEnabled: Bool { !reduceMotion }

    private var feedErrorMessage: String? {
        if !network.isOnline {
            return "You're offline. Connect to the internet to refresh USGS data."
        }
        return store.errorMessage
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                feedHeader
                    .ftPulseSuccess(refreshBump)
                if let error = feedErrorMessage {
                    errorBanner(error)
                }
                ZStack {
                    listContent
                        .ftCrossfadePresence(!store.showMap)
                    mapContent
                        .ftCrossfadePresence(store.showMap)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(FTMotion.springSnappy(reduceMotion: reduceMotion), value: store.showMap)
            }
            .background(FTColor.backgroundGrouped)
            .navigationTitle("Nearby")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await runRefresh(notifyForNew: store.subscriptionService.isPro) }
                    } label: {
                        if store.isLoading {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                                .contentTransition(.symbolEffect(.replace))
                                .symbolEffect(.bounce, value: refreshSymbolTick)
                        }
                    }
                    .frame(minWidth: FTSpacing.minTouchTarget, minHeight: FTSpacing.minTouchTarget)
                    .accessibilityLabel("Refresh earthquakes")
                }
            }
            .refreshable {
                await runRefresh()
            }
            .navigationDestination(item: $selection) { match in
                EventDetailView(
                    match: match,
                    zoomNamespace: eventZoom,
                    zoomEnabled: zoomEnabled
                )
            }
            .safeAreaInset(edge: .bottom) {
                if !store.matches.isEmpty || (!store.isLoading && store.matches.isEmpty) {
                    primaryRefreshBar
                }
            }
            .task {
                if store.matches.isEmpty {
                    await runRefresh()
                }
            }
        }
    }

    private var primaryRefreshBar: some View {
        Button {
            Task { await runRefresh(notifyForNew: store.subscriptionService.isPro) }
        } label: {
            Label("Refresh USGS feed", systemImage: "arrow.clockwise")
                .frame(maxWidth: .infinity)
                .frame(minHeight: FTSpacing.minTouchTarget)
        }
        .buttonStyle(.borderedProminent)
        .tint(FTColor.accent)
        .padding(.horizontal, FTSpacing.screen)
        .padding(.vertical, FTSpacing.xs)
        .background(.ultraThinMaterial)
        .accessibilityHint("Fetches latest earthquakes for your places")
    }

    private func runRefresh(notifyForNew: Bool = false) async {
        let ok = await store.refreshEvents(notifyForNew: notifyForNew)
        guard ok else { return }
        FTHaptic.success()
        refreshSymbolTick += 1
        refreshBump = true
        try? await Task.sleep(for: .milliseconds(Int(FTAnimation.pulseDuration * 1000)))
        refreshBump = false
    }

    private var feedHeader: some View {
        VStack(alignment: .leading, spacing: FTSpacing.xs) {
            Text(store.watchSummary)
                .font(.subheadline.weight(.medium))
                .redacted(reason: store.isLoading && store.matches.isEmpty ? .placeholder : [])
            HStack {
                statusLine
                Spacer()
                FeedLayoutPicker(isMap: Bindable(store).showMap)
            }
        }
        .padding(.horizontal, FTSpacing.screen)
        .padding(.bottom, FTSpacing.sm)
    }

    @ViewBuilder
    private var statusLine: some View {
        if store.isLoading {
            Text("Updating…")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else if let updated = store.lastUpdatedAt {
            Text("Updated \(updated, style: .relative)")
                .font(.caption)
                .foregroundStyle(store.isDataStale ? .orange : .secondary)
        } else {
            Text("Not updated yet")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: FTSpacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
                .lineLimit(2)
            Spacer(minLength: 8)
            Button("Retry") {
                Task { await runRefresh() }
            }
            .font(.caption.weight(.semibold))
        }
        .padding(FTSpacing.md)
        .background(Color.orange.opacity(0.12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Error: \(message)")
    }

    private var listContent: some View {
        Group {
            if store.isLoading && store.matches.isEmpty {
                List {
                    ForEach(0 ..< 6, id: \.self) { _ in
                        FeedPlaceholderRow()
                            .listRowInsets(
                                EdgeInsets(top: 8, leading: FTSpacing.screen, bottom: 8, trailing: FTSpacing.screen)
                            )
                    }
                }
                .listStyle(.plain)
                .redacted(reason: .placeholder)
                .disabled(true)
            } else if store.matches.isEmpty {
                ContentUnavailableView {
                    Label("No earthquakes in your zones", systemImage: "location.circle")
                } description: {
                    Text("Nothing in the USGS \(store.preferences.feedPeriod.displayName.lowercased()) feed matched your places and magnitude filter.")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(store.matches) { match in
                    Button {
                        selection = match
                    } label: {
                        EventRow(match: match, zoomNamespace: eventZoom, zoomEnabled: zoomEnabled)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: FTSpacing.screen, bottom: 8, trailing: FTSpacing.screen))
                }
                .listStyle(.plain)
                .redacted(reason: store.isLoading ? .placeholder : [])
            }
        }
    }

    private var mapContent: some View {
        ZStack {
            Map {
                ForEach(store.zones) { zone in
                    MapCircle(
                        center: CLLocationCoordinate2D(
                            latitude: zone.coordinate.latitude,
                            longitude: zone.coordinate.longitude
                        ),
                        radius: zone.radiusKilometers * 1000
                    )
                    .foregroundStyle(FTColor.accent.opacity(0.15))
                }
                ForEach(store.matches) { match in
                    Annotation(
                        match.event.place,
                        coordinate: CLLocationCoordinate2D(
                            latitude: match.event.coordinate.latitude,
                            longitude: match.event.coordinate.longitude
                        )
                    ) {
                        Button {
                            selection = match
                        } label: {
                            MagBadge(magnitude: match.event.magnitude, compact: true)
                                .ftMatchedGeometry(
                                    id: EventZoomID.magnitude(match.id),
                                    in: eventZoom,
                                    enabled: zoomEnabled
                                )
                        }
                        .accessibilityLabel(
                            "\(match.event.place), magnitude \(String(format: "%.1f", match.event.magnitude))"
                        )
                        .accessibilityHint("Opens event details")
                    }
                }
            }
            .accessibilityLabel("Map of earthquakes and watch zones")

            if store.isLoading && store.matches.isEmpty {
                ProgressView("Loading map…")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else if store.matches.isEmpty {
                VStack {
                    Spacer()
                    Text(store.zones.isEmpty ? "Add a place to see your watch area" : "No events in range — zones still shown")
                        .font(.caption)
                        .padding(FTSpacing.md)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, FTSpacing.lg)
                }
            }
        }
    }
}

struct FeedLayoutPicker: View {
    @Binding var isMap: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var modeTick = 0

    var body: some View {
        Picker("Feed layout", selection: $isMap) {
            Label {
                Text("List")
            } icon: {
                Image(systemName: "list.bullet")
                    .contentTransition(.symbolEffect(.replace))
            }
            .tag(false)

            Label {
                Text("Map")
            } icon: {
                Image(systemName: "map")
                    .contentTransition(.symbolEffect(.replace))
            }
            .tag(true)
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 148)
        .onChange(of: isMap) { _, _ in
            modeTick += 1
            FTHaptic.lightImpact()
        }
        .symbolEffect(.bounce, value: modeTick)
        .accessibilityHint("Switches between list and map of nearby earthquakes")
    }
}

struct EventRow: View {
    let match: ZoneEventMatch
    var zoomNamespace: Namespace.ID?
    var zoomEnabled = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var stackedLayout: Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    private var distanceSummary: String {
        String(
            format: "%.0f %@ away · %.0f km deep",
            match.distanceInZoneUnit,
            match.zone.unit.displayName,
            match.event.depthKm
        )
    }

    var body: some View {
        Group {
            if stackedLayout {
                VStack(alignment: .leading, spacing: FTSpacing.sm) {
                    rowMagnitude
                    placeAndTime
                    metaLine
                }
            } else {
                HStack(alignment: .top, spacing: FTSpacing.md) {
                    rowMagnitude
                    VStack(alignment: .leading, spacing: 4) {
                        placeAndTime
                        metaLine
                    }
                }
            }
        }
        .padding(.vertical, FTSpacing.xs)
        .padding(.horizontal, FTSpacing.xxs)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground).opacity(0.5))
                .ftMatchedGeometry(
                    id: EventZoomID.card(match.id),
                    in: zoomNamespace,
                    enabled: zoomEnabled
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(match.event.place), magnitude \(String(format: "%.1f", match.event.magnitude)), \(match.zone.name)"
        )
        .accessibilityValue("\(match.event.time.formatted(.relative(presentation: .named))) · \(distanceSummary)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Opens event details")
    }

    private var rowMagnitude: some View {
        MagBadge(magnitude: match.event.magnitude, compact: !stackedLayout)
            .ftMatchedGeometry(
                id: EventZoomID.magnitude(match.id),
                in: zoomNamespace,
                enabled: zoomEnabled
            )
    }

    private var placeAndTime: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(match.event.place)
                .font(FTFont.rowTitle)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .ftMatchedGeometry(
                    id: EventZoomID.place(match.id),
                    in: zoomNamespace,
                    enabled: zoomEnabled
                )
            if !stackedLayout {
                Spacer(minLength: 8)
                Text(match.event.time, style: .relative)
                    .font(FTFont.rowMeta)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var metaLine: some View {
        if stackedLayout {
            Text(match.event.time, style: .relative)
                .font(FTFont.rowMeta)
                .foregroundStyle(.secondary)
        }
        HStack(spacing: FTSpacing.xs) {
            ZoneChip(name: match.zone.name)
            Text(distanceSummary)
                .font(FTFont.rowMeta)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}