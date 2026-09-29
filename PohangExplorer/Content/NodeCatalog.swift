import CoreLocation
import Foundation

// MARK: - 콘텐츠 타입

/// 대사 한 줄. `{name}`은 플레이어 이름으로 바뀐다.
struct Line {
    let speaker: Speaker
    let text: String
    /// 있으면 글 대신 사진 한 장을 보낸다.
    var photo: String? = nil
}

private func g(_ text: String) -> Line { Line(speaker: .guide, text: text) }
private func pic(_ asset: String) -> Line { Line(speaker: .guide, text: "", photo: asset) }
private func voice(_ name: String, _ text: String) -> Line { Line(speaker: .voice(name), text: text) }

enum Zone: String, CaseIterable {
    case downtown, south, north, finale

    var title: String {
        switch self {
        case .downtown: "도심권"
        case .south: "남부권"
        case .north: "북부권"
        case .finale: "호미곶"
        }
    }

    var summary: String {
        switch self {
        case .downtown: "도보와 시내버스로 묶이는 반나절 덩어리예요."
        case .south: "오천·동해면·구룡포 방면. 호미곶 전날 오후와 잘 이어져요."
        case .north: "흥해·청하·송라 방면. 7번 국도 북상 드라이브로 묶여요."
        case .finale: "유일한 고정점. 해 뜨는 시각에만 열려요."
        }
    }
}

struct FieldSpec: Hashable {
    let id: String
    let label: String
    let numeric: Bool
    let placeholder: String
}

enum SlotKind {
    case text(placeholder: String)
    case number(unit: String)
    case photo
    /// 손글씨·손그림. 타이핑이 아니라 손으로 남긴다.
    case drawing(guide: String)
    case audio(maxSeconds: Double)
    case ordering(cards: [String])
    case choice(options: [String], customPlaceholder: String)
    case form(fields: [FieldSpec])
}

struct TraceSlot {
    let id: String
    /// 흔적 목록·지점 상세에 보이는 짧은 이름.
    let title: String
    let prompt: String
    let kind: SlotKind
    var optional = false
    let reaction: String
}

struct Node: Identifiable {
    let id: NodeID
    let name: String
    let silkName: String
    let zone: Zone
    let latitude: Double
    let longitude: Double
    /// 도착으로 인정하는 반경(m).
    let radius: Double
    let threadHex: String
    let tags: [String]
    let summary: String
    let notes: [String]
    /// 아직 비단을 못 본 상태 / 이미 본 상태. 어느 순서로 와도 말이 되게 두 변주만 둔다.
    let before: [Line]
    let after: [Line]
    let mission: [Line]
    var nightMission: [Line]? = nil
    let slots: [TraceSlot]
    let weaveHint: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - 카탈로그

enum Catalog {
    static let storyCards = [
        "동해 바닷가에 연오랑과 세오녀 부부가 살았다.",
        "연오랑이 바위에 올라 해초를 따는데, 바위가 그를 싣고 바다를 건너갔다.",
        "세오녀도 남편을 찾아 바위에 오르자, 바위는 그녀도 싣고 떠났다.",
        "두 사람이 떠나자 신라의 해와 달이 빛을 잃었다.",
        "사신이 찾아오자 연오랑은 세오녀가 짠 비단을 내어주며 이것으로 하늘에 제사를 지내라 했다.",
        "비단으로 제사를 올리자 해와 달이 빛을 되찾았고, 제사 지낸 곳을 영일이라 불렀다.",
    ]

    /// 화면에 처음 놓이는 순서. 정답 순서가 아니다.
    static let shuffledCardOrder = [3, 0, 5, 2, 4, 1]

    static let oeosaOptions = [
        "되살린 사람의 것",
        "되살아난 그 자신의 것",
        "누구의 것도 아니다",
    ]

    static let steelFields = [
        FieldSpec(id: "temperature", label: "쇳물 온도 (℃)", numeric: true, placeholder: "현장 게시물의 숫자"),
        FieldSpec(id: "year", label: "첫 쇳물이 나온 해", numeric: true, placeholder: "연도"),
        FieldSpec(id: "steps", label: "공정 단계 수", numeric: true, placeholder: "단계"),
    ]

    static let letterFields = [
        FieldSpec(id: "recipient", label: "편지를 받을 사람", numeric: false, placeholder: "전시물에서 찾은 이름"),
        FieldSpec(id: "reply", label: "답장 한 줄", numeric: false, placeholder: "백 년 늦은 답장"),
    ]

