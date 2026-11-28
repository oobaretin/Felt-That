import Foundation
import SwiftUI
import SwiftData
import FeltThatCore

@MainActor
@Observable
final class AppStore {
    let client = USGSEarthquakeClient()
    let locationService = LocationService()
    let subscriptionService = SubscriptionService()

    var zones: [MonitorZone]
    var preferences: UserPreferences
    var matches: [ZoneEventMatch] = []
    var isLoading = false
    var errorMessage: String?
    var lastUpdatedAt: Date?
    var showMap = false
    var isPaywallPresented = false
    var journal: [FeltJournalEntry]

    private var knownEventIDs: Set<String>
    private let placesRepository: PlacesRepository
    private let settingsRepository: SettingsRepository
    private let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    init(modelContext: ModelContext) {
        placesRepository = PlacesRepository(context: modelContext)
        settingsRepository = SettingsRepository(context: modelContext)
        preferences = (try? settingsRepository.loadPreferences()) ?? UserPreferences()
        journal = (try? settingsRepository.loadJournal()) ?? []
        knownEventIDs = Persistence.loadKnownEventIDs()
        if let loaded = try? placesRepository.loadZones() {
            zones = loaded
        } else {
            zones = Persistence.loadZonesForMigration()
        }
    }

    var effectiveMinimumMagnitude: Double {
        max(preferences.minimumMagnitude, subscriptionService.effectiveMinimumMagnitude)
    }

    var watchSummary: String {
        guard let primary = zones.first(where: \.isPrimary) ?? zones.first else {
            return "No places set"
        }
        return String(
            format: "Watching %@ · %.0f %@ · M%.1f+",
            primary.name,
            primary.radius,
            primary.unit.displayName,
            effectiveMinimumMagnitude
        )
    }

    var isDataStale: Bool {
        guard let last = lastUpdatedAt else { return true }
        return Date().timeIntervalSince(last) > 15 * 60
    }

    func refreshBackgroundTaskRegistration() {
        BackgroundRefresh.register { [weak self] in
            await self?.refreshEvents(notifyForNew: true)
            BackgroundRefresh.schedule()
        }
        BackgroundRefresh.schedule()
    }

    @discardableResult
    @MainActor
    func refreshEvents(notifyForNew: Bool = false) async -> Bool {
        guard !zones.isEmpty else { return false }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let events = try await client.fetch(period: preferences.feedPeriod)
            let filtered = EventFilter.filter(
                events: events,
                zones: zones,
                minimumMagnitude: effectiveMinimumMagnitude
            )
            let newOnes = EventFilter.newEvents(since: knownEventIDs, in: filtered)

            matches = filtered
            lastUpdatedAt = .now
            knownEventIDs.formUnion(filtered.map(\.event.id))
            Persistence.saveKnownEventIDs(knownEventIDs)

            if notifyForNew, !newOnes.isEmpty, subscriptionService.isPro {
                await NotificationService.scheduleNewEventAlerts(matches: newOnes)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func completeOnboarding(
        zoneName: String,
        coordinate: Coordinate,
        radius: Double,
        unit: DistanceUnit,
        minMagnitude: Double,
        postalCode: String? = nil
    ) {
        let zone = MonitorZone(
            name: zoneName,
            coordinate: coordinate,
            radius: radius,
            unit: unit,
            isPrimary: true,
            postalCode: postalCode
        )
        zones = [zone]
        preferences.minimumMagnitude = minMagnitude
        preferences.hasCompletedOnboarding = true
        saveAll()
    }

    func addZone(_ zone: MonitorZone) {
        guard zones.count < subscriptionService.maxZones else { return }
        zones.append(zone)
        persistZones()
    }

    func updateZone(_ zone: MonitorZone) {
        guard let i = zones.firstIndex(where: { $0.id == zone.id }) else { return }
        zones[i] = zone
        persistZones()
    }

    func removeZone(id: UUID) {
        zones.removeAll { $0.id == id }
        persistZones()
    }

    private func persistZones() {
        try? placesRepository.replaceAll(with: zones)
    }

    func savePreferences() {
        if !subscriptionService.isPro {
            preferences.minimumMagnitude = max(preferences.minimumMagnitude, UserPreferences.freeMinimumMagnitude)
        }
        try? settingsRepository.savePreferences(preferences)
    }

    func saveAll() {
        persistZones()
        savePreferences()
    }

    func addJournalEntry(for earthquakeID: String, note: String, intensity: Int) {
        let entry = FeltJournalEntry(earthquakeID: earthquakeID, note: note, intensity: intensity)
        journal.insert(entry, at: 0)
        try? settingsRepository.saveJournal(journal)
    }

    func exportHistoryCSV() -> String {
        var lines = ["id,magnitude,place,time_utc,zone,distance,unit,depth_km"]
        for match in matches {
            let unit = match.zone.unit.displayName
            lines.append(
                """
                \(match.event.id),\(match.event.magnitude),"\(match.event.place)",\(isoFormatter.string(from: match.event.time)),"\(match.zone.name)",\(String(format: "%.2f", match.distanceInZoneUnit)),\(unit),\(match.event.depthKm)
                """
            )
        }
        return lines.joined(separator: "\n")
    }

    func presentPaywall() {
        guard !isPaywallPresented else { return }
        isPaywallPresented = true
    }

    func dismissPaywall() {
        isPaywallPresented = false
    }

    func disclaimerText() -> String {
        """
        Felt That is for informational awareness only. It is not an emergency alerting system. \
        For official information and safety guidance, trust the U.S. Geological Survey (USGS) and local authorities.
        """
    }
}