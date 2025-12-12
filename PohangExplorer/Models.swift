import Foundation
import SwiftData
import CoreLocation
import UserNotifications

// MARK: - 장소 카테고리
enum PlaceCategory: String, Codable, CaseIterable {
    case restaurant = "맛집"
    case cafe = "카페"
    case tourist = "관광지"
    case nature = "자연"
    case culture = "문화시설"
    case shopping = "쇼핑"
    case etc = "기타"
    
    var icon: String {
        switch self {
        case .restaurant: return "fork.knife"
        case .cafe: return "cup.and.saucer.fill"
        case .tourist: return "camera.fill"
        case .nature: return "leaf.fill"
        case .culture: return "building.columns.fill"
        case .shopping: return "bag.fill"
        case .etc: return "mappin"
        }
    }
    
    var color: String {
        switch self {
        case .restaurant: return "orange"
        case .cafe: return "brown"
        case .tourist: return "blue"
        case .nature: return "green"
        case .culture: return "purple"
        case .shopping: return "pink"
        case .etc: return "gray"
        }
    }
}

// MARK: - 포항 구/동 지역
@Model
final class District {
    var name: String
    var centerLatitude: Double
    var centerLongitude: Double
    var isExplored: Bool
    
    @Relationship(deleteRule: .cascade, inverse: \Place.district)
    var places: [Place]?
    
    init(name: String, centerLatitude: Double, centerLongitude: Double) {
        self.name = name
        self.centerLatitude = centerLatitude
        self.centerLongitude = centerLongitude
        self.isExplored = false
        self.places = []
    }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: centerLatitude, longitude: centerLongitude)
    }
    
    var visitedPlacesCount: Int {
        places?.filter { $0.isVisited }.count ?? 0
    }
    
    var totalPlacesCount: Int {
        places?.count ?? 0
    }
}

// MARK: - 장소
@Model
final class Place {
    var id: UUID
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var categoryRaw: String
    var memo: String
    var rating: Int
    var isVisited: Bool
    var isFavorite: Bool
    var createdAt: Date
    var photoData: Data?

    // 스탬프 투어 관련
    var hasStamp: Bool              // 스탬프 획득 여부
    var stampCollectedAt: Date?     // 스탬프 획득 시간
    var isGeofenceEnabled: Bool     // 지오펜스 활성화 여부

    var district: District?

    @Relationship(deleteRule: .cascade, inverse: \Visit.place)
    var visits: [Visit]?

    init(
        name: String,
        address: String = "",
        latitude: Double,
        longitude: Double,
        category: PlaceCategory = .etc,
        memo: String = "",
        rating: Int = 0,
        district: District? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.categoryRaw = category.rawValue
        self.memo = memo
        self.rating = rating
        self.isVisited = false
        self.isFavorite = false
        self.createdAt = Date()
        self.district = district
        self.visits = []

        // 스탬프 투어 초기값
        self.hasStamp = false
        self.stampCollectedAt = nil
        self.isGeofenceEnabled = true
    }
    
    var category: PlaceCategory {
        get { PlaceCategory(rawValue: categoryRaw) ?? .etc }
        set { categoryRaw = newValue.rawValue }
    }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var visitCount: Int {
        visits?.count ?? 0
    }
    
    var lastVisitDate: Date? {
        visits?.sorted { $0.visitedAt > $1.visitedAt }.first?.visitedAt
    }
}

// MARK: - 방문 기록
@Model
final class Visit {
    var id: UUID
    var visitedAt: Date
    var memo: String
    var photoData: Data?
    var rating: Int
    
    var place: Place?
    
    init(place: Place, memo: String = "", rating: Int = 0) {
        self.id = UUID()
        self.visitedAt = Date()
        self.memo = memo
        self.rating = rating
        self.place = place
    }
}

// MARK: - 미션 타입
// MARK: - 방탈출 테마
enum EscapeRoomTheme: String, Codable, CaseIterable {
    case detective = "추리 수사"
    case horror = "공포 호러"
    case thriller = "스릴러 추격"
    case scifi = "SF 디스토피아"
    case fantasy = "판타지 마법"
    case heist = "도둑 강도"
    case drama = "감성 스토리"
    case ancient = "역사 유적"
    case medical = "병원 미스터리"
    case comedy = "코믹 패러디"

    var icon: String {
        switch self {
        case .detective: return "magnifyingglass.circle.fill"
        case .horror: return "moon.fill"
        case .thriller: return "bolt.fill"
        case .scifi: return "sparkles"
        case .fantasy: return "wand.and.stars"
        case .heist: return "lock.fill"
        case .drama: return "heart.fill"
        case .ancient: return "building.columns.fill"
        case .medical: return "cross.case.fill"
        case .comedy: return "face.smiling.fill"
        }
    }

    var color: String {
        switch self {
        case .detective: return "blue"
        case .horror: return "black"
        case .thriller: return "red"
        case .scifi: return "purple"
        case .fantasy: return "pink"
        case .heist: return "yellow"
        case .drama: return "green"
        case .ancient: return "brown"
        case .medical: return "gray"
        case .comedy: return "orange"
        }
    }

    var description: String {
        switch self {
        case .detective: return "증거 수집 + 프로파일링"
        case .horror: return "체험형 연출 + 분위기"
        case .thriller: return "시간 압박 + 공간 이동"
        case .scifi: return "장치/기계 퍼즐"
        case .fantasy: return "마법 주문 퍼즐"
        case .heist: return "금고털이 팀 플레이"
        case .drama: return "서사 + 깊은 여운"
        case .ancient: return "유물 찾기 미션"
        case .medical: return "무서움 + 추리 조합"
        case .comedy: return "가볍고 웃긴 설정"
        }
    }
}

// MARK: - 사건 파일 (탐정 스토리)
struct CaseFile: Codable {
    let caseNumber: String      // 사건 번호
    let theme: EscapeRoomTheme  // 방탈출 테마
    let criminalName: String    // 범인 코드명
    let crimeType: String       // 범죄 유형
    let synopsis: String        // 사건 개요
    let suspectDescription: String  // 용의자 특징
    let reward: String          // 현상금/보상
}

enum MissionType: String, Codable {
    case stamp = "스탬프"
    case photo = "사진"
    case timeLimit = "시간제한"
    case message = "메시지"
    case hidden = "숨은미션"

    var icon: String {
        switch self {
        case .stamp: return "checkmark.seal.fill"
        case .photo: return "camera.fill"
        case .timeLimit: return "timer"
        case .message: return "text.bubble.fill"
        case .hidden: return "eye.slash.fill"
        }
    }

    // 탐정 테마 이름
    var detectiveName: String {
        switch self {
        case .stamp: return "현장 확인"
        case .photo: return "증거 수집"
        case .timeLimit: return "긴급 추적"
        case .message: return "목격자 증언"
        case .hidden: return "비밀 단서"
        }
    }

    var color: String {
        switch self {
        case .stamp: return "orange"
        case .photo: return "blue"
        case .timeLimit: return "red"
        case .message: return "green"
        case .hidden: return "purple"
        }
    }
}

// MARK: - 미션
struct Mission: Identifiable, Codable {
    let id = UUID()
    let type: MissionType
    let title: String
    let description: String
    let locationName: String
    let requiredProof: String  // 증거물 (사진, 메시지 등)
    let timeLimit: Int?        // 분 단위 (nil이면 제한 없음)
    let points: Int            // 완료 시 점수
}

// MARK: - 시나리오 (게임화된 추천 코스)
@Model
final class Scenario {
    var id: UUID
    var courseId: String       // TourCourse와 연결
    var name: String
    var storyDescription: String
    var isStarted: Bool
    var isCompleted: Bool
    var startedAt: Date?
    var completedAt: Date?
    var currentMissionIndex: Int
    var totalPoints: Int
    var earnedPoints: Int

    // 완료된 미션 ID 목록
    var completedMissionIds: [String]

    init(courseId: String, name: String, storyDescription: String) {
        self.id = UUID()
        self.courseId = courseId
        self.name = name
        self.storyDescription = storyDescription
        self.isStarted = false
        self.isCompleted = false
        self.currentMissionIndex = 0
        self.totalPoints = 0
        self.earnedPoints = 0
        self.completedMissionIds = []
    }

    var progress: Double {
        guard totalPoints > 0 else { return 0 }
        return Double(earnedPoints) / Double(totalPoints)
    }
}

