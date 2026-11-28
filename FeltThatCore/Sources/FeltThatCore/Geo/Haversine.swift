import Foundation

public enum Haversine {
    private static let earthRadiusKm = 6371.0

    /// Great-circle distance between two coordinates in kilometers.
    public static func distanceKilometers(
        from: Coordinate,
        to: Coordinate
    ) -> Double {
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let dLat = (to.latitude - from.latitude) * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180

        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadiusKm * c
    }

    public static func isWithinRadius(
        event: Coordinate,
        zone: MonitorZone
    ) -> Bool {
        let km = distanceKilometers(from: zone.coordinate, to: event)
        return km <= zone.radiusKilometers
    }

    public static func distanceDisplay(
        from zone: MonitorZone,
        to event: Coordinate
    ) -> (value: Double, unit: DistanceUnit) {
        let km = distanceKilometers(from: zone.coordinate, to: event)
        switch zone.unit {
        case .kilometers:
            return (km, .kilometers)
        case .miles:
            return (km / 1.60934, .miles)
        }
    }
}