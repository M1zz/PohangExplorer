import Foundation

/// 지점 식별자. 고정 지점(호미곶)과 독립 지점 11곳.
/// 시작(서원)은 장소가 아니라서 여기 없다.
enum NodeID: String, Codable, CaseIterable, Identifiable {
    case jukdo, spacewalk, yeongildae, canal, steelworks
    case yeonohrang, oeosa, guryongpo
    case chilpo, igari, bogyeongsa
    case homigot

    var id: String { rawValue }

    static var independent: [NodeID] { allCases.filter { $0 != .homigot } }
}

/// 플레이어가 남긴 흔적의 값. 시스템이 준 것은 여기 들어오지 않는다.
enum TraceValue: Codable, Hashable {
    case text(String)
    case number(Int)
    case image(String)
    case audio(file: String, duration: Double, levels: [Float])
    case ordering([Int])
    case choice(index: Int?, text: String)
    case form([String: String])
}

struct Trace: Codable, Identifiable, Hashable {
    var id = UUID()
    let node: NodeID
    let slot: String
    let value: TraceValue
    var createdAt = Date()
}

enum Speaker: Codable, Hashable {
    case guide
    case player
    case voice(String)
    case system
}

enum Card: Codable, Hashable {
    case node(NodeID)
    case flicker
    case silk
    case sunrise(Date)
}

struct ChatMessage: Codable, Identifiable, Hashable {
    enum Content: Codable, Hashable {
        case text(String)
        case trace(UUID)
        case audio(file: String, duration: Double, levels: [Float])
        /// 앱에 들어 있는 실사 사진 (에셋 이름)
        case photo(String)
        case card(Card)
    }

    var id = UUID()
    let speaker: Speaker
    let content: Content
    var date = Date()
}

enum ChipAction: Codable, Hashable {
    case openMap
    case recheck(NodeID)
    case trustArrival(NodeID)
    case remindSunrise
    case openSilk
    case openFlicker
}

struct Chip: Codable, Hashable, Identifiable {
    let title: String
    let action: ChipAction
    var id: String { title }
}

/// 이야기가 지금 플레이어에게서 기다리는 입력.
enum Prompt: Codable, Hashable {
    case name
    case wish
    case chips([Chip])
    case trace(NodeID, String)
}

/// 여정 전체 상태. 순서가 아니라 상태로 이야기가 흐른다.
struct Journey: Codable {
    var playerName = ""
    var wish: String?
    var traces: [Trace] = []
    /// 흔적을 처음 완성한 순서. 이 순서가 비단의 실 배열이 된다.
    var visitOrder: [NodeID] = []
    var flickerAt: Date?
    var ritualAt: Date?
    var messages: [ChatMessage] = []
    /// 아직 "입력 중"으로 보여줄 메시지. 앱이 꺼져도 이어서 도착한다.
    var queue: [ChatMessage] = []
    var prompt: Prompt?
    var activeNode: NodeID?
    var startedAt = Date()

    func latest(_ node: NodeID, _ slot: String) -> Trace? {
        traces.last { $0.node == node && $0.slot == slot }
    }

    func trace(id: UUID) -> Trace? {
        traces.first { $0.id == id }
    }

    var hasSeenSilk: Bool { flickerAt != nil }
}
