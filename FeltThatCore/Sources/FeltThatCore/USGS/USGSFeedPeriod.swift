import Foundation

/// USGS GeoJSON summary feeds (free, no API key).
/// See: https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php
public enum USGSFeedPeriod: String, Codable, CaseIterable, Sendable {
    case hour
    case day
    case week

    public var feedURL: URL {
        switch self {
        case .hour:
            URL(string: "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_hour.geojson")!
        case .day:
            URL(string: "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson")!
        case .week:
            URL(string: "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_week.geojson")!
        }
    }

    public var displayName: String {
        switch self {
        case .hour: return "Past hour"
        case .day: return "Past 24 hours"
        case .week: return "Past 7 days"
        }
    }
}