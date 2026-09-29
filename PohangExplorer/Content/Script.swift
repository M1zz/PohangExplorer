import Foundation

/// 지점에 속하지 않는 대사: 서원(시작), 깜빡임(절정), 제사(피날레).
enum Script {
    static let guideName = "일관"

    // MARK: 1단 서원

    static let opening = [
        "갑자기 연락드려 미안해요. 저는 영일현의 일관이에요. 해를 지켜보는 일을 해요.",
        "해가 흔들리고 있어요.",
        "천 년 전, 세오녀가 짠 비단으로 해를 붙잡았던 곳이 여기 포항이에요. 그 비단이 다 풀렸어요.",
        "새 비단이 필요해요. 그런데 이번 비단은 실로 짜지 않아요. 누군가 걸어온 길로 짜요.",
        "먼저, 뭐라고 부르면 될까요?",
    ]

    static let askWish = [
        "{name}님. 반가워요.",
        "하나만 더 물을게요. 이게 비단의 첫 줄이 될 거예요.",
        "{name}님은 이번 여행에서 무엇을 되찾고 싶어요? 한 문장이면 돼요.",
    ]

    static let afterWish = [
        "받았어요. 이 문장은 마지막 날까지 제가 간직할게요.",
        "포항 곳곳 열한 자리에 실을 걸어뒀어요. 지도는 처음부터 다 열려 있어요.",
        "순서는 없어요. 다 갈 필요도 없어요. 무엇을 고르고 무엇을 두고 갈지는 {name}님이 정해요.",
        "가는 곳마다 흔적을 하나씩 남겨주세요. 문장이든, 사진이든, 숫자든.",
        "제가 드리는 건 없어요. {name}님이 남긴 것만 비단에 올라가요.",
        "마지막은 호미곶이에요. 해가 뜨는 시각에만 열려요.",
    ]

    static let wishFirst = "먼저 첫 문장부터 받을게요. 무엇을 되찾고 싶은지요."

    // MARK: 2단 수집 공통

    static let revisit = "여기엔 이미 {name}님 흔적이 있어요. 새로 남기면 그 위에 덧짜요."
    static let trusted = "좋아요, 믿을게요."
    static let afterNode = "다음은 어디로 갈래요? 쉬어도 괜찮아요."

    static func tooFar(_ node: Node, meters: Double) -> String {
        let distance = meters >= 1000
            ? String(format: "%.1fkm", meters / 1000)
            : "\(Int(meters))m"
        return "지금 위치는 \(node.name)에서 \(distance)쯤 떨어져 있어요. 도착하면 다시 불러주세요."
    }

    static let noLocation = "위치를 확인하지 못했어요. 현장에 있다면 그냥 알려주세요. 믿을게요."

    // MARK: 3단 깜빡임

    static let flicker = [
        "{name}님, 방금 봤어요? 해가 깜빡였어요.",
        "{name}님이 남긴 흔적 세 개가 처음으로 이어졌어요. 한 번 볼래요?",
    ]

    static let flickerSystem = "어디선가 해가 한 번 깜빡였어요."

    // MARK: 4단 제사

    static let homigotNeedsMore = [
        "호미곶은 마지막 자리예요.",
        "제사를 올리려면 흔적이 조금 더 필요해요. 세 곳쯤 걸어오면 열려요.",
    ]

    static let homigotLocked = [
        "호미곶은 해 뜰 무렵에만 열려요.",
    ]

    static func sunriseNotice(_ sunrise: Date) -> String {
        "다음 일출은 \(sunrise.koreanDayTime)이에요. 45분 전부터 열어둘게요."
    }

    static let reminderSet = "일출 한 시간 전에 알려드릴게요."

    static let confession = [
        "왔군요, {name}님. 아직 어두워요.",
        "제사를 올리기 전에 고백할 게 있어요.",
        "영일대에 있던 그 기록, 실패한 사람의 기록이요. 그거 제가 쓴 거예요.",
        "저는 오래전에 남의 비단을 들고 여기 왔어요. 사고, 받고, 빌린 것들로요. 해는 그걸 알아보지 못했어요.",
        "그래서 이번엔 아무것도 드리지 않았어요. {name}님이 직접 남긴 것만 모았어요.",
        "그리고 하나 더. 해는 흔들린 적이 없어요.",
        "흔들린 건 해를 보는 눈이었어요. 제 눈이요. 어쩌면 {name}님 눈도요.",
        "상생의 손을 보세요. 왼손은 육지에, 오른손은 바다에 있어요. 둘이 맞아야 완성돼요.",
    ]

    /// 고백 뒤에 보내는 상생의 손 두 장.
    static let handPhotos = ["photo_homigot_land", "photo_homigot_sea"]

    static let leftHand = "왼손에는 {name}님이 처음 쓴 문장을 올릴게요."

    static func fireLine(temperature: Int) -> String {
        switch temperature {
        case ..<1000: "불을 붙여요. \(temperature)℃. 불꽃이 낮게, 오래 타요."
        case 1000..<1600: "불을 붙여요. \(temperature)℃. 불꽃이 곧게 서요."
        default: "불을 붙여요. \(temperature)℃. 불꽃이 하늘로 치솟아요."
        }
    }

    static func ending(choice: TraceValue?) -> String {
        guard case let .choice(index, text)? = choice else {
            return "이 비단은 귀비고에 넣지 않을게요. {name}님이 가져가요."
        }
        switch index {
        case 0: return "해를 되살린 건 {name}님이에요. 그러니 이 비단은 {name}님 거예요."
        case 1: return "해는 해의 것이에요. 우리는 맞이했을 뿐이에요. 걸어온 길도 걸어온 사람의 것이고요."
        case 2: return "누구의 것도 아니어서, 누구나 맞이할 수 있어요. 오늘은 {name}님이 맞이했어요."
        default: return "오어사에서 {name}님이 그랬죠. “\(text)” 그 말로 마무리할게요."
        }
    }

    static let woven = "비단이 다 짜였어요."
    static let afterRitual = "안 간 곳은 아직 짜지 않은 실로 남겨뒀어요. 언제든 다시 와요."
}

extension Date {
    /// "내일 오전 6:21" 같은 한국어 표기.
    var koreanDayTime: String {
        let calendar = SunClock.korea
        let day: String
        if calendar.isDateInToday(self) {
            day = "오늘"
        } else if calendar.isDateInTomorrow(self) {
            day = "내일"
        } else {
            day = formatted(.dateTime.month().day().locale(Locale(identifier: "ko_KR")))
        }
        let time = formatted(.dateTime.hour().minute().locale(Locale(identifier: "ko_KR")))
        return "\(day) \(time)"
    }
}
