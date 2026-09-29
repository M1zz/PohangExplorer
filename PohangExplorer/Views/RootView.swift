import SwiftUI

struct RootView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        @Bindable var router = router

        TabView(selection: $router.tab) {
            ChatView()
                .tabItem { Label("대화", systemImage: "bubble.left.and.bubble.right") }
                .tag(AppTab.chat)
            NodeMapView()
                .tabItem { Label("지도", systemImage: "map") }
                .tag(AppTab.map)
            SilkTab()
                .tabItem { Label("비단", systemImage: "scroll") }
                .tag(AppTab.silk)
        }
        .fullScreenCover(isPresented: $router.showFlicker) {
            FlickerView()
        }
        .sheet(isPresented: $router.showSettings) {
            SettingsView()
        }
        .task { store.bootstrap() }
    }
}
