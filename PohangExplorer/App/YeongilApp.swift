import SwiftUI

@main
struct YeongilApp: App {
    @State private var store = JourneyStore()
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(router)
                .tint(Theme.dawn)
        }
    }
}

enum AppTab: Hashable {
    case chat, map, silk
}

@MainActor
@Observable
final class Router {
    var tab: AppTab = .chat
    var showFlicker = false
    var showSettings = false
    var selectedNode: NodeID?

    /// 이야기 쪽 동작은 store가, 화면 이동은 router가 맡는다.
    func handle(_ action: ChipAction, store: JourneyStore) {
        switch action {
        case .openMap: tab = .map
        case .openSilk: tab = .silk
        case .openFlicker: showFlicker = true
        default: store.handle(action)
        }
    }

    func begin(_ node: NodeID, store: JourneyStore) {
        selectedNode = nil
        tab = .chat
        store.begin(node)
    }
}
