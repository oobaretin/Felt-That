import Foundation
import FeltThatCore

enum Persistence {
    private static let zonesKey = "feltthat.zones"
    private static let prefsKey = "feltthat.preferences"
    private static let knownEventIDsKey = "feltthat.knownEventIDs"
    private static let journalKey = "feltthat.journal"

    static func loadZones() -> [MonitorZone] {
        guard let data = UserDefaults.standard.data(forKey: zonesKey),
              let zones = try? JSONDecoder().decode([MonitorZone].self, from: data) else {
            return []
        }
        return zones
    }

    static func saveZones(_ zones: [MonitorZone]) {
        guard let data = try? JSONEncoder().encode(zones) else { return }
        UserDefaults.standard.set(data, forKey: zonesKey)
    }

    /// Legacy zones for one-time SwiftData migration only (after migration key is set, returns []).
    static func loadZonesForMigration() -> [MonitorZone] {
        guard !UserDefaults.standard.bool(forKey: zonesMigratedKey) else { return [] }
        return loadZones()
    }

    static func markZonesMigratedToSwiftData() {
        UserDefaults.standard.removeObject(forKey: zonesKey)
        UserDefaults.standard.set(true, forKey: zonesMigratedKey)
    }

    private static let zonesMigratedKey = "feltthat.zones.swiftdata.migrated"

    /// Legacy preferences (SwiftData migration only).
    static func loadPreferencesLegacy() -> UserPreferences {
        guard let data = UserDefaults.standard.data(forKey: prefsKey),
              let prefs = try? JSONDecoder().decode(UserPreferences.self, from: data) else {
            return UserPreferences()
        }
        return prefs
    }

    static func markPreferencesMigrated() {
        UserDefaults.standard.removeObject(forKey: prefsKey)
        UserDefaults.standard.set(true, forKey: prefsMigratedKey)
    }

    static let prefsMigratedKey = "feltthat.preferences.swiftdata.migrated"

    static func loadKnownEventIDs() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: knownEventIDsKey) ?? [])
    }

    static func saveKnownEventIDs(_ ids: Set<String>) {
        UserDefaults.standard.set(Array(ids), forKey: knownEventIDsKey)
    }

    static func loadJournalLegacy() -> [FeltJournalEntry] {
        guard !UserDefaults.standard.bool(forKey: journalMigratedKey) else { return [] }
        guard let data = UserDefaults.standard.data(forKey: journalKey),
              let entries = try? JSONDecoder().decode([FeltJournalEntry].self, from: data) else {
            return []
        }
        return entries
    }

    static func markJournalMigrated() {
        UserDefaults.standard.removeObject(forKey: journalKey)
        UserDefaults.standard.set(true, forKey: journalMigratedKey)
    }

    static let journalMigratedKey = "feltthat.journal.swiftdata.migrated"
}