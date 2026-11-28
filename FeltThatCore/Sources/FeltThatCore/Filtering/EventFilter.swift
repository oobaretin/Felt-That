import Foundation

public struct ZoneEventMatch: Identifiable, Hashable, Sendable {
    public var id: String { "\(event.id)-\(zone.id.uuidString)" }
    public let event: EarthquakeEvent
    public let zone: MonitorZone
    public let distanceKm: Double

    public var distanceInZoneUnit: Double {
        switch zone.unit {
        case .miles: return distanceKm / 1.60934
        case .kilometers: return distanceKm
        }
    }
}

public enum EventFilter {
    public static func filter(
        events: [EarthquakeEvent],
        zones: [MonitorZone],
        minimumMagnitude: Double
    ) -> [ZoneEventMatch] {
        var results: [ZoneEventMatch] = []
        var seen = Set<String>()

        let qualifying = events.filter { $0.magnitude >= minimumMagnitude }

        for event in qualifying {
            for zone in zones {
                let km = Haversine.distanceKilometers(from: zone.coordinate, to: event.coordinate)
                guard km <= zone.radiusKilometers else { continue }
                let key = "\(event.id)-\(zone.id)"
                guard seen.insert(key).inserted else { continue }
                results.append(ZoneEventMatch(event: event, zone: zone, distanceKm: km))
            }
        }

        return results.sorted { $0.event.time > $1.event.time }
    }

    public static func newEvents(
        since lastKnownIDs: Set<String>,
        in matches: [ZoneEventMatch]
    ) -> [ZoneEventMatch] {
        matches.filter { !lastKnownIDs.contains($0.event.id) }
    }
}