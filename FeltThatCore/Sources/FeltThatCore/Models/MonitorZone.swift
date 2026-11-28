import Foundation

public enum DistanceUnit: String, Codable, CaseIterable, Sendable {
    case miles
    case kilometers

    public var displayName: String {
        switch self {
        case .miles: return "mi"
        case .kilometers: return "km"
        }
    }
}

public struct MonitorZone: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var coordinate: Coordinate
    public var radius: Double
    public var unit: DistanceUnit
    public var isPrimary: Bool
    /// US ZIP used to center this zone, when set via ZIP lookup (optional).
    public var postalCode: String?

    public init(
        id: UUID = UUID(),
        name: String,
        coordinate: Coordinate,
        radius: Double,
        unit: DistanceUnit,
        isPrimary: Bool = false,
        postalCode: String? = nil
    ) {
        self.id = id
        self.name = name
        self.coordinate = coordinate
        self.radius = radius
        self.unit = unit
        self.isPrimary = isPrimary
        self.postalCode = postalCode
    }

    /// Radius converted to kilometers for distance math.
    public var radiusKilometers: Double {
        switch unit {
        case .miles: return radius * 1.60934
        case .kilometers: return radius
        }
    }
}

public struct UserPreferences: Codable, Sendable {
    public var minimumMagnitude: Double
    public var distanceUnit: DistanceUnit
    public var feedPeriod: USGSFeedPeriod
    public var hasCompletedOnboarding: Bool

    public static let freeMinimumMagnitude = 2.5
    public static let proMinimumMagnitude = 1.0

    public init(
        minimumMagnitude: Double = UserPreferences.freeMinimumMagnitude,
        distanceUnit: DistanceUnit = .miles,
        feedPeriod: USGSFeedPeriod = .day,
        hasCompletedOnboarding: Bool = false
    ) {
        self.minimumMagnitude = minimumMagnitude
        self.distanceUnit = distanceUnit
        self.feedPeriod = feedPeriod
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
}