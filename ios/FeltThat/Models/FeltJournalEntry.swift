import Foundation

struct FeltJournalEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let earthquakeID: String
    let feltAt: Date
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
}