    static func node(_ id: NodeID) -> Node {
        all.first { $0.id == id }!
    }

    static let all: [Node] = [
        // MARK: 도심권
        Node(
            id: .jukdo, name: "죽도시장", silkName: "비린내 나는 비단", zone: .downtown,
            latitude: 36.0343, longitude: 129.3653, radius: 400, threadHex: "5B8DB8",
            tags: ["무료 · 방문만", "저강도"],
            summary: "상인들 사이를 도는 소문을 따라가요. 도시의 입을 빌려 세계관을 듣는 자리예요.",
            notes: ["구매는 조건이 아니에요. 말을 섞는 것까지가 미션이에요."],
            before: [
                g("죽도시장이군요. 여기선 소문이 생선보다 빨리 돌아요."),
                pic("photo_jukdo_grains"),
                g("비단 이야기는 저보다 상인들이 더 잘 알아요. 오늘은 도시의 입을 빌려볼게요."),
            ],
            after: [
                g("죽도시장이군요. 해가 깜빡인 걸 여기 상인들도 봤을 거예요."),
                pic("photo_jukdo_grains"),
                g("이제 {name}님도 비단이 뭔지 알잖아요. 그걸 상인들 입으로 한 번 들어봐요."),
            ],
            mission: [
                g("상인 세 분께 이렇게 말을 걸어보세요. “영일의 비단을 찾고 있어요.”"),
                g("뭘 살 필요는 없어요. 말을 섞는 것까지가 미션이에요. 물회는 드시고 싶으면 드시고요."),
                g("간판도 봐주세요. 시장 안 간판에서 정해진 자리의 글자만 모으면 한 단어가 돼요. 그 답은 거기 선 사람만 알아요."),
            ],
            slots: [
                TraceSlot(id: "words", title: "상인의 한마디",
                          prompt: "그중 한 분께 부탁해보세요. {name}님 이름을 넣어서 한마디 해달라고요. 들은 그대로 받아 적어주세요.",
                          kind: .text(placeholder: "들은 말 그대로"),
                          reaction: "받아 적었어요. 사람이 준 문장이라 누구에게도 똑같이 나오지 않아요."),
                TraceSlot(id: "voice", title: "그 목소리",
                          prompt: "목소리까지 남기고 싶으면 몇 초 녹음해도 좋아요. 꼭 안 해도 돼요.",
                          kind: .audio(maxSeconds: 15), optional: true,
                          reaction: "목소리도 받았어요."),
            ],
            weaveHint: "이 말은 제사 날 제가 그대로 읽을게요. {name}님 이름을 부르는 목소리가 낯선 사람의 것이라는 게, 이 흔적의 힘이에요."
        ),
        Node(
            id: .spacewalk, name: "스페이스워크 (환호공원)", silkName: "강철의 비단", zone: .downtown,
            latitude: 36.0655, longitude: 129.3898, radius: 450, threadHex: "8C9AA8",
            tags: ["체력", "전망"],
            summary: "강철로 된 길을 걸어 도시 전체를 내려다봐요. 흩어진 자리들을 한눈에 보는 곳이에요.",
            notes: ["공개 자료상 717계단. 강풍·우천 시 운영이 멈출 수 있어요.", "운영이 멈췄다면 아래에서 올려다본 사진도 괜찮아요."],
            before: [
                g("스페이스워크예요. 강철로 된 길이 하늘에서 한 바퀴 돌아요."),
                pic("photo_spacewalk_dusk"),
                g("여기선 뭘 찾지 않아요. 흩어진 자리들을 위에서 내려다봐요."),
            ],
            after: [
                g("스페이스워크예요. 비단을 한 번 봤으니, 위에서 보면 도시가 다르게 보일 거예요."),
                pic("photo_spacewalk_dusk"),
                g("{name}님이 다녀온 곳들이 어디쯤인지 찾아봐요."),
            ],
            mission: [
                g("올라가면서 계단을 세어주세요. 틀려도 괜찮아요. 틀린 숫자도 {name}님 기록이에요."),
                g("정상 어느 한 자리에서만 보이는 랜드마크 세 개가 있어요. 방위만 보고 풀 수 있어요."),
            ],
            slots: [
                TraceSlot(id: "steps", title: "내가 센 계단 수",
                          prompt: "몇 계단이었어요?",
                          kind: .number(unit: "계단"),
                          reaction: "적어둘게요. 정답이랑 달라도 이게 {name}님 숫자예요."),
                TraceSlot(id: "panorama", title: "정상 파노라마",
                          prompt: "정상에서 한 바퀴 둘러본 사진을 한 장 남겨주세요. 파노라마면 더 좋아요.",
                          kind: .photo,
                          reaction: "넓네요."),
            ],
            weaveHint: "이 사진이 비단의 바탕이 될 거예요."
        ),
        Node(
            id: .yeongildae, name: "영일대 해상누각", silkName: "불빛의 비단", zone: .downtown,
            latitude: 36.0563, longitude: 129.3786, radius: 450, threadHex: "D4A64A",
            tags: ["야간 우대", "낮 대체 있음"],
            summary: "‘해를 맞이하는 대’. 여기서 제사를 올리려다 실패한 사람의 기록을 얻어요.",
            notes: ["밤에는 제철소 불빛, 낮에는 편액과 기둥 글귀로 같은 흔적을 얻어요.", "야간에는 조명이 있는 동선으로 다녀주세요."],
            before: [
                g("영일대예요. 해를 맞이하는 대(臺)라는 뜻이에요."),
                pic("photo_yeongildae_pavilion"),
                g("여기 누가 남긴 기록이 있어요. 제사를 올리려다 실패한 사람의 기록이에요."),
                voice("옛 기록", "해는 뜨지 않았다. 나는 남의 비단을 들고 갔다. 시장에서 산 것, 남에게 받은 것, 빌린 것. 해는 그것을 알아보지 못했다."),
            ],
            after: [
                g("영일대예요. 비단을 한 번 봤으니, 이 기록이 무슨 뜻인지 조금은 알 거예요."),
                pic("photo_yeongildae_pavilion"),
                voice("옛 기록", "해는 뜨지 않았다. 나는 남의 비단을 들고 갔다. 시장에서 산 것, 남에게 받은 것, 빌린 것. 해는 그것을 알아보지 못했다."),
                g("누가 썼는지는… 나중에 말할게요."),
            ],
            mission: [
                g("지금은 낮이에요. 누각 편액과 기둥 글귀를 읽어보고, 그 글이 보이게 한 장 찍어주세요."),
                g("밤에 오면 바다 건너 불빛을 찍을 수 있어요. 어느 쪽이든 흔적은 같아요."),
            ],
            nightMission: [
                pic("photo_yeongildae_night"),
                g("지금은 밤이에요. 누각에서 바다 건너 제철소 불빛이 보이는 구도로 한 장 찍어주세요."),
            ],
            slots: [
                TraceSlot(id: "light", title: "내가 찍은 불빛",
                          prompt: "흔들렸든 어둡든 괜찮아요. 찍은 그대로 주세요.",
                          kind: .photo,
                          reaction: "받았어요. 빛이 어디 있는지 보여요."),
            ],
            weaveHint: "사진 속 빛이 있는 자리를 따라 금실이 놓일 거예요. 사진이 흔들렸으면 금실도 흔들려요."
        ),
        Node(
            id: .canal, name: "포항운하 · 동빈내항", silkName: "물길의 비단", zone: .downtown,
            latitude: 36.0356, longitude: 129.3742, radius: 600, threadHex: "3FA7A0",
            tags: ["무료 경로 있음", "관찰"],
            summary: "끊겼던 물길이 다시 이어진 곳. “끊어진 것은 되돌릴 수 있다”를 담당해요.",
            notes: ["산책로만으로 흔적을 얻어요. 크루즈는 추가 보상이지 조건이 아니에요."],
            before: [
                g("포항운하예요. 한때 끊겼던 물길이 다시 이어진 곳이에요."),
                pic("photo_canal_cruise"),
                g("끊어진 건 되돌릴 수 있어요. 그걸 보여주는 자리예요."),
            ],
            after: [
                g("포항운하예요. 해가 깜빡였을 때 여기 물빛도 같이 흔들렸대요."),
                pic("photo_canal_cruise"),
                g("끊어진 건 되돌릴 수 있어요. {name}님 비단도 그렇게 이어지는 중이에요."),
            ],
            mission: [
                g("산책로를 걷다 보면 수면에 비친 글자가 있어요. 뒤집어 읽어야 보여요."),
                g("크루즈를 타면 배에서만 보이는 게 하나 더 있어요. 안 타도 흔적은 똑같이 남아요."),
            ],
            slots: [
                TraceSlot(id: "handwriting", title: "뒤집어 읽은 글자",
                          prompt: "뒤집어 읽은 글자를 손으로 써주세요. 타이핑 말고, 손가락으로요.",
                          kind: .drawing(guide: "뒤집어 읽은 글자를 손으로"),
                          reaction: "{name}님 글씨네요."),
                TraceSlot(id: "cruise", title: "배 위에서 본 것",
                          prompt: "배를 탔다면, 배에서만 보이는 걸 한 장 남겨도 좋아요.",
                          kind: .photo, optional: true,
                          reaction: "배 위에서만 보이는 쪽이네요."),
            ],
            weaveHint: "{name}님 필체가 좌우로 뒤집혀 거울 무늬로 들어갈 거예요."
        ),
        Node(
            id: .steelworks, name: "제철소 야경 (형산강 방면)", silkName: "쇳물의 비단", zone: .downtown,
            latitude: 36.0170, longitude: 129.3705, radius: 900, threadHex: "C8452F",
            tags: ["야간 우대", "낮 대체 있음"],
            summary: "신라의 제사도 불을 다루는 일이었고, 이 도시는 여전히 불을 다뤄요. ‘사람이 만든 해’.",
            notes: ["촬영 가능 지점과 제한 범위를 지켜주세요.", "낮에는 역사관·안내판으로 같은 흔적을 얻어요."],
            before: [
                g("형산강 쪽이에요. 저 불빛이 제철소예요."),
                pic("photo_steelworks_beach"),
                g("신라의 제사도 불을 다루는 일이었어요. 이 도시는 아직 불을 다뤄요. 어쩌면 저건 사람이 만든 해예요."),
            ],
            after: [
                pic("photo_steelworks_beach"),
                g("형산강 쪽이에요. 비단을 보고 나니 저 불이 해를 흉내 내는 것처럼 보이지 않아요?"),
            ],
            mission: [
                voice("기술자 노트", "온도 ____℃. 첫 쇳물 ____년. 공정 ____단계. 빈칸을 채울 사람에게."),
                g("기술자 노트에 빈칸이 있어요. 역사관이나 안내판의 숫자로 채워주세요."),
            ],
            nightMission: [
                voice("기술자 노트", "온도 ____℃. 첫 쇳물 ____년. 공정 ____단계. 빈칸을 채울 사람에게."),
                g("기술자 노트에 빈칸이 있어요. 강변 게시물의 숫자로 채워주세요. 불빛을 보면서요."),
            ],
            slots: [
                TraceSlot(id: "notebook", title: "내가 채운 노트",
                          prompt: "노트를 채워주세요. 모르는 칸은 비워도 돼요.",
                          kind: .form(fields: steelFields),
                          reaction: "{name}님 글씨로 한 페이지가 찼어요."),
            ],
            weaveHint: "이 페이지가 붉은 실이 돼요. 제사 날 불꽃의 세기는 {name}님이 적은 온도로 정해져요."
        ),

        // MARK: 남부권
        Node(
            id: .yeonohrang, name: "연오랑세오녀 테마공원", silkName: "원문의 비단", zone: .south,
            latitude: 36.0300, longitude: 129.4568, radius: 500, threadHex: "7A5BA6",
            tags: ["설화 원문", "오답 허용", "권장 첫 지점"],
            summary: "설화를 온전히 만나는 곳. 먼저 와도, 마지막에 와도 괜찮아요.",
            notes: ["일월사당도 함께 둘러보세요."],
            before: [
                g("연오랑세오녀 테마공원이에요. 모든 이야기가 시작된 곳이에요."),
                g("안내판에 설화가 있어요. 그런데 제가 가진 원문은 여섯 조각으로 흩어져 있어요."),
            ],
            after: [
                g("연오랑세오녀 테마공원이에요. 비단을 먼저 보고, 이제야 원문을 읽는 거예요."),
                g("순서가 거꾸로여도 괜찮아요. 이야기는 원래 그렇게 전해져요."),
            ],
            mission: [
                g("안내판을 읽고 여섯 조각을 순서대로 놓아주세요."),
                g("맞았는지는 말하지 않을게요. {name}님이 놓은 순서를 그대로 받아요."),
            ],
            slots: [
                TraceSlot(id: "order", title: "내가 놓은 설화 순서",
                          prompt: "조각을 놓아주세요.",
                          kind: .ordering(cards: storyCards),
                          reaction: "그대로 받았어요."),
            ],
            weaveHint: "제사 날, {name}님이 놓은 순서대로 설화를 읽을 거예요. 그게 {name}님의 신화예요."
        ),
        Node(
            id: .oeosa, name: "오어사", silkName: "되살아난 비단", zone: .south,
            latitude: 35.9500, longitude: 129.3700, radius: 600, threadHex: "6E8B4E",
            tags: ["선택", "저강도"],
            summary: "원효와 혜공이 물고기를 두고 “내 고기”라 다퉜다는 절. 소유와 되살림을 담당해요.",
            notes: ["사찰 안에서는 조용히 다녀주세요."],
            before: [
                g("오어사예요. 원효와 혜공이 되살아난 물고기를 두고 ‘내 고기’라며 다퉜대요."),
                pic("photo_oeosa"),
                g("현판을 봐주세요. 절 이름의 한자 뜻을 알면 그 다툼이 보여요."),
            ],
            after: [
                g("오어사예요. 비단도 한 번 되살아난 적이 있죠. 여기 물고기처럼요."),
                pic("photo_oeosa"),
                g("현판의 한자를 직접 봐주세요."),
            ],
            mission: [
                g("하나만 물을게요. 정답은 없어요. 뭘 골라도 길은 막히지 않아요."),
            ],
            slots: [
                TraceSlot(id: "choice", title: "내 선택",
                          prompt: "되살아난 것은 누구의 것일까요?",
                          kind: .choice(options: oeosaOptions, customPlaceholder: "직접 쓰기"),
                          reaction: "기억해둘게요."),
            ],
            weaveHint: "이 대답으로 제사의 마지막 말이 정해져요. 어느 쪽이 더 좋은 마무리인 건 없어요."
        ),
        Node(
            id: .guryongpo, name: "구룡포 근대문화역사거리", silkName: "건너간 비단", zone: .south,
            latitude: 35.9905, longitude: 129.5575, radius: 500, threadHex: "B0746A",
            tags: ["실내", "우천 대비"],
            summary: "백 년 전 바다를 건너온 사람들이 살던 거리. 떠난 사람과 남은 사람의 이야기가 반복돼요.",
            notes: ["전시 자료는 사진 촬영 규정을 확인해주세요."],
            before: [
                g("구룡포예요. 백 년 전 바다를 건너온 사람들이 살던 거리예요."),
                pic("photo_guryongpo_street"),
                g("떠난 사람과 남은 사람. 연오랑과 세오녀 이야기가 여기서 한 번 더 있었어요."),
                voice("부치지 못한 편지", "…언젠가 이 편지에 답이 오기를."),
            ],
            after: [
                g("구룡포예요. 비단을 봤다면 알 거예요. 떠난 사람은 꼭 뭔가를 두고 가요."),
                pic("photo_guryongpo_street"),
                voice("부치지 못한 편지", "…언젠가 이 편지에 답이 오기를."),
            ],
            mission: [
                g("가옥 안 전시물에서 이 편지를 받을 사람을 찾아보세요. 일본어 지명과 우리 지명이 섞여 있어요."),
                g("찾았다면, 답장을 한 줄 써주세요."),
            ],
            slots: [
                TraceSlot(id: "letter", title: "내가 쓴 답장",
                          prompt: "누구에게, 뭐라고 쓸래요?",
                          kind: .form(fields: letterFields),
                          reaction: "봉투에 넣었어요."),
            ],
            weaveHint: "이 답장은 백 년 늦게 도착할 거예요. {name}님 문장이 남의 이야기를 끝내줘요."
        ),

        // MARK: 북부권
        Node(
            id: .chilpo, name: "칠포리 암각화", silkName: "새겨진 비단", zone: .north,
            latitude: 36.1390, longitude: 129.3930, radius: 600, threadHex: "8A6D4B",
            tags: ["해독", "고난도"],
            summary: "설화보다 오래된 기록. 비단 무늬의 원형이 바위에 새겨져 있어요.",
            notes: ["바위를 만지거나 밟지 말아주세요.", "접근로 상태를 미리 확인해주세요."],
            before: [
                g("칠포리 암각화예요. 설화보다 오래된 기록이에요."),
                g("비단 무늬의 원형이 여기 새겨져 있어요."),
            ],
            after: [
                g("칠포리예요. 해가 깜빡일 때 본 무늬, 그 원형이 여기 있어요."),
            ],
            mission: [
                g("안내 지도에 없는 문양이 하나 있어요. 찾으면 손으로 따라 그려주세요."),
                g("그 문양을 별자리로 읽으면 풀려요."),
            ],
            slots: [
                TraceSlot(id: "sketch", title: "내가 그린 문양",
                          prompt: "삐뚤어도 괜찮아요. 손이 지나간 자국이 필요해요.",
                          kind: .drawing(guide: "바위에서 찾은 문양을 따라"),
                          reaction: "좋은 선이에요."),
            ],
            weaveHint: "{name}님 그림이 비단 테두리로 반복될 거예요. 삐뚤어진 선이 그대로 무늬가 돼요."
        ),
        Node(
            id: .igari, name: "이가리 닻 전망대", silkName: "떠나는 비단", zone: .north,
            latitude: 36.1946, longitude: 129.3814, radius: 400, threadHex: "4C6FA8",
            tags: ["호흡 조절", "퍼즐 없음"],
            summary: "세오녀가 건너간 쪽을 향해 서 있는 곳. 숨 쉴 구간이에요.",
            notes: ["바닷바람이 세요. 난간 밖으로 몸을 내밀지 마세요."],
            before: [
                g("이가리 닻 전망대예요. 세오녀가 건너간 쪽을 향해 서 있어요."),
                g("여기선 아무것도 풀지 않아요. 숨 좀 돌려요."),
            ],
            after: [
                g("이가리예요. 비단을 봤으니, 이제 떠나는 쪽을 볼 차례예요."),
                g("여기선 아무것도 풀지 않아요."),
            ],
            mission: [],
            slots: [
                TraceSlot(id: "sea", title: "바다를 보고 쓴 문장",
                          prompt: "바다를 보고 한 문장만 남겨주세요. 처음 쓴 문장과 짝이 될 거예요.",
                          kind: .text(placeholder: "한 문장"),
                          reaction: "…받았어요."),
            ],
            weaveHint: "해가 뜨기 직전, 가장 어두운 순간에 이 문장을 띄울게요."
        ),
        Node(
            id: .bogyeongsa, name: "내연산 보경사 · 12폭포", silkName: "씻긴 비단", zone: .north,
            latitude: 36.2533, longitude: 129.3186, radius: 1500, threadHex: "5FA3C7",
            tags: ["고체력", "선택 심화"],
            summary: "제사 전에 물을 얻는 정화의 자리. 체력 부담이 커서 심화 지점이에요.",
            notes: ["산길이 길어요. 해 지기 전에 내려오세요.", "안 와도 비단은 그대로 짜여요."],
            before: [
                g("보경사예요. 여기서부터 내연산 열두 폭포가 이어져요."),
                g("제사 전에 물을 얻는 자리예요. 길이 험하니까 무리하지 마세요."),
            ],
            after: [
                g("보경사예요. 비단을 봤으니 이제 씻어줄 물이 필요해요."),
                g("길이 험하니까 무리하지 마세요."),
            ],
            mission: [
                pic("photo_naeyeon_falls"),
                g("폭포를 세며 올라가요. 몇 번째 폭포에 단서가 있는지는 입구 안내도가 알려줘요."),
            ],
            slots: [
                TraceSlot(id: "water", title: "폭포 물소리",
                          prompt: "폭포 앞에서 물소리를 몇 초만 녹음해주세요.",
                          kind: .audio(maxSeconds: 12),
                          reaction: "시원하네요."),
            ],
            weaveHint: "제사 때 이 물소리를 깔아둘게요."
        ),

        // MARK: 고정
        Node(
            id: .homigot, name: "호미곶 · 상생의 손", silkName: "제사", zone: .finale,
            latitude: 36.0766, longitude: 129.5696, radius: 1000, threadHex: "E0583A",
            tags: ["일출 잠금", "피날레"],
            summary: "한반도에서 해를 가장 먼저 맞는 곳. 모아온 흔적으로 제사를 올려요.",
            notes: ["해 뜨기 45분 전부터 한 시간 뒤까지 열려요.", "흔적이 세 곳쯤 모이면 제사를 올릴 수 있어요.", "국립등대박물관도 근처에 있어요."],
            before: [], after: [], mission: [],
            slots: [
                TraceSlot(id: "sunrise", title: "일출 사진",
                          prompt: "이제 오른손이에요. 해가 올라오면 한 장 찍어주세요. {name}님이 여기 있었다는 유일한 증거예요.",
                          kind: .photo,
                          reaction: "…떴어요."),
            ],
            weaveHint: ""
        ),
    ]
}
