import Foundation

struct USGSFeatureCollection: Decodable {
    let features: [USGSFeature]
}

struct USGSFeature: Decodable {
    let id: String
    let properties: USGSProperties
    let geometry: USGSGeometry
}

struct USGSProperties: Decodable {
    let mag: Double?
    let place: String?
    let time: Double?
    let url: String?
    let tsunami: Int?
    let ids: String?
}

struct USGSGeometry: Decodable {
    let coordinates: [Double]
}

extension EarthquakeEvent {
    init?(feature: USGSFeature) {
        guard let mag = feature.properties.mag,
              let timeMs = feature.properties.time else { return nil }
        let coords = feature.geometry.coordinates
        guard coords.count >= 2 else { return nil }

        let eventID = feature.properties.ids?.split(separator: ",").first.map(String.init)
            ?? feature.id

        self.init(
            id: eventID,
            magnitude: mag,
            place: feature.properties.place ?? "Unknown location",
            time: Date(timeIntervalSince1970: timeMs / 1000),
            depthKm: coords.count > 2 ? coords[2] : 0,
            coordinate: Coordinate(latitude: coords[1], longitude: coords[0]),
            detailURL: feature.properties.url.flatMap(URL.init(string:)),
            tsunami: (feature.properties.tsunami ?? 0) == 1
        )
    }
}

public enum USGSParser {
    public static func parse(data: Data) throws -> [EarthquakeEvent] {
        let collection = try JSONDecoder().decode(USGSFeatureCollection.self, from: data)
        return collection.features.compactMap(EarthquakeEvent.init(feature:))
    }
}