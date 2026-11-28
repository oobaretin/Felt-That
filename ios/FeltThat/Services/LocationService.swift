import CoreLocation
import FeltThatCore

@MainActor
@Observable
final class LocationService: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var pendingStop: Task<Void, Never>?
    private var coordinateWaiters: [CheckedContinuation<Coordinate?, Never>] = []
    private var coordinateWaitTimeout: Task<Void, Never>?

    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var lastLocation: CLLocation?
    private(set) var isFetchingCoordinate = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorizationStatus = manager.authorizationStatus
        adoptCachedLocationIfNeeded()
    }

    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
    }

    /// Waits for a GPS fix (or cached manager.location). Returns `nil` if denied or timed out.
    func fetchCurrentCoordinate(timeout: TimeInterval = 15) async -> Coordinate? {
        adoptCachedLocationIfNeeded()
        if let existing = currentCoordinate {
            return existing
        }

        authorizationStatus = manager.authorizationStatus
        switch authorizationStatus {
        case .denied, .restricted:
            return nil
        case .notDetermined:
            requestWhenInUse()
        default:
            break
        }

        isFetchingCoordinate = true
        defer { isFetchingCoordinate = false }

        return await withCheckedContinuation { continuation in
            coordinateWaiters.append(continuation)
            coordinateWaitTimeout?.cancel()
            coordinateWaitTimeout = Task { @MainActor in
                try? await Task.sleep(for: .seconds(timeout))
                self.finishCoordinateWait(returning: self.currentCoordinate)
            }
            beginLocationUpdates()
        }
    }

    /// Call when the UI needs a fix (onboarding, zone editor).
    func beginLocationUpdates() {
        authorizationStatus = manager.authorizationStatus
        adoptCachedLocationIfNeeded()

        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
            manager.startUpdatingLocation()
            pendingStop?.cancel()
            pendingStop = Task { @MainActor in
                try? await Task.sleep(for: .seconds(12))
                manager.stopUpdatingLocation()
            }
        case .notDetermined:
            requestWhenInUse()
        default:
            break
        }
    }

    private func adoptCachedLocationIfNeeded() {
        guard lastLocation == nil, let cached = manager.location else { return }
        let age = abs(cached.timestamp.timeIntervalSinceNow)
        if age < 60 * 60 * 24 {
            lastLocation = cached
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                self.beginLocationUpdates()
            case .denied, .restricted:
                self.finishCoordinateWait(returning: nil)
            default:
                break
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let last = locations.last
        Task { @MainActor in
            self.lastLocation = last
            manager.stopUpdatingLocation()
            self.pendingStop?.cancel()
            self.finishCoordinateWait(returning: self.currentCoordinate)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.adoptCachedLocationIfNeeded()
            manager.stopUpdatingLocation()
            self.pendingStop?.cancel()
            self.finishCoordinateWait(returning: self.currentCoordinate)
        }
    }

    private func finishCoordinateWait(returning coordinate: Coordinate?) {
        coordinateWaitTimeout?.cancel()
        coordinateWaitTimeout = nil
        let waiters = coordinateWaiters
        coordinateWaiters.removeAll()
        for waiter in waiters {
            waiter.resume(returning: coordinate)
        }
    }

    var currentCoordinate: Coordinate? {
        adoptCachedLocationIfNeeded()
        guard let loc = lastLocation else { return nil }
        return Coordinate(latitude: loc.coordinate.latitude, longitude: loc.coordinate.longitude)
    }
}