// MARK: - 미션 완료 기록
@Model
final class MissionCompletion {
    var id: UUID
    var missionId: String
    var scenarioId: UUID
    var completedAt: Date
    var proofData: Data?       // 사진이나 메시지 데이터
    var timeTaken: Int?        // 소요 시간 (분)
    var points: Int

    init(missionId: String, scenarioId: UUID, points: Int, proofData: Data? = nil, timeTaken: Int? = nil) {
        self.id = UUID()
        self.missionId = missionId
        self.scenarioId = scenarioId
        self.completedAt = Date()
        self.proofData = proofData
        self.timeTaken = timeTaken
        self.points = points
    }
}

// MARK: - 보상/업적
@Model
final class Achievement {
    var id: UUID
    var name: String
    var descriptionText: String
    var icon: String
    var unlockedAt: Date?
    var isUnlocked: Bool

    init(name: String, descriptionText: String, icon: String) {
        self.id = UUID()
        self.name = name
        self.descriptionText = descriptionText
        self.icon = icon
        self.isUnlocked = false
    }
}

// MARK: - 추천 코스
struct TourCourse: Identifiable {
    let id: UUID  // 고정 ID 사용
    let name: String
    let description: String
    let caseFile: CaseFile      // 탐정 사건 파일
    let transportation: TransportationType
    let duration: String
    let difficulty: CourseDifficulty
    let places: [CoursePlace]
    let totalDistance: String
    let missions: [Mission]  // 추가: 코스별 미션 리스트

    enum TransportationType: String, CaseIterable {
        case train = "기차"
        case bus = "버스"
        case car = "자가용"
        case other = "기타"

        var icon: String {
            switch self {
            case .train: return "tram.fill"
            case .bus: return "bus.fill"
            case .car: return "car.fill"
            case .other: return "figure.walk"
            }
        }

        var startingPoint: String {
            switch self {
            case .train: return "포항역"
            case .bus: return "포항시외버스터미널"
            case .car: return "포항IC"
            case .other: return "기타 위치"
            }
        }
    }

    enum CourseDifficulty: String {
        case easy = "쉬움"
        case moderate = "보통"
        case hard = "어려움"

        var color: String {
            switch self {
            case .easy: return "green"
            case .moderate: return "orange"
            case .hard: return "red"
            }
        }
    }
}

struct CoursePlace {
    let name: String
    let category: String
    let latitude: Double
    let longitude: Double
    let visitDuration: String
    let description: String
    let transportInfo: String
}

