import SwiftUI
import SwiftData

@main
struct PohangExplorerApp: App {
    @StateObject private var locationManager = StampTourLocationManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationManager)
                .onAppear {
                    // 위치 및 알림 권한 요청
                    locationManager.requestLocationPermission()
                    locationManager.requestNotificationPermission()
                }
        }
        .modelContainer(for: [Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self, PlayerProfile.self, ActiveQuest.self, RestaurantVisit.self])
    }
}
