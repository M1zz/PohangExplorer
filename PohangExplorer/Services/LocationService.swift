import CoreLocation

/// 도착 확인에만 쓰는 1회성 위치 조회. 백그라운드 추적은 하지 않는다.
@MainActor
final class LocationService: NSObject, CLLocationManagerDelegate {
    static let shared = LocationService()

    private let manager = CLLocationManager()
    private var waiters: [CheckedContinuation<CLLocation?, Never>] = []

    override private init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    /// 현재 위치. 권한이 없거나 `timeout` 안에 못 잡으면 nil.
    func currentLocation(timeout: Duration = .seconds(8)) async -> CLLocation? {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            return nil
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        default:
            break
        }
        if let recent = manager.location, recent.timestamp.timeIntervalSinceNow > -60 {
            return recent
        }

        return await withCheckedContinuation { continuation in
            waiters.append(continuation)
            manager.requestLocation()
            Task {
                try? await Task.sleep(for: timeout)
                self.resolve(nil)
            }
        }
    }

    private func resolve(_ location: CLLocation?) {
        let pending = waiters
        waiters.removeAll()
        pending.forEach { $0.resume(returning: location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        Task { @MainActor in self.resolve(location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.resolve(nil) }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                if !self.waiters.isEmpty { self.manager.requestLocation() }
            case .denied, .restricted:
                self.resolve(nil)
            default:
                break
            }
        }
    }
}
