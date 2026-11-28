import Foundation
import CoreLocation

public struct EarthquakeEvent: Identifiable, Codable, Hashable, Sendable, Equatable {
    public let id: String
    public let magnitude: Double
    public let place: String
    public let time: Date
    public let depthKm: Double
    public let coordinate: Coordinate
    public let detailURL: URL?
    public let tsunami: Bool

    public init(
        id: String,
        magnitude: Double,
        place: String,
        time: Date,
        depthKm: Double,
        coordinate: Coordinate,
        detailURL: URL?,
        tsunami: Bool = false
    ) {
        self.id = id
        self.magnitude = magnitude
        self.place = place
        self.time = time
        self.depthKm = depthKm
        self.coordinate = coordinate
        self.detailURL = detailURL
        self.tsunami = tsunami
    }

    public var clLocation: CLLocation {
        CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
}

public struct Coordinate: Codable, Hashable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}