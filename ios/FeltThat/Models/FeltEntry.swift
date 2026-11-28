import Foundation
import SwiftData

@Model
final class FeltEntry {
    @Attribute(.unique) var id: UUID
    var earthquakeID: String
    var feltAt: Date
    var note: String
    var intensity: Int

    init(
        id: UUID = UUID(),
        earthquakeID: String,
        feltAt: Date = .now,
        note: String = "",
        intensity: Int = 3
    ) {
        self.id = id
        self.earthquakeID = earthquakeID
        self.feltAt = feltAt
        self.note = note
        self.intensity = intensity
    }

    convenience init(entry: FeltJournalEntry) {
        self.init(
            id: entry.id,
            earthquakeID: entry.earthquakeID,
            feltAt: entry.feltAt,
            note: entry.note,
            intensity: entry.intensity
        )
    }

    var journalEntry: FeltJournalEntry {
        FeltJournalEntry(
            id: id,
            earthquakeID: earthquakeID,
            feltAt: feltAt,
            note: note,
            intensity: intensity
        )
    }
}