import Foundation
import SwiftData
import FeltThatCore

/// SwiftData persistence for `Place`. One-time import from UserDefaults `feltthat.zones`.
@MainActor
final class PlacesRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func loadZones() throws -> [MonitorZone] {
        try migrateFromUserDefaultsIfNeeded()
        var descriptor = FetchDescriptor<Place>(
            sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.createdAt)]
        )
        let places = try context.fetch(descriptor)
        return places.map(\.monitorZone)
    }

    /// **PLACEHOLDER / migration:** imports legacy JSON zones once, then clears UserDefaults key.
    private func migrateFromUserDefaultsIfNeeded() throws {
        let existing = try context.fetchCount(FetchDescriptor<Place>())
        guard existing == 0 else { return }

        let legacy = Persistence.loadZonesForMigration()
        guard !legacy.isEmpty else { return }

        for (index, zone) in legacy.enumerated() {
            context.insert(Place(zone: zone, sortOrder: index))
        }
        try context.save()
        Persistence.markZonesMigratedToSwiftData()
    }

    func replaceAll(with zones: [MonitorZone]) throws {
        let all = try context.fetch(FetchDescriptor<Place>())
        all.forEach { context.delete($0) }
        for (index, zone) in zones.enumerated() {
            context.insert(Place(zone: zone, sortOrder: index))
        }
        try context.save()
    }
}