// MARK: - 추천 코스 데이터
struct RecommendedCourses {
    // MARK: 기차 (포항역 출발)
    static let trainCourses: [TourCourse] = [
        TourCourse(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "도심 문화 탐방 코스",
            description: "포항역에서 도보로 즐기는 도심 문화 명소",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-001",
                theme: .detective,
                criminalName: "문화의 도둑",
                crimeType: "예술품 절도",
                synopsis: "포항 도심의 유명 갤러리에서 고가의 예술품이 사라졌다. 범인은 죽도시장에서 시작해 영일대까지 흔적을 남기고 도주했다.",
                suspectDescription: "푸른 모자를 쓰고 카메라를 든 인물. 문화시설 주변에서 목격됨.",
                reward: "700 포인트 + '문화 수호자' 칭호"
            ),
            transportation: .train,
            duration: "4-5시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항역", category: "출발", latitude: 36.0441, longitude: 129.3644, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "죽도시장", category: "맛집", latitude: 36.0325, longitude: 129.3656, visitDuration: "60분", description: "포항 대표 전통시장, 회와 물회 맛집", transportInfo: "도보 15분"),
                CoursePlace(name: "영일대해수욕장", category: "관광지", latitude: 36.0756, longitude: 129.3825, visitDuration: "90분", description: "포항 대표 해변, 영일대 전망대", transportInfo: "버스 200번 20분"),
                CoursePlace(name: "포항운하", category: "자연", latitude: 36.0611, longitude: 129.3922, visitDuration: "60분", description: "산책로와 카페거리", transportInfo: "도보 10분"),
                CoursePlace(name: "포항문화예술회관", category: "문화시설", latitude: 36.0389, longitude: 129.3617, visitDuration: "60분", description: "공연 및 전시 관람", transportInfo: "버스 105번 15분")
            ],
            totalDistance: "약 12km",
            missions: [
                Mission(type: .stamp, title: "포항역 스탬프 획득", description: "여정의 시작점인 포항역에서 스탬프를 획득하세요", locationName: "포항역", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "죽도시장 맛집 인증샷", description: "죽도시장에서 포항 대표 음식(물회 or 회)와 함께 사진을 찍어주세요", locationName: "죽도시장", requiredProof: "음식 사진", timeLimit: nil, points: 150),
                Mission(type: .timeLimit, title: "영일대 스피드 챌린지", description: "20분 안에 영일대해수욕장에 도착하세요!", locationName: "영일대해수욕장", requiredProof: "위치 인증", timeLimit: 20, points: 200),
                Mission(type: .photo, title: "영일대 스카이워크 인증", description: "영일대 스카이워크에서 바다를 배경으로 사진을 찍어주세요", locationName: "영일대해수욕장", requiredProof: "배경 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "운하 산책 후기 남기기", description: "포항운하를 산책한 후 감상평을 남겨주세요", locationName: "포항운하", requiredProof: "텍스트 메시지", timeLimit: nil, points: 100),
                Mission(type: .hidden, title: "숨은 조형물 찾기", description: "운하 카페거리에 숨어있는 특별한 조형물을 찾아보세요", locationName: "포항운하", requiredProof: "조형물 사진", timeLimit: nil, points: 250),
                Mission(type: .stamp, title: "문화예술회관 스탬프", description: "포항문화예술회관에서 최종 스탬프를 획득하세요", locationName: "포항문화예술회관", requiredProof: "위치 인증", timeLimit: nil, points: 150)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "해안 절경 드라이브 코스",
            description: "포항 동해안을 따라 펼쳐지는 절경",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-002",
                theme: .thriller,
                criminalName: "해안의 그림자",
                crimeType: "보물 밀수",
                synopsis: "호미곶에서 발견된 고대 유물이 구룡포로 밀반출되려다 실패. 범인이 해안선을 따라 증거물을 숨겨두었다.",
                suspectDescription: "검은 자켓, 쌍안경 소지. 일본인가옥거리에서 수상한 행동 목격.",
                reward: "1050 포인트 + '해안 수호자' 칭호"
            ),
            transportation: .train,
            duration: "6-7시간",
            difficulty: .moderate,
            places: [
                CoursePlace(name: "포항역", category: "출발", latitude: 36.0441, longitude: 129.3644, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "호미곶", category: "관광지", latitude: 36.0833, longitude: 129.5667, visitDuration: "120분", description: "한반도 최동단, 일출 명소", transportInfo: "버스 200번 → 환승 90분"),
                CoursePlace(name: "구룡포 근대문화역사거리", category: "문화시설", latitude: 35.9833, longitude: 129.5500, visitDuration: "90분", description: "일제시대 건축물과 역사", transportInfo: "버스 200번 30분"),
                CoursePlace(name: "과메기마을", category: "맛집", latitude: 35.9900, longitude: 129.5450, visitDuration: "60분", description: "구룡포 과메기 전문 음식점", transportInfo: "도보 5분"),
                CoursePlace(name: "장기곶", category: "자연", latitude: 35.9333, longitude: 129.4833, visitDuration: "60분", description: "해안 절벽과 등대", transportInfo: "버스 15분")
            ],
            totalDistance: "약 85km",
            missions: [
                Mission(type: .stamp, title: "포항역 출발 스탬프", description: "장거리 여정의 시작점에서 스탬프를 획득하세요", locationName: "포항역", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "상생의 손 인증샷", description: "호미곶의 상징 '상생의 손' 조형물과 함께 사진을 찍어주세요", locationName: "호미곶", requiredProof: "조형물 사진", timeLimit: nil, points: 200),
                Mission(type: .message, title: "호미곶 일출 소망 남기기", description: "한반도 최동단에서 당신의 소망을 남겨주세요", locationName: "호미곶", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .photo, title: "일본인가옥거리 건축물 찍기", description: "근대문화역사거리의 일본식 건축물을 촬영하세요", locationName: "구룡포 근대문화역사거리", requiredProof: "건축물 사진", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "과메기 맛집 스탬프", description: "구룡포 명물 과메기를 맛보고 스탬프를 획득하세요", locationName: "과메기마을", requiredProof: "위치 인증", timeLimit: nil, points: 200),
                Mission(type: .hidden, title: "장기곶 숨은 벽화 찾기", description: "등대 주변에 숨어있는 특별한 벽화를 찾아보세요", locationName: "장기곶", requiredProof: "벽화 사진", timeLimit: nil, points: 250)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "역사문화 체험 코스",
            description: "포항의 역사와 문화를 느끼는 코스",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-003",
                theme: .ancient,
                criminalName: "시간의 수집가",
                crimeType: "역사 유물 절도",
                synopsis: "오어사와 흥해읍성에서 귀중한 고문서가 도난당했다. 범인은 역사관과 미술관을 돌며 단서를 남겼다.",
                suspectDescription: "회색 트렌치코트, 골동품 수집가로 위장. 문화재 전문가로 추정.",
                reward: "900 포인트 + '역사 지킴이' 칭호"
            ),
            transportation: .train,
            duration: "5-6시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항역", category: "출발", latitude: 36.0441, longitude: 129.3644, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "포항시립미술관", category: "문화시설", latitude: 36.0389, longitude: 129.3617, visitDuration: "90분", description: "현대미술 전시 관람", transportInfo: "버스 10분"),
                CoursePlace(name: "오어사", category: "문화시설", latitude: 36.1089, longitude: 129.3511, visitDuration: "60분", description: "신라시대 고찰", transportInfo: "버스 30분"),
                CoursePlace(name: "흥해읍성", category: "문화시설", latitude: 36.1089, longitude: 129.3511, visitDuration: "60분", description: "조선시대 읍성", transportInfo: "도보 5분"),
                CoursePlace(name: "포스코역사관", category: "문화시설", latitude: 36.0178, longitude: 129.3511, visitDuration: "90분", description: "한국 철강산업의 역사", transportInfo: "버스 40분")
            ],
            totalDistance: "약 25km",
            missions: [
                Mission(type: .stamp, title: "역사여행 시작", description: "포항역에서 역사문화 탐방의 시작을 알리세요", locationName: "포항역", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "가장 인상깊은 전시작품", description: "시립미술관에서 가장 마음에 드는 작품과 함께 사진을 남기세요", locationName: "포항시립미술관", requiredProof: "작품 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "고찰에서의 명상", description: "오어사에서 느낀 평온함을 글로 표현해주세요", locationName: "오어사", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "읍성 탐방 완료", description: "흥해읍성을 돌아보고 스탬프를 획득하세요", locationName: "흥해읍성", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "철강의 역사 퀴즈", description: "포스코역사관에서 포스코 설립 연도를 찾아보세요", locationName: "포스코역사관", requiredProof: "연도 텍스트", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "역사관 전시물 인증", description: "포스코역사관의 대표 전시물을 촬영하세요", locationName: "포스코역사관", requiredProof: "전시물 사진", timeLimit: nil, points: 150)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "가족 나들이 코스",
            description: "아이들과 함께 즐기는 포항 여행",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-004",
                theme: .comedy,
                criminalName: "놀이터의 수수께끼",
                crimeType: "유아 장난감 절도",
                synopsis: "과학관과 해양공원에서 교육용 장난감들이 연이어 사라졌다. 범인은 가족 단위 관광객으로 위장했다.",
                suspectDescription: "노란 배낭, 어린이와 동행. 캠핑장 주변에서 목격.",
                reward: "850 포인트 + '가족 지킴이' 칭호"
            ),
            transportation: .train,
            duration: "5-6시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항역", category: "출발", latitude: 36.0441, longitude: 129.3644, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "포항해양과학관", category: "문화시설", latitude: 36.0756, longitude: 129.3825, visitDuration: "90분", description: "해양생물 체험관", transportInfo: "버스 20분"),
                CoursePlace(name: "영일대해수욕장", category: "자연", latitude: 36.0756, longitude: 129.3825, visitDuration: "120분", description: "물놀이와 모래놀이", transportInfo: "도보 5분"),
                CoursePlace(name: "송도해수욕장", category: "자연", latitude: 36.0133, longitude: 129.3656, visitDuration: "90분", description: "가족 해수욕장", transportInfo: "버스 25분"),
                CoursePlace(name: "환호공원", category: "자연", latitude: 36.0633, longitude: 129.3789, visitDuration: "60분", description: "산책과 놀이터", transportInfo: "버스 15분")
            ],
            totalDistance: "약 18km",
            missions: [
                Mission(type: .stamp, title: "가족여행 출발!", description: "온 가족이 함께 포항역에서 여행을 시작하세요", locationName: "포항역", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "해양생물과 함께", description: "해양과학관에서 가장 좋아하는 해양생물과 사진을 찍어주세요", locationName: "포항해양과학관", requiredProof: "생물 사진", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "모래성 건축가", description: "영일대 해변에서 가족이 함께 만든 모래성을 촬영하세요", locationName: "영일대해수욕장", requiredProof: "모래성 사진", timeLimit: nil, points: 200),
                Mission(type: .stamp, title: "영일대 스탬프", description: "영일대해수욕장에서 스탬프를 획득하세요", locationName: "영일대해수욕장", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .message, title: "가족 여행 소감", description: "아이들과 함께한 여행의 소감을 남겨주세요", locationName: "송도해수욕장", requiredProof: "텍스트 메시지", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "환호공원 놀이터", description: "환호공원에서 아이들이 노는 모습을 사진으로 남기세요", locationName: "환호공원", requiredProof: "가족 사진", timeLimit: nil, points: 150)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            name: "청하 자연 힐링 코스",
            description: "북부 해안의 자연을 만끽하는 코스",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-005",
                theme: .horror,
                criminalName: "숲속의 유령",
                crimeType: "야생화 밀렵",
                synopsis: "보경사 계곡과 칠포해수욕장에서 희귀 야생화가 불법 채취되었다. 범인은 자연보호구역에 침입했다.",
                suspectDescription: "등산복 차림, 큰 배낭 소지. 새벽 시간대 활동.",
                reward: "800 포인트 + '자연 수호자' 칭호"
            ),
            transportation: .train,
            duration: "6-7시간",
            difficulty: .moderate,
            places: [
                CoursePlace(name: "포항역", category: "출발", latitude: 36.0441, longitude: 129.3644, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "청하골", category: "자연", latitude: 36.1667, longitude: 129.3333, visitDuration: "120분", description: "계곡 트레킹", transportInfo: "버스 50분"),
                CoursePlace(name: "칠포해수욕장", category: "자연", latitude: 36.1800, longitude: 129.4100, visitDuration: "90분", description: "한적한 해변", transportInfo: "버스 20분"),
                CoursePlace(name: "월포해수욕장", category: "자연", latitude: 36.1650, longitude: 129.4200, visitDuration: "90분", description: "일출 명소", transportInfo: "버스 10분"),
                CoursePlace(name: "청하한우마을", category: "맛집", latitude: 36.1667, longitude: 129.3333, visitDuration: "60분", description: "청하 한우 맛집", transportInfo: "버스 30분")
            ],
            totalDistance: "약 45km",
            missions: [
                Mission(type: .stamp, title: "힐링 여행 시작", description: "포항역에서 자연 힐링 여행을 시작하세요", locationName: "포항역", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "계곡의 청정함", description: "청하골 계곡의 맑은 물을 촬영하세요", locationName: "청하골", requiredProof: "계곡 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "자연에서의 명상", description: "청하골 계곡에서 느낀 평화로움을 글로 남겨주세요", locationName: "청하골", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "칠포 해변 스탬프", description: "한적한 칠포해수욕장에서 스탬프를 획득하세요", locationName: "칠포해수욕장", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "월포 일출 명당 찾기", description: "월포해수욕장에서 최고의 일출 포인트를 찾아보세요", locationName: "월포해수욕장", requiredProof: "일출 포인트 사진", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "청하한우 인증", description: "청하 명품 한우 요리와 함께 사진을 찍어주세요", locationName: "청하한우마을", requiredProof: "음식 사진", timeLimit: nil, points: 200)
            ]
        )
    ]

    // MARK: 버스 (시외버스터미널 출발)
    static let busCourses: [TourCourse] = [
        TourCourse(
            id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
            name: "남부권 관광 코스",
            description: "포항 남부 주요 관광지 투어",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-006",
                theme: .fantasy,
                criminalName: "남쪽의 전설",
                crimeType: "관광지 기물 파손",
                synopsis: "연오랑세오녀테마공원과 월포해수욕장에서 조형물이 훼손되었다. 범인은 남부권을 따라 이동 중.",
                suspectDescription: "붉은 선글라스, 흑백 줄무늬 옷. 버스 이용자로 추정.",
                reward: "950 포인트 + '남부 파수꾼' 칭호"
            ),
            transportation: .bus,
            duration: "6-7시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항시외버스터미널", category: "출발", latitude: 36.0190, longitude: 129.3435, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "송도해수욕장", category: "자연", latitude: 36.0133, longitude: 129.3656, visitDuration: "90분", description: "도심 속 해수욕장", transportInfo: "버스 200번 15분"),
                CoursePlace(name: "포스텍", category: "문화시설", latitude: 36.0178, longitude: 129.3511, visitDuration: "60분", description: "캠퍼스 투어", transportInfo: "버스 105번 20분"),
                CoursePlace(name: "형산강둘레길", category: "자연", latitude: 36.0089, longitude: 129.3589, visitDuration: "120분", description: "강변 산책로", transportInfo: "도보 10분"),
                CoursePlace(name: "포항제철소 전망대", category: "관광지", latitude: 36.0200, longitude: 129.3800, visitDuration: "60분", description: "제철소 야경", transportInfo: "버스 30분")
            ],
            totalDistance: "약 20km",
            missions: [
                Mission(type: .stamp, title: "버스터미널 출발", description: "포항시외버스터미널에서 여정을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "송도 해변 인증", description: "송도해수욕장의 파도와 함께 사진을 찍어주세요", locationName: "송도해수욕장", requiredProof: "해변 사진", timeLimit: nil, points: 150),
                Mission(type: .timeLimit, title: "포스텍 스피드 투어", description: "30분 안에 포스텍에 도착하세요", locationName: "포스텍", requiredProof: "위치 인증", timeLimit: 30, points: 200),
                Mission(type: .stamp, title: "명문대 스탬프", description: "포스텍 캠퍼스에서 스탬프를 획득하세요", locationName: "포스텍", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .message, title: "강변 산책 후기", description: "형산강둘레길을 걸으며 느낀 감상을 남겨주세요", locationName: "형산강둘레길", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "야경 명소 발견", description: "제철소 전망대에서 가장 아름다운 야경 포인트를 찾아보세요", locationName: "포항제철소 전망대", requiredProof: "야경 사진", timeLimit: nil, points: 250)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "55555555-5555-5555-5555-555555555555")!,
            name: "동해안 일주 코스",
            description: "포항 동해안 주요 명소 완전정복",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-007",
                theme: .thriller,
                criminalName: "파도의 사냥꾼",
                crimeType: "어업 장비 절도",
                synopsis: "해안가를 따라 고가의 어업 장비가 연쇄 도난당했다. 범인은 해변을 순회하며 범행을 저질렀다.",
                suspectDescription: "방수 점퍼, 어부로 위장. 포항등대 근처 잦은 출몰.",
                reward: "1100 포인트 + '해안 경비대' 칭호"
            ),
            transportation: .bus,
            duration: "7-8시간",
            difficulty: .hard,
            places: [
                CoursePlace(name: "포항시외버스터미널", category: "출발", latitude: 36.0190, longitude: 129.3435, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "호미곶", category: "관광지", latitude: 36.0833, longitude: 129.5667, visitDuration: "120분", description: "한반도 최동단", transportInfo: "버스 200번 90분"),
                CoursePlace(name: "구룡포항", category: "관광지", latitude: 35.9833, longitude: 129.5500, visitDuration: "90분", description: "어항 구경", transportInfo: "버스 200번 40분"),
                CoursePlace(name: "장기곶", category: "자연", latitude: 35.9333, longitude: 129.4833, visitDuration: "60분", description: "해안 절벽", transportInfo: "버스 20분"),
                CoursePlace(name: "영일대해수욕장", category: "자연", latitude: 36.0756, longitude: 129.3825, visitDuration: "90분", description: "해변 산책", transportInfo: "버스 200번 60분")
            ],
            totalDistance: "약 95km",
            missions: [
                Mission(type: .stamp, title: "동해안 일주 출발", description: "포항시외버스터미널에서 긴 여정을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .timeLimit, title: "호미곶 극한 챌린지", description: "90분 안에 호미곶에 도착하세요!", locationName: "호미곶", requiredProof: "위치 인증", timeLimit: 90, points: 300),
                Mission(type: .photo, title: "상생의 손 일출", description: "호미곶 상생의 손 조형물과 바다를 배경으로 사진을 찍어주세요", locationName: "호미곶", requiredProof: "조형물 사진", timeLimit: nil, points: 200),
                Mission(type: .stamp, title: "구룡포항 스탬프", description: "구룡포항에서 스탬프를 획득하세요", locationName: "구룡포항", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .message, title: "어항의 삶", description: "구룡포항에서 본 어부들의 삶에 대한 소감을 남겨주세요", locationName: "구룡포항", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "장기곶 숨은 등대", description: "장기곶에서 가장 오래된 등대를 찾아보세요", locationName: "장기곶", requiredProof: "등대 사진", timeLimit: nil, points: 250),
                Mission(type: .photo, title: "영일대 피날레", description: "영일대해수욕장에서 여정의 마지막을 기념하는 사진을 남기세요", locationName: "영일대해수욕장", requiredProof: "기념 사진", timeLimit: nil, points: 200)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
            name: "시내 맛집 투어 코스",
            description: "포항 대표 맛집 순례",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-008",
                theme: .detective,
                criminalName: "미식의 유령",
                crimeType: "레시피 절도",
                synopsis: "포항 유명 맛집들의 비밀 레시피가 도난당했다. 범인은 음식 평론가로 위장해 접근했다.",
                suspectDescription: "흰색 셰프복, 노트북 소지. 맛집 주방 근처 배회.",
                reward: "900 포인트 + '미식 수호자' 칭호"
            ),
            transportation: .bus,
            duration: "4-5시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항시외버스터미널", category: "출발", latitude: 36.0190, longitude: 129.3435, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "죽도시장", category: "맛집", latitude: 36.0325, longitude: 129.3656, visitDuration: "90분", description: "물회, 회 맛집", transportInfo: "버스 105번 20분"),
                CoursePlace(name: "구룡포 과메기거리", category: "맛집", latitude: 35.9833, longitude: 129.5500, visitDuration: "90분", description: "과메기 전문점", transportInfo: "버스 200번 75분"),
                CoursePlace(name: "양포항", category: "맛집", latitude: 35.9500, longitude: 129.5200, visitDuration: "60분", description: "대게 맛집", transportInfo: "버스 15분"),
                CoursePlace(name: "연일읍 순대골목", category: "맛집", latitude: 35.9833, longitude: 129.3500, visitDuration: "60분", description: "포항 순대 맛집", transportInfo: "버스 200번 50분")
            ],
            totalDistance: "약 75km",
            missions: [
                Mission(type: .stamp, title: "맛집 투어 시작", description: "포항시외버스터미널에서 미식 여행을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "죽도시장 물회 인증", description: "죽도시장의 신선한 물회와 함께 사진을 찍어주세요", locationName: "죽도시장", requiredProof: "음식 사진", timeLimit: nil, points: 200),
                Mission(type: .message, title: "물회 맛 평가", description: "죽도시장 물회를 먹고 맛에 대한 평가를 남겨주세요", locationName: "죽도시장", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "과메기 명인 스탬프", description: "구룡포 과메기거리에서 스탬프를 획득하세요", locationName: "구룡포 과메기거리", requiredProof: "위치 인증", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "대게 인증샷", description: "양포항에서 싱싱한 대게와 함께 사진을 남기세요", locationName: "양포항", requiredProof: "음식 사진", timeLimit: nil, points: 200),
                Mission(type: .hidden, title: "순대 맛집의 비밀", description: "연일읍 순대골목에서 가장 오래된 맛집을 찾아보세요", locationName: "연일읍 순대골목", requiredProof: "가게 사진", timeLimit: nil, points: 200)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
            name: "근교 자연 탐방 코스",
            description: "포항 근교 자연 명소",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-009",
                theme: .horror,
                criminalName: "계곡의 밀렵꾼",
                crimeType: "생태계 교란",
                synopsis: "내연산과 운제산에서 멸종위기 동식물이 불법 포획되었다. 범인은 등산객으로 위장했다.",
                suspectDescription: "밀리터리 가방, 전문 장비 소지. 깊은 계곡 접근.",
                reward: "1000 포인트 + '생태 지킴이' 칭호"
            ),
            transportation: .bus,
            duration: "5-6시간",
            difficulty: .moderate,
            places: [
                CoursePlace(name: "포항시외버스터미널", category: "출발", latitude: 36.0190, longitude: 129.3435, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "내연산", category: "자연", latitude: 36.1500, longitude: 129.2000, visitDuration: "180분", description: "12폭포 트레킹", transportInfo: "버스 200번 60분"),
                CoursePlace(name: "보경사", category: "문화시설", latitude: 36.1450, longitude: 129.2050, visitDuration: "60분", description: "천년 고찰", transportInfo: "도보 15분"),
                CoursePlace(name: "칠포해수욕장", category: "자연", latitude: 36.1800, longitude: 129.4100, visitDuration: "90분", description: "조용한 해변", transportInfo: "버스 60분")
            ],
            totalDistance: "약 70km",
            missions: [
                Mission(type: .stamp, title: "자연 탐방 출발", description: "포항시외버스터미널에서 자연 탐방을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "12폭포 중 가장 아름다운 폭포", description: "내연산 12폭포 중 가장 인상깊은 폭포를 촬영하세요", locationName: "내연산", requiredProof: "폭포 사진", timeLimit: nil, points: 200),
                Mission(type: .timeLimit, title: "산악 트레킹 챌린지", description: "3시간 안에 내연산 트레킹을 완료하세요", locationName: "내연산", requiredProof: "완료 인증", timeLimit: 180, points: 300),
                Mission(type: .message, title: "고찰에서의 깨달음", description: "보경사에서 느낀 평화와 깨달음을 글로 남겨주세요", locationName: "보경사", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "보경사 스탬프", description: "천년 고찰 보경사에서 스탬프를 획득하세요", locationName: "보경사", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "칠포 숨은 명당", description: "칠포해수욕장에서 현지인만 아는 조용한 포인트를 찾아보세요", locationName: "칠포해수욕장", requiredProof: "숨은 장소 사진", timeLimit: nil, points: 250)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "88888888-8888-8888-8888-888888888888")!,
            name: "문화예술 체험 코스",
            description: "포항의 문화와 예술을 체험",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-010",
                theme: .heist,
                criminalName: "예술의 도둑",
                crimeType: "예술품 위조",
                synopsis: "포항 갤러리에서 유명 작품의 위작이 발견되었다. 범인은 예술가로 위장해 작품을 바꿔치기했다.",
                suspectDescription: "베레모, 화구 가방 소지. 미술관 단골 방문객.",
                reward: "1050 포인트 + '예술 감정사' 칭호"
            ),
            transportation: .bus,
            duration: "4-5시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항시외버스터미널", category: "출발", latitude: 36.0190, longitude: 129.3435, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "포항시립미술관", category: "문화시설", latitude: 36.0389, longitude: 129.3617, visitDuration: "90분", description: "미술 전시", transportInfo: "버스 105번 15분"),
                CoursePlace(name: "스페이스워크", category: "문화시설", latitude: 36.0756, longitude: 129.3825, visitDuration: "60분", description: "복합문화공간", transportInfo: "버스 200번 25분"),
                CoursePlace(name: "포항문화예술회관", category: "문화시설", latitude: 36.0389, longitude: 129.3617, visitDuration: "90분", description: "공연 관람", transportInfo: "버스 200번 20분"),
                CoursePlace(name: "구시가지 골목투어", category: "관광지", latitude: 36.0325, longitude: 129.3656, visitDuration: "60분", description: "근대 건축물 탐방", transportInfo: "도보 10분")
            ],
            totalDistance: "약 15km",
            missions: [
                Mission(type: .stamp, title: "문화예술 여행 시작", description: "포항시외버스터미널에서 문화예술 탐방을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "예술작품 인증", description: "시립미술관에서 가장 감동적인 작품을 촬영하세요", locationName: "포항시립미술관", requiredProof: "작품 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "예술에 대한 소감", description: "시립미술관 전시를 보고 느낀 점을 글로 남겨주세요", locationName: "포항시립미술관", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "스페이스워크 스탬프", description: "복합문화공간 스페이스워크에서 스탬프를 획득하세요", locationName: "스페이스워크", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "공연장 숨은 역사", description: "포항문화예술회관의 건립 연도를 찾아보세요", locationName: "포항문화예술회관", requiredProof: "연도 텍스트", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "근대 건축물 발견", description: "구시가지에서 가장 오래된 건축물을 찾아 촬영하세요", locationName: "구시가지 골목투어", requiredProof: "건축물 사진", timeLimit: nil, points: 200)
            ]
        )
    ]

    // MARK: 자가용 (포항IC 출발)
    static let carCourses: [TourCourse] = [
        TourCourse(
            id: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
            name: "포항 완전정복 코스",
            description: "하루에 포항 주요 명소 완전정복",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-011",
                theme: .heist,
                criminalName: "도시의 마스터",
                crimeType: "연쇄 강도",
                synopsis: "포항 전역에서 발생한 연쇄 강도 사건. 범인은 주요 관광지를 순회하며 범행을 저질렀다.",
                suspectDescription: "검은 세단 운전, 선글라스 착용. 빠른 이동 능력.",
                reward: "1200 포인트 + '도시 수호자' 칭호"
            ),
            transportation: .car,
            duration: "8-9시간",
            difficulty: .hard,
            places: [
                CoursePlace(name: "포항IC", category: "출발", latitude: 36.0500, longitude: 129.3000, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "보경사", category: "문화시설", latitude: 36.1450, longitude: 129.2050, visitDuration: "90분", description: "천년 고찰", transportInfo: "차량 30분"),
                CoursePlace(name: "호미곶", category: "관광지", latitude: 36.0833, longitude: 129.5667, visitDuration: "120분", description: "상생의 손", transportInfo: "차량 60분"),
                CoursePlace(name: "구룡포 근대문화역사거리", category: "문화시설", latitude: 35.9833, longitude: 129.5500, visitDuration: "90분", description: "일본인가옥거리", transportInfo: "차량 20분"),
                CoursePlace(name: "영일대해수욕장", category: "자연", latitude: 36.0756, longitude: 129.3825, visitDuration: "90분", description: "해변 산책", transportInfo: "차량 35분"),
                CoursePlace(name: "죽도시장", category: "맛집", latitude: 36.0325, longitude: 129.3656, visitDuration: "60분", description: "저녁 식사", transportInfo: "차량 15분")
            ],
            totalDistance: "약 120km",
            missions: [
                Mission(type: .stamp, title: "완전정복 도전 시작", description: "포항IC에서 하루 완전정복 챌린지를 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .message, title: "고찰의 평화", description: "보경사에서 느낀 고요함을 글로 표현해주세요", locationName: "보경사", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .timeLimit, title: "호미곶 드라이브 챌린지", description: "60분 안에 호미곶에 도착하세요!", locationName: "호미곶", requiredProof: "위치 인증", timeLimit: 60, points: 300),
                Mission(type: .photo, title: "상생의 손 인증", description: "호미곶의 상징 상생의 손과 함께 사진을 남기세요", locationName: "호미곶", requiredProof: "조형물 사진", timeLimit: nil, points: 200),
                Mission(type: .stamp, title: "역사거리 스탬프", description: "구룡포 근대문화역사거리에서 스탬프를 획득하세요", locationName: "구룡포 근대문화역사거리", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "일본인가옥의 비밀", description: "일본인가옥거리에서 가장 오래된 가옥을 찾아보세요", locationName: "구룡포 근대문화역사거리", requiredProof: "가옥 사진", timeLimit: nil, points: 250),
                Mission(type: .photo, title: "영일대 일몰", description: "영일대해수욕장에서 아름다운 일몰 사진을 찍어주세요", locationName: "영일대해수욕장", requiredProof: "일몰 사진", timeLimit: nil, points: 200),
                Mission(type: .stamp, title: "죽도시장 피날레", description: "죽도시장에서 하루 여정의 마지막 스탬프를 획득하세요", locationName: "죽도시장", requiredProof: "위치 인증", timeLimit: nil, points: 200)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
            name: "내륙 산사 순례 코스",
            description: "포항 내륙의 고찰과 계곡",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-012",
                theme: .drama,
                criminalName: "산속의 승려",
                crimeType: "불교 문화재 절도",
                synopsis: "오어사와 보경사에서 고려시대 불상이 도난당했다. 범인은 순례자로 위장해 접근했다.",
                suspectDescription: "갈색 승복, 염주 소지. 깊은 산속 이동 흔적.",
                reward: "1100 포인트 + '문화재 지킴이' 칭호"
            ),
            transportation: .car,
            duration: "6-7시간",
            difficulty: .moderate,
            places: [
                CoursePlace(name: "포항IC", category: "출발", latitude: 36.0500, longitude: 129.3000, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "오어사", category: "문화시설", latitude: 36.1089, longitude: 129.3511, visitDuration: "90분", description: "신라 고찰", transportInfo: "차량 20분"),
                CoursePlace(name: "운제산 치유의 숲", category: "자연", latitude: 36.0833, longitude: 129.2500, visitDuration: "120분", description: "산림욕", transportInfo: "차량 25분"),
                CoursePlace(name: "내연산 12폭포", category: "자연", latitude: 36.1500, longitude: 129.2000, visitDuration: "180분", description: "계곡 트레킹", transportInfo: "차량 30분"),
                CoursePlace(name: "보경사", category: "문화시설", latitude: 36.1450, longitude: 129.2050, visitDuration: "60분", description: "사찰 참배", transportInfo: "도보 10분")
            ],
            totalDistance: "약 65km",
            missions: [
                Mission(type: .stamp, title: "산사순례 출발", description: "포항IC에서 산사순례 여정을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "오어사 고찰 인증", description: "신라시대 고찰 오어사의 전각을 촬영하세요", locationName: "오어사", requiredProof: "사찰 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "치유의 숲 명상", description: "운제산 치유의 숲에서 느낀 힐링의 경험을 글로 남겨주세요", locationName: "운제산 치유의 숲", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "치유의 숲 스탬프", description: "운제산 치유의 숲에서 스탬프를 획득하세요", locationName: "운제산 치유의 숲", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .photo, title: "12폭포 컬렉션", description: "내연산 12폭포 중 3개 이상의 폭포를 촬영하세요", locationName: "내연산 12폭포", requiredProof: "폭포 사진들", timeLimit: nil, points: 250),
                Mission(type: .hidden, title: "보경사 숨은 보물", description: "보경사에서 천년 역사의 유물을 찾아보세요", locationName: "보경사", requiredProof: "유물 사진", timeLimit: nil, points: 250),
                Mission(type: .stamp, title: "보경사 최종 스탬프", description: "천년 고찰 보경사에서 순례의 마지막 스탬프를 획득하세요", locationName: "보경사", requiredProof: "위치 인증", timeLimit: nil, points: 200)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
            name: "해안도로 드라이브 코스",
            description: "동해안을 따라 달리는 최고의 드라이브",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-013",
                theme: .scifi,
                criminalName: "질주하는 유령",
                crimeType: "불법 레이싱",
                synopsis: "해안도로에서 심야 불법 레이싱이 적발되었다. 범인은 고급 스포츠카로 도주 중이다.",
                suspectDescription: "빨간 스포츠카, 헬멧 착용. 해안도로 상습 출몰.",
                reward: "1300 포인트 + '도로 감시자' 칭호"
            ),
            transportation: .car,
            duration: "7-8시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항IC", category: "출발", latitude: 36.0500, longitude: 129.3000, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "월포해수욕장", category: "자연", latitude: 36.1650, longitude: 129.4200, visitDuration: "90분", description: "일출 명소", transportInfo: "차량 35분"),
                CoursePlace(name: "호미곶", category: "관광지", latitude: 36.0833, longitude: 129.5667, visitDuration: "120분", description: "한반도 최동단", transportInfo: "차량 25분"),
                CoursePlace(name: "구룡포항", category: "관광지", latitude: 35.9833, longitude: 129.5500, visitDuration: "90분", description: "과메기 체험", transportInfo: "차량 20분"),
                CoursePlace(name: "장기곶", category: "자연", latitude: 35.9333, longitude: 129.4833, visitDuration: "60분", description: "등대와 절벽", transportInfo: "차량 15분"),
                CoursePlace(name: "영일대해수욕장", category: "자연", latitude: 36.0756, longitude: 129.3825, visitDuration: "90분", description: "야경 감상", transportInfo: "차량 40분")
            ],
            totalDistance: "약 110km",
            missions: [
                Mission(type: .stamp, title: "해안 드라이브 시작", description: "포항IC에서 동해안 드라이브를 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "월포 일출 명소", description: "월포해수욕장의 아름다운 해안선을 촬영하세요", locationName: "월포해수욕장", requiredProof: "해안 사진", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "호미곶 스탬프", description: "한반도 최동단 호미곶에서 스탬프를 획득하세요", locationName: "호미곶", requiredProof: "위치 인증", timeLimit: nil, points: 200),
                Mission(type: .message, title: "최동단에서의 소감", description: "한반도 최동단에 서서 느낀 감정을 글로 남겨주세요", locationName: "호미곶", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .photo, title: "구룡포 어항 풍경", description: "구룡포항의 생동감 넘치는 어항 모습을 담아주세요", locationName: "구룡포항", requiredProof: "어항 사진", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "장기곶 등대 역사", description: "장기곶 등대의 역사를 찾아보세요", locationName: "장기곶", requiredProof: "등대 정보 텍스트", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "영일대 야경 인증", description: "영일대해수욕장의 환상적인 야경을 촬영하세요", locationName: "영일대해수욕장", requiredProof: "야경 사진", timeLimit: nil, points: 250)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "cccccccc-cccc-cccc-cccc-cccccccccccc")!,
            name: "포항 힐링 온천 코스",
            description: "자연과 온천을 즐기는 휴양 코스",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-014",
                theme: .medical,
                criminalName: "온천의 사기꾼",
                crimeType: "리조트 사기",
                synopsis: "온천 리조트에서 고객 정보와 귀중품이 도난당했다. 범인은 직원으로 위장해 침입했다.",
                suspectDescription: "흰색 가운, 마사지사로 위장. 온천 시설 잘 알고 있음.",
                reward: "1000 포인트 + '온천 지킴이' 칭호"
            ),
            transportation: .car,
            duration: "6-7시간",
            difficulty: .easy,
            places: [
                CoursePlace(name: "포항IC", category: "출발", latitude: 36.0500, longitude: 129.3000, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "북부해수욕장", category: "자연", latitude: 36.1200, longitude: 129.3900, visitDuration: "90분", description: "한적한 해변", transportInfo: "차량 25분"),
                CoursePlace(name: "청하온천", category: "관광지", latitude: 36.1667, longitude: 129.3333, visitDuration: "180분", description: "온천욕", transportInfo: "차량 20분"),
                CoursePlace(name: "청하골", category: "자연", latitude: 36.1667, longitude: 129.3333, visitDuration: "120분", description: "계곡 산책", transportInfo: "도보 5분"),
                CoursePlace(name: "청하한우마을", category: "맛집", latitude: 36.1667, longitude: 129.3333, visitDuration: "60분", description: "한우 맛집", transportInfo: "차량 5분")
            ],
            totalDistance: "약 55km",
            missions: [
                Mission(type: .stamp, title: "힐링 여행 출발", description: "포항IC에서 온천 힐링 여행을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "북부 해변의 고요함", description: "한적한 북부해수욕장의 평화로운 풍경을 담아주세요", locationName: "북부해수욕장", requiredProof: "해변 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "온천욕 후기", description: "청하온천에서의 힐링 경험을 글로 남겨주세요", locationName: "청하온천", requiredProof: "텍스트 메시지", timeLimit: nil, points: 200),
                Mission(type: .stamp, title: "청하온천 스탬프", description: "청하온천에서 스탬프를 획득하세요", locationName: "청하온천", requiredProof: "위치 인증", timeLimit: nil, points: 150),
                Mission(type: .photo, title: "계곡의 청정함", description: "청하골 계곡의 맑은 자연을 사진으로 남기세요", locationName: "청하골", requiredProof: "계곡 사진", timeLimit: nil, points: 150),
                Mission(type: .hidden, title: "한우마을 명인 찾기", description: "청하한우마을에서 한우 명인을 찾아보세요", locationName: "청하한우마을", requiredProof: "명인 인증", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "청하한우 미식", description: "청하 명품 한우 요리를 촬영하세요", locationName: "청하한우마을", requiredProof: "음식 사진", timeLimit: nil, points: 200)
            ]
        ),

        TourCourse(
            id: UUID(uuidString: "dddddddd-dddd-dddd-dddd-dddddddddddd")!,
            name: "남부권 섬마을 코스",
            description: "포항 남부 어촌과 섬 체험",
            caseFile: CaseFile(
                caseNumber: "CASE-2025-015",
                theme: .heist,
                criminalName: "섬의 밀수꾼",
                crimeType: "밀수 및 밀매",
                synopsis: "남부 어촌에서 수산물 밀수 조직이 적발되었다. 범인은 어선을 이용해 물품을 운반했다.",
                suspectDescription: "파란 어부복, 무전기 소지. 새벽 시간 선박 이용.",
                reward: "1150 포인트 + '바다 경찰' 칭호"
            ),
            transportation: .car,
            duration: "6-7시간",
            difficulty: .moderate,
            places: [
                CoursePlace(name: "포항IC", category: "출발", latitude: 36.0500, longitude: 129.3000, visitDuration: "0분", description: "여정의 시작", transportInfo: ""),
                CoursePlace(name: "구룡포항", category: "관광지", latitude: 35.9833, longitude: 129.5500, visitDuration: "120분", description: "어항 구경, 해산물", transportInfo: "차량 50분"),
                CoursePlace(name: "양포항", category: "맛집", latitude: 35.9500, longitude: 129.5200, visitDuration: "90분", description: "대게 맛집", transportInfo: "차량 15분"),
                CoursePlace(name: "장기읍성", category: "문화시설", latitude: 35.9333, longitude: 129.4833, visitDuration: "60분", description: "조선시대 읍성", transportInfo: "차량 10분"),
                CoursePlace(name: "장기곶 등대", category: "자연", latitude: 35.9333, longitude: 129.4833, visitDuration: "60분", description: "등대와 일몰", transportInfo: "도보 5분"),
                CoursePlace(name: "연일읍", category: "맛집", latitude: 35.9833, longitude: 129.3500, visitDuration: "60분", description: "저녁 식사", transportInfo: "차량 30분")
            ],
            totalDistance: "약 85km",
            missions: [
                Mission(type: .stamp, title: "어촌 체험 시작", description: "포항IC에서 남부권 어촌 체험을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", timeLimit: nil, points: 100),
                Mission(type: .photo, title: "구룡포항 어선 인증", description: "구룡포항의 색색깔 어선들을 촬영하세요", locationName: "구룡포항", requiredProof: "어선 사진", timeLimit: nil, points: 150),
                Mission(type: .message, title: "어촌의 삶", description: "구룡포항에서 느낀 어촌 사람들의 삶에 대해 글을 남겨주세요", locationName: "구룡포항", requiredProof: "텍스트 메시지", timeLimit: nil, points: 150),
                Mission(type: .stamp, title: "양포항 대게 스탬프", description: "대게 명소 양포항에서 스탬프를 획득하세요", locationName: "양포항", requiredProof: "위치 인증", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "대게 미식 인증", description: "양포항의 싱싱한 대게 요리를 촬영하세요", locationName: "양포항", requiredProof: "음식 사진", timeLimit: nil, points: 200),
                Mission(type: .hidden, title: "장기읍성 역사 퀴즈", description: "장기읍성의 건립 시기를 찾아보세요", locationName: "장기읍성", requiredProof: "역사 정보 텍스트", timeLimit: nil, points: 200),
                Mission(type: .photo, title: "장기곶 일몰 인증", description: "장기곶 등대에서 환상적인 일몰을 촬영하세요", locationName: "장기곶 등대", requiredProof: "일몰 사진", timeLimit: nil, points: 250)
            ]
        )
    ]
}

