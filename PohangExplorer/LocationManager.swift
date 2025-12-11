import Foundation
import CoreLocation
import SwiftData
import UserNotifications

/// 위치 기반 스탬프 투어를 위한 위치 관리자
class StampTourLocationManager: NSObject, ObservableObject {
    static let shared = StampTourLocationManager()

    private let locationManager = CLLocationManager()
    private var modelContext: ModelContext?

    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation?

    // 스탬프 수집 가능 반경 (미터)
    private let stampCollectionRadius: CLLocationDistance = 100.0

    override private init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
        authorizationStatus = locationManager.authorizationStatus
    }

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    /// 위치 권한 요청
    func requestLocationPermission() {
        print("📍 위치 권한 요청")
        locationManager.requestAlwaysAuthorization()
    }

    /// 알림 권한 요청
    func requestNotificationPermission() {
        print("🔔 알림 권한 요청")
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("✅ 알림 권한 승인됨")
            } else {
                print("❌ 알림 권한 거부됨: \(error?.localizedDescription ?? "알 수 없는 오류")")
            }
        }
    }

    /// 위치 업데이트 시작
    func startMonitoring() {
        print("📍 위치 모니터링 시작")
        locationManager.startUpdatingLocation()
    }

    /// 위치 업데이트 중지
    func stopMonitoring() {
        print("📍 위치 모니터링 중지")
        locationManager.stopUpdatingLocation()
    }

    /// 특정 장소에 대한 지오펜스 설정
    func setupGeofence(for place: Place) {
        guard place.isGeofenceEnabled else {
            print("⚠️ 지오펜스 비활성화된 장소: \(place.name)")
            return
        }

        let region = CLCircularRegion(
            center: place.coordinate,
            radius: stampCollectionRadius,
            identifier: place.id.uuidString
        )
        region.notifyOnEntry = true
        region.notifyOnExit = false

        locationManager.startMonitoring(for: region)
        print("✅ 지오펜스 설정: \(place.name) (반경 \(stampCollectionRadius)m)")
    }

    /// 모든 장소에 대한 지오펜스 설정
    func setupGeofences(for places: [Place]) {
        // 기존 지오펜스 모두 제거
        for region in locationManager.monitoredRegions {
            locationManager.stopMonitoring(for: region)
        }

        // 새로운 지오펜스 설정 (최대 20개 제한)
        let enabledPlaces = places.filter { $0.isGeofenceEnabled && !$0.hasStamp }
        let placesToMonitor = Array(enabledPlaces.prefix(20))

        print("📍 지오펜스 설정 시작: \(placesToMonitor.count)개 장소")
        for place in placesToMonitor {
            setupGeofence(for: place)
        }
    }

    /// 지오펜스 제거
    func removeGeofence(for place: Place) {
        let regionToRemove = locationManager.monitoredRegions.first { region in
            region.identifier == place.id.uuidString
        }

        if let region = regionToRemove {
            locationManager.stopMonitoring(for: region)
            print("🗑️ 지오펜스 제거: \(place.name)")
        }
    }

    /// 현재 위치에서 스탬프 수집 가능한 장소 확인
    func checkNearbyPlaces(places: [Place]) -> [Place] {
        guard let currentLocation = currentLocation else { return [] }

        let nearbyPlaces = places.filter { place in
            let placeLocation = CLLocation(latitude: place.latitude, longitude: place.longitude)
            let distance = currentLocation.distance(from: placeLocation)
            return distance <= stampCollectionRadius && !place.hasStamp
        }

        return nearbyPlaces
    }

    /// 로컬 푸시 알림 전송
    private func sendLocalNotification(for place: Place) {
        let content = UNMutableNotificationContent()
        content.title = "스탬프 수집 가능!"
        content.body = "\(place.name)에 도착했습니다. 지금 스탬프를 받으세요!"
        content.sound = .default
        content.badge = 1
        content.userInfo = ["placeId": place.id.uuidString]

        // 즉시 알림
        let request = UNNotificationRequest(
            identifier: place.id.uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ 알림 전송 실패: \(error.localizedDescription)")
            } else {
                print("✅ 알림 전송 성공: \(place.name)")
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension StampTourLocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        print("📍 위치 권한 상태 변경: \(authorizationStatus.rawValue)")

        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            startMonitoring()
        case .denied, .restricted:
            print("❌ 위치 권한 거부됨")
        case .notDetermined:
            print("⚠️ 위치 권한 미결정")
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        print("📍 위치 업데이트: \(location.coordinate.latitude), \(location.coordinate.longitude)")
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard let circularRegion = region as? CLCircularRegion else { return }
        print("✅ 지역 진입: \(region.identifier)")

        // 장소 찾기 및 알림 전송
        guard let modelContext = modelContext else {
            print("❌ ModelContext 없음")
            return
        }

        let placeId = UUID(uuidString: region.identifier)
        let descriptor = FetchDescriptor<Place>(
            predicate: #Predicate { place in
                place.id == placeId
            }
        )

        do {
            let places = try modelContext.fetch(descriptor)
            if let place = places.first, !place.hasStamp {
                print("🎯 스탬프 수집 가능한 장소 발견: \(place.name)")
                sendLocalNotification(for: place)
            }
        } catch {
            print("❌ 장소 조회 실패: \(error.localizedDescription)")
        }
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        print("👋 지역 이탈: \(region.identifier)")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ 위치 관리자 오류: \(error.localizedDescription)")
    }

    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        print("❌ 지오펜스 모니터링 실패: \(region?.identifier ?? "알 수 없음"), \(error.localizedDescription)")
    }
}
