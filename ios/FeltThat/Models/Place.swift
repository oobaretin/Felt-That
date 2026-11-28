import Foundation
import SwiftData
import FeltThatCore

/// Persisted watch zone (SwiftData). Maps to `MonitorZone` for USGS filtering in FeltThatCore.
@Model
final class Place {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var radius: Double
    var unitRaw: String
    var isPrimary: Bool
    var sortOrder: Int
    var createdAt: Date
    var postalCode: String?

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        radius: Double,
        unit: DistanceUnit,
        isPrimary: Bool,
        sortOrder: Int,
        createdAt: Date = .now,
        postalCode: String? = nil
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.unitRaw = unit.rawValue
        self.isPrimary = isPrimary
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.postalCode = postalCode
    }

    convenience init(zone: MonitorZone, sortOrder: Int) {
        self.init(
            id: zone.id,
            name: zone.name,
            latitude: zone.coordinate.latitude,
            longitude: zone.coordinate.longitude,
            radius: zone.radius,
            unit: zone.unit,
            isPrimary: zone.isPrimary,
            sortOrder: sortOrder,
            postalCode: zone.postalCode
        )
    }

    var unit: DistanceUnit {
        get { DistanceUnit(rawValue: unitRaw) ?? .miles }
        set { unitRaw = newValue.rawValue }
    }

    var monitorZone: MonitorZone {
        MonitorZone(
            id: id,
            name: name,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            radius: radius,
            unit: unit,
            isPrimary: isPrimary,
            postalCode: postalCode
        )
    }

    func apply(_ zone: MonitorZone, sortOrder: Int) {
        id = zone.id
        name = zone.name
        latitude = zone.coordinate.latitude
        longitude = zone.coordinate.longitude
        radius = zone.radius
        unit = zone.unit
        isPrimary = zone.isPrimary
        self.sortOrder = sortOrder
        postalCode = zone.postalCode
    }
}