// MARK: - 포항 랜드마크 스탬프 장소
struct PohangLandmarks {
    static let landmarks: [(name: String, address: String, lat: Double, lng: Double, category: PlaceCategory)] = [
        // 관광 명소
        ("호미곶 상생의 손", "경북 포항시 남구 호미곶면 대보리 331", 36.0833, 129.5667, .tourist),
        ("영일대해수욕장", "경북 포항시 북구 두호동 685", 36.0756, 129.3825, .nature),
        ("포항운하", "경북 포항시 북구 두호동", 36.0611, 129.3922, .nature),
        ("구룡포 근대문화역사거리", "경북 포항시 남구 구룡포읍 구룡포리", 35.9833, 129.5500, .culture),
        ("포항스틸아트페스티벌 조형물", "경북 포항시 북구 두호동", 36.0650, 129.3850, .tourist),
        ("장기곶등대", "경북 포항시 남구 장기면 모포리", 35.9333, 129.4833, .tourist),
        ("월포해수욕장", "경북 포항시 북구 청하면 월포리", 36.1650, 129.4200, .nature),
        ("칠포해수욕장", "경북 포항시 북구 청하면 칠포리", 36.1800, 129.4100, .nature),

        // 문화시설
        ("포항시립미술관", "경북 포항시 북구 두호동 685", 36.0389, 129.3617, .culture),
        ("포항문화예술회관", "경북 포항시 북구 우현동 570", 36.0389, 129.3617, .culture),
        ("포스코역사관", "경북 포항시 남구 동해면 호동리 1", 36.0178, 129.3511, .culture),
        ("스페이스워크", "경북 포항시 북구 해안로 150", 36.0756, 129.3825, .culture),
        ("포항해양과학관", "경북 포항시 북구 두호동 685", 36.0756, 129.3825, .culture),

        // 자연/공원
        ("환호공원", "경북 포항시 북구 환호동", 36.0633, 129.3789, .nature),
        ("죽도시장", "경북 포항시 북구 죽도동 470-2", 36.0325, 129.3656, .shopping),
        ("송도해수욕장", "경북 포항시 남구 송도동", 36.0133, 129.3656, .nature),
        ("형산강둘레길", "경북 포항시 남구 대잠동", 36.0089, 129.3589, .nature),

        // 역사/사찰
        ("보경사", "경북 포항시 북구 송라면 중산리 622", 36.1450, 129.2050, .culture),
        ("오어사", "경북 포항시 북구 신광면 마북리 535", 36.1089, 129.3511, .culture),
        ("장기읍성", "경북 포항시 남구 장기면 읍내리", 35.9333, 129.4833, .culture),
        ("흥해읍성", "경북 포항시 북구 흥해읍 성내리", 36.1089, 129.3511, .culture),

        // 맛집 거리
        ("구룡포 과메기거리", "경북 포항시 남구 구룡포읍 구룡포리", 35.9833, 129.5500, .restaurant),
        ("죽도시장 물회거리", "경북 포항시 북구 죽도동", 36.0325, 129.3656, .restaurant),
        ("연일 순대거리", "경북 포항시 남구 연일읍", 35.9833, 129.3500, .restaurant),

        // 카페/핫플
        ("포항운하 카페거리", "경북 포항시 북구 두호동", 36.0611, 129.3922, .cafe),
        ("영일대 스카이워크", "경북 포항시 북구 두호동", 36.0756, 129.3825, .tourist),

        // 기타 명소
        ("포항역", "경북 포항시 북구 대흥동 560-1", 36.0441, 129.3644, .tourist),
        ("포항시외버스터미널", "경북 포항시 북구 대흥동", 36.0190, 129.3435, .tourist),
        ("포항제철소 전망대", "경북 포항시 남구 동해면", 36.0200, 129.3800, .tourist),
        ("내연산 12폭포", "경북 포항시 북구 송라면", 36.1500, 129.2000, .nature)
    ]
}

