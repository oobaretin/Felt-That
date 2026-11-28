import Foundation

public enum USGSClientError: Error, LocalizedError, Sendable {
    case rateLimited
    case invalidResponse
    case network(Error)

    public var errorDescription: String? {
        switch self {
        case .rateLimited:
            return "Please wait before refreshing again."
        case .invalidResponse:
            return "Could not read earthquake data from USGS."
        case .network(let error):
            return error.localizedDescription
        }
    }
}

public struct USGSFetchCache: Sendable {
    public var lastFetchDate: Date?
    public var minimumInterval: TimeInterval

    public init(minimumInterval: TimeInterval = 60) {
        self.minimumInterval = minimumInterval
    }

    public mutating func shouldAllowFetch(at date: Date = .now) -> Bool {
        guard let last = lastFetchDate else { return true }
        return date.timeIntervalSince(last) >= minimumInterval
    }

    public mutating func recordFetch(at date: Date = .now) {
        lastFetchDate = date
    }
}

public actor USGSEarthquakeClient {
    /// Guard against oversized or malicious responses (USGS feeds are well under this).
    public static let maxResponseBytes = 25_000_000

    private let session: URLSession
    private var cache = USGSFetchCache(minimumInterval: 60)

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func setMinimumInterval(_ interval: TimeInterval) {
        cache.minimumInterval = interval
    }

    public func fetch(period: USGSFeedPeriod) async throws -> [EarthquakeEvent] {
        guard cache.shouldAllowFetch() else {
            throw USGSClientError.rateLimited
        }

        do {
            let (data, response) = try await session.data(from: period.feedURL)
            guard data.count <= Self.maxResponseBytes else {
                throw USGSClientError.invalidResponse
            }
            guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                throw USGSClientError.invalidResponse
            }
            let events = try USGSParser.parse(data: data)
            cache.recordFetch()
            return dedupe(events)
        } catch let error as USGSClientError {
            throw error
        } catch {
            throw USGSClientError.network(error)
        }
    }

    /// Bypass rate limit for pull-to-refresh when interval elapsed (same as fetch).
    public func forceFetchIfAllowed(period: USGSFeedPeriod) async throws -> [EarthquakeEvent] {
        try await fetch(period: period)
    }

    private func dedupe(_ events: [EarthquakeEvent]) -> [EarthquakeEvent] {
        var seen = Set<String>()
        return events.filter { seen.insert($0.id).inserted }
    }
}