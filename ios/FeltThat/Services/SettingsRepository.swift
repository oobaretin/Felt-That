import Foundation
import SwiftData
import FeltThatCore

/// SwiftData for app preferences and local felt journal (migrated off UserDefaults).
@MainActor
final class SettingsRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func loadPreferences() throws -> UserPreferences {
        try migratePreferencesIfNeeded()
        if let stored = try fetchPreferencesRow() {
            return stored.userPreferences
        }
        return UserPreferences()
    }

    func savePreferences(_ prefs: UserPreferences) throws {
        if let row = try fetchPreferencesRow() {
            row.apply(prefs)
        } else {
            context.insert(StoredPreferences(prefs: prefs))
        }
        try context.save()
    }

    func loadJournal() throws -> [FeltJournalEntry] {
        try migrateJournalIfNeeded()
        var descriptor = FetchDescriptor<FeltEntry>(
            sortBy: [SortDescriptor(\.feltAt, order: .reverse)]
        )
        return try context.fetch(descriptor).map(\.journalEntry)
    }

    func saveJournal(_ entries: [FeltJournalEntry]) throws {
        let existing = try context.fetch(FetchDescriptor<FeltEntry>())
        existing.forEach { context.delete($0) }
        for entry in entries {
            context.insert(FeltEntry(entry: entry))
        }
        try context.save()
    }

    private func fetchPreferencesRow() throws -> StoredPreferences? {
        let singletonKey = StoredPreferences.singletonKey
        var descriptor = FetchDescriptor<StoredPreferences>(
            predicate: #Predicate<StoredPreferences> { row in row.key == singletonKey }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func migratePreferencesIfNeeded() throws {
        guard try fetchPreferencesRow() == nil else { return }
        guard !UserDefaults.standard.bool(forKey: Persistence.prefsMigratedKey) else {
            context.insert(StoredPreferences())
            try context.save()
            return
        }
        let legacy = Persistence.loadPreferencesLegacy()
        context.insert(StoredPreferences(prefs: legacy))
        try context.save()
        Persistence.markPreferencesMigrated()
    }

    private func migrateJournalIfNeeded() throws {
        let count = try context.fetchCount(FetchDescriptor<FeltEntry>())
        guard count == 0 else { return }
        let legacy = Persistence.loadJournalLegacy()
        guard !legacy.isEmpty else { return }
        for entry in legacy {
            context.insert(FeltEntry(entry: entry))
        }
        try context.save()
        Persistence.markJournalMigrated()
    }
}