// MARK: - 포항 기본 지역 데이터
struct PohangDistricts {
    /// 포항시 북구와 남구의 읍/면/동 지역 목록
    /// 각 지역의 중심 좌표(위도, 경도)를 포함
    static let districts: [(name: String, lat: Double, lng: Double)] = [
        // MARK: 북구 읍/면 (농촌 지역)
        ("북구 흥해읍", 36.1089, 129.3511),    // 포항 북부의 중심 읍
        ("북구 죽장면", 36.1833, 129.2167),    // 북서쪽 산간 지역
        ("북구 기북면", 36.1500, 129.2000),    // 서쪽 산간 지역
        ("북구 신광면", 36.0833, 129.2500),    // 서쪽 내륙 지역
        ("북구 청하면", 36.1667, 129.3333),    // 북쪽 해안 지역
        ("북구 송라면", 36.2000, 129.3667),    // 최북단 해안 지역
        ("북구 기계면", 36.0500, 129.2167),    // 남서쪽 내륙 지역

        // MARK: 북구 동 (도심 지역)
        ("북구 양학동", 36.0441, 129.3644),    // 포항역 인근
        ("북구 우현동", 36.0389, 129.3617),    // 구 도심 지역
        ("북구 덕수동", 36.0456, 129.3528),    // 내륙 주거 지역
        ("북구 창포동", 36.0567, 129.3711),    // 북쪽 주거 지역
        ("북구 환호동", 36.0633, 129.3789),    // 해안 주거 지역
        ("북구 여천동", 36.0344, 129.3478),    // 남쪽 내륙 지역
        ("북구 장성동", 36.0722, 129.3833),    // 북동쪽 해안 지역
        ("북구 두호동", 36.0611, 129.3922),    // 포항운하, 해수욕장

        // MARK: 남구 읍/면 (농촌 및 관광 지역)
        ("남구 오천읍", 36.0167, 129.3833),    // 동쪽 해안 읍
        ("남구 구룡포읍", 35.9833, 129.5500),  // 동쪽 어촌 관광지
        ("남구 연일읍", 35.9833, 129.3500),    // 남구 중심 읍
        ("남구 대송면", 35.9500, 129.3167),    // 남서쪽 내륙 지역
        ("남구 동해면", 35.9667, 129.4500),    // 동쪽 해안 지역
        ("남구 장기면", 35.9333, 129.4833),    // 남동쪽 해안 지역
        ("남구 호미곶면", 36.0833, 129.5667),  // 호미곶 (한반도 최동단)

        // MARK: 남구 동 (도심 지역)
        ("남구 상대동", 36.0178, 129.3511),    // 포스텍, 포항시청
        ("남구 해도동", 36.0089, 129.3589),    // 형산강 인근
        ("남구 송도동", 36.0133, 129.3656),    // 송도해수욕장
        ("남구 청림동", 36.0044, 129.3433),    // 주거 지역
        ("남구 효곡동", 35.9956, 129.3367),    // 주거 지역
        ("남구 대잠동", 36.0022, 129.3278),    // 서쪽 주거 지역
        ("남구 지곡동", 35.9889, 129.3211)     // 남서쪽 주거 지역
    ]
}

