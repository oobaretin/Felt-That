import XCTest
@testable import FeltThatCore

final class HaversineTests: XCTestCase {
    func testSamePointZeroDistance() {
        let c = Coordinate(latitude: 37.7749, longitude: -122.4194)
        let d = Haversine.distanceKilometers(from: c, to: c)
        XCTAssertEqual(d, 0, accuracy: 0.001)
    }

    /// San Francisco to Los Angeles ~ 559 km.
    func testSanFranciscoToLosAngeles() {
        let sf = Coordinate(latitude: 37.7749, longitude: -122.4194)
        let la = Coordinate(latitude: 34.0522, longitude: -118.2437)
        let d = Haversine.distanceKilometers(from: sf, to: la)
        XCTAssertEqual(d, 559, accuracy: 25)
    }

    func testWithinRadiusMiles() {
        let zone = MonitorZone(
            name: "Home",
            coordinate: Coordinate(latitude: 37.7749, longitude: -122.4194),
            radius: 50,
            unit: .miles
        )
        // ~30 miles north-east-ish point still inside 50 mi
        let nearby = Coordinate(latitude: 38.2, longitude: -122.0)
        XCTAssertTrue(Haversine.isWithinRadius(event: nearby, zone: zone))

        let far = Coordinate(latitude: 40.0, longitude: -122.4194)
        XCTAssertFalse(Haversine.isWithinRadius(event: far, zone: zone))
    }

    func testEventFilterDedupesByZone() {
        let zone = MonitorZone(
            name: "A",
            coordinate: Coordinate(latitude: 0, longitude: 0),
            radius: 1000,
            unit: .kilometers
        )
        let event = EarthquakeEvent(
            id: "us7000abc",
            magnitude: 3.0,
            place: "Test",
            time: .now,
            depthKm: 10,
            coordinate: Coordinate(latitude: 0.1, longitude: 0.1),
            detailURL: nil
        )
        let matches = EventFilter.filter(events: [event, event], zones: [zone], minimumMagnitude: 2.5)
        XCTAssertEqual(matches.count, 1)
    }

    func testMinimumMagnitudeFilter() {
        let zone = MonitorZone(
            name: "A",
            coordinate: Coordinate(latitude: 0, longitude: 0),
            radius: 1000,
            unit: .kilometers
        )
        let weak = EarthquakeEvent(
            id: "1",
            magnitude: 2.0,
            place: "Test",
            time: .now,
            depthKm: 5,
            coordinate: Coordinate(latitude: 0, longitude: 0),
            detailURL: nil
        )
        let matches = EventFilter.filter(events: [weak], zones: [zone], minimumMagnitude: 2.5)
        XCTAssertTrue(matches.isEmpty)
    }
}