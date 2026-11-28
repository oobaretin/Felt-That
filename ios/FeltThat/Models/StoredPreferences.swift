import Foundation
import SwiftData
import FeltThatCore

@Model
final class StoredPreferences {
    static let singletonKey = "app-settings-v1"

    @Attribute(.unique) var key: String
    var minimumMagnitude: Double
    var distanceUnitRaw: String
    var feedPeriodRaw: String
    var hasCompletedOnboarding: Bool

    init(
        key: String = StoredPreferences.singletonKey,
        minimumMagnitude: Double = UserPreferences.freeMinimumMagnitude,
        distanceUnit: DistanceUnit = .miles,
        feedPeriod: USGSFeedPeriod = .day,
        hasCompletedOnboarding: Bool = false
    ) {
        self.key = key
        self.minimumMagnitude = minimumMagnitude
        self.distanceUnitRaw = distanceUnit.rawValue
        self.feedPeriodRaw = feedPeriod.rawValue
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    convenience init(prefs: UserPreferences) {
        self.init(
            minimumMagnitude: prefs.minimumMagnitude,
            distanceUnit: prefs.distanceUnit,
            feedPeriod: prefs.feedPeriod,
            hasCompletedOnboarding: prefs.hasCompletedOnboarding
        )
    }

    var userPreferences: UserPreferences {
        UserPreferences(
            minimumMagnitude: minimumMagnitude,
            distanceUnit: DistanceUnit(rawValue: distanceUnitRaw) ?? .miles,
            feedPeriod: USGSFeedPeriod(rawValue: feedPeriodRaw) ?? .day,
            hasCompletedOnboarding: hasCompletedOnboarding
        )
    }

    func apply(_ prefs: UserPreferences) {
        minimumMagnitude = prefs.minimumMagnitude
        distanceUnitRaw = prefs.distanceUnit.rawValue
        feedPeriodRaw = prefs.feedPeriod.rawValue
        hasCompletedOnboarding = prefs.hasCompletedOnboarding
    }
}