// MARK: - 스탬프 투어 위치 관리자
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
        // 백그라운드 업데이트는 Info.plist 설정 후 활성화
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

        guard let placeId = UUID(uuidString: region.identifier) else {
            print("❌ 잘못된 UUID: \(region.identifier)")
            return
        }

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

// MARK: - 대화 시스템
struct DialogueMessage: Codable, Identifiable {
    let id = UUID()
    let speaker: String  // "본부", "탐정", "목격자" 등
    let text: String
    let speakerIcon: String  // SF Symbol 이름

    enum CodingKeys: String, CodingKey {
        case speaker, text, speakerIcon
    }
}

// MARK: - 퀘스트 대화
struct QuestDialogue: Codable {
    let questId: String
    let introDialogues: [DialogueMessage]  // 퀘스트 시작 전 대화
    let successDialogues: [DialogueMessage]  // 성공 후 대화
    let failureDialogues: [DialogueMessage]?  // 실패 후 대화 (선택사항)
}

// MARK: - 현재 활성 퀘스트
@Model
final class ActiveQuest {
    var playerId: UUID
    var courseId: String
    var currentMissionIndex: Int
    var questState: String  // "dialogue_intro", "in_progress", "dialogue_success", "dialogue_failure", "completed", "game_over"
    var startedAt: Date
    var currentDialogueIndex: Int  // 현재 보고 있는 대화의 인덱스

    // MARK: - 타이머 관리
    var missionStartTime: Date?     // 현재 미션 시작 시간
    var missionEndTime: Date?       // 현재 미션 종료 시간 (시작시간 + 제한시간)
    var missionTimeLimitMinutes: Int?  // 현재 미션의 제한 시간 (분)
    var notificationIdentifier: String?  // Local notification ID

    init(playerId: UUID, courseId: String) {
        self.playerId = playerId
        self.courseId = courseId
        self.currentMissionIndex = 0
        self.questState = "dialogue_intro"
        self.startedAt = Date()
        self.currentDialogueIndex = 0
        self.missionStartTime = nil
        self.missionEndTime = nil
        self.missionTimeLimitMinutes = nil
        self.notificationIdentifier = nil
    }

    var isShowingDialogue: Bool {
        questState.contains("dialogue")
    }

    // MARK: - 타이머 관련 메서드
    func startMissionTimer(timeLimitMinutes: Int) {
        let now = Date()
        self.missionStartTime = now
        self.missionTimeLimitMinutes = timeLimitMinutes
        self.missionEndTime = Calendar.current.date(byAdding: .minute, value: timeLimitMinutes, to: now)

        print("⏰ [TIMER] 미션 타이머 시작: \(timeLimitMinutes)분")
        print("⏰ [TIMER] 시작 시간: \(now)")
        print("⏰ [TIMER] 종료 시간: \(missionEndTime!)")
    }

    func getRemainingTimeMinutes() -> Int {
        guard let endTime = missionEndTime else { return 0 }
        let remaining = endTime.timeIntervalSince(Date())
        return max(0, Int(ceil(remaining / 60.0)))
    }

    func getRemainingTimeSeconds() -> Int {
        guard let endTime = missionEndTime else { return 0 }
        let remaining = endTime.timeIntervalSince(Date())
        return max(0, Int(ceil(remaining)))
    }

    var isTimeExpired: Bool {
        guard let endTime = missionEndTime else { return false }
        return Date() >= endTime
    }

    func clearMissionTimer() {
        self.missionStartTime = nil
        self.missionEndTime = nil
        self.missionTimeLimitMinutes = nil
        self.notificationIdentifier = nil
        print("⏰ [TIMER] 미션 타이머 초기화")
    }
}

// MARK: - 맛집/카페 카테고리
enum RestaurantCategory: String, Codable, CaseIterable {
    case korean = "한식"
    case snack = "분식"
    case cafe = "카페"
    case dessert = "디저트"
    case seafood = "해산물"
    case other = "기타"

    var energyRecovery: Int {
        switch self {
        case .korean: return 50
        case .snack: return 30
        case .cafe: return 20
        case .dessert: return 15
        case .seafood: return 60
        case .other: return 25
        }
    }

    var timeBonus: Int {
        switch self {
        case .korean: return 0
        case .snack: return 10
        case .cafe: return 30
        case .dessert: return 15
        case .seafood: return 5
        case .other: return 10
        }
    }

    var icon: String {
        switch self {
        case .korean: return "bowl.fill"
        case .snack: return "takeoutbag.and.cup.and.straw.fill"
        case .cafe: return "cup.and.saucer.fill"
        case .dessert: return "birthday.cake.fill"
        case .seafood: return "fish.fill"
        case .other: return "fork.knife"
        }
    }

    var color: String {
        switch self {
        case .korean: return "red"
        case .snack: return "orange"
        case .cafe: return "brown"
        case .dessert: return "pink"
        case .seafood: return "blue"
        case .other: return "gray"
        }
    }
}

// MARK: - 맛집/휴게소
struct Restaurant: Identifiable, Codable {
    let id = UUID()
    let name: String
    let category: RestaurantCategory
    let latitude: Double
    let longitude: Double
    let description: String
    let specialBonus: String?  // 특별 보너스 설명

    enum CodingKeys: String, CodingKey {
        case name, category, latitude, longitude, description, specialBonus
    }

    var location: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - 맛집 방문 기록
@Model
final class RestaurantVisit {
    var id: UUID
    var playerId: UUID
    var restaurantName: String
    var category: String
    var visitedAt: Date
    var energyRecovered: Int
    var timeRecovered: Int

    init(playerId: UUID, restaurantName: String, category: RestaurantCategory) {
        self.id = UUID()
        self.playerId = playerId
        self.restaurantName = restaurantName
        self.category = category.rawValue
        self.visitedAt = Date()
        self.energyRecovered = category.energyRecovery
        self.timeRecovered = category.timeBonus
    }
}
