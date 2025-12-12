import Foundation
import CoreLocation

// MARK: - 미션 성공/실패 조건
enum MissionCondition {
    // 위치 기반 조건
    case 지정된_장소에_도착
    case 지정된_장소에서_벗어나기
    case 시간안에_지정된_장소에_도착
    case 시간안에_지정된_장소에서_벗어나기

    // 사진 기반 조건
    case 실제_카메라로_사진_촬영
    case 특정_배경이_포함된_사진_촬영
    case 음식_사진_촬영
    case 조형물_사진_촬영

    // 메시지 기반 조건
    case 텍스트_메시지_작성
    case 최소_글자수_메시지_작성

    // 시간 기반 조건
    case 제한시간_내_완료
    case 제한시간_초과

    // 위치 기반 실패 조건
    case 시간내_지정된장소_도착_실패
    case 시간내_지정된장소_벗어나기_실패

    // 액션 기반 실패 조건
    case 사진_촬영_실패
    case 메시지_작성_실패

    var description: String {
        switch self {
        case .지정된_장소에_도착:
            return "지정된 장소에 도착해야 합니다"
        case .지정된_장소에서_벗어나기:
            return "지정된 장소에서 벗어나야 합니다"
        case .시간안에_지정된_장소에_도착:
            return "제한 시간 내에 지정된 장소에 도착해야 합니다"
        case .시간안에_지정된_장소에서_벗어나기:
            return "제한 시간 내에 지정된 장소에서 벗어나야 합니다"
        case .실제_카메라로_사진_촬영:
            return "실제 카메라로 사진을 촬영해야 합니다"
        case .특정_배경이_포함된_사진_촬영:
            return "특정 배경이 포함된 사진을 촬영해야 합니다"
        case .음식_사진_촬영:
            return "음식 사진을 촬영해야 합니다"
        case .조형물_사진_촬영:
            return "조형물 사진을 촬영해야 합니다"
        case .텍스트_메시지_작성:
            return "텍스트 메시지를 작성해야 합니다"
        case .최소_글자수_메시지_작성:
            return "최소 글자수 이상의 메시지를 작성해야 합니다"
        case .제한시간_내_완료:
            return "제한 시간 내에 완료해야 합니다"
        case .제한시간_초과:
            return "제한 시간이 초과되었습니다"
        case .시간내_지정된장소_도착_실패:
            return "제한 시간 내에 장소에 도착하지 못했습니다"
        case .시간내_지정된장소_벗어나기_실패:
            return "제한 시간 내에 장소에서 벗어나지 못했습니다"
        case .사진_촬영_실패:
            return "사진 촬영에 실패했습니다"
        case .메시지_작성_실패:
            return "메시지 작성에 실패했습니다"
        }
    }
}

// MARK: - 미션 정의
enum MissionDefinition: String, CaseIterable {
    // 포항역 미션들
    case 포항역_스탬프_획득
    case 포항역_사진_촬영
    case 포항역_빠르게_벗어나기

    // 죽도시장 미션들
    case 죽도시장_맛집_인증샷
    case 죽도시장_탐색

    // 영일대 미션들
    case 영일대_스피드_챌린지
    case 영일대_스카이워크_인증
    case 영일대_일출_사진

    // 포항운하 미션들
    case 포항운하_산책_후기
    case 포항운하_숨은_조형물_찾기

    // 문화예술회관 미션들
    case 문화예술회관_스탬프

    // 호미곶 미션들
    case 호미곶_해맞이광장_인증
    case 호미곶_상생의손_사진

    // 구룡포 미션들
    case 구룡포_일본인가옥거리_탐방
    case 구룡포_과메기_맛집_인증

    var displayName: String {
        switch self {
        case .포항역_스탬프_획득: return "포항역 스탬프 획득"
        case .포항역_사진_촬영: return "포항역 건물 사진 촬영"
        case .포항역_빠르게_벗어나기: return "포항역 빠르게 벗어나기"
        case .죽도시장_맛집_인증샷: return "죽도시장 맛집 인증샷"
        case .죽도시장_탐색: return "죽도시장 탐색"
        case .영일대_스피드_챌린지: return "영일대 스피드 챌린지"
        case .영일대_스카이워크_인증: return "영일대 스카이워크 인증"
        case .영일대_일출_사진: return "영일대 일출 사진"
        case .포항운하_산책_후기: return "포항운하 산책 후기 남기기"
        case .포항운하_숨은_조형물_찾기: return "포항운하 숨은 조형물 찾기"
        case .문화예술회관_스탬프: return "문화예술회관 스탬프"
        case .호미곶_해맞이광장_인증: return "호미곶 해맞이광장 인증"
        case .호미곶_상생의손_사진: return "호미곶 상생의 손 사진"
        case .구룡포_일본인가옥거리_탐방: return "구룡포 일본인가옥거리 탐방"
        case .구룡포_과메기_맛집_인증: return "구룡포 과메기 맛집 인증"
        }
    }

    var type: MissionType {
        switch self {
        case .포항역_스탬프_획득, .문화예술회관_스탬프:
            return .stamp
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증:
            return .photo
        case .포항역_빠르게_벗어나기, .영일대_스피드_챌린지:
            return .timeLimit
        case .포항운하_산책_후기:
            return .message
        case .포항운하_숨은_조형물_찾기, .죽도시장_탐색, .호미곶_해맞이광장_인증, .구룡포_일본인가옥거리_탐방:
            return .hidden
        }
    }

    var successCondition: MissionCondition {
        switch self {
        case .포항역_스탬프_획득, .문화예술회관_스탬프:
            return .지정된_장소에_도착
        case .포항역_사진_촬영:
            return .실제_카메라로_사진_촬영
        case .포항역_빠르게_벗어나기:
            return .시간안에_지정된_장소에서_벗어나기
        case .죽도시장_맛집_인증샷, .구룡포_과메기_맛집_인증:
            return .음식_사진_촬영
        case .영일대_스피드_챌린지:
            return .시간안에_지정된_장소에_도착
        case .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진:
            return .특정_배경이_포함된_사진_촬영
        case .포항운하_산책_후기:
            return .텍스트_메시지_작성
        case .포항운하_숨은_조형물_찾기:
            return .조형물_사진_촬영
        case .죽도시장_탐색, .호미곶_해맞이광장_인증, .구룡포_일본인가옥거리_탐방:
            return .지정된_장소에_도착
        }
    }

    var failureCondition: MissionCondition {
        switch self {
        case .포항역_빠르게_벗어나기:
            return .시간내_지정된장소_벗어나기_실패
        case .영일대_스피드_챌린지:
            return .시간내_지정된장소_도착_실패
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증, .포항운하_숨은_조형물_찾기:
            return .사진_촬영_실패
        case .포항운하_산책_후기:
            return .메시지_작성_실패
        default:
            return .제한시간_초과
        }
    }

    var description: String {
        switch self {
        case .포항역_스탬프_획득:
            return "여정의 시작점인 포항역에서 스탬프를 획득하세요"
        case .포항역_사진_촬영:
            return "포항역 건물의 사진을 실제 카메라로 촬영하세요"
        case .포항역_빠르게_벗어나기:
            return "8분 안에 포항역에서 벗어나세요!"
        case .죽도시장_맛집_인증샷:
            return "죽도시장에서 포항 대표 음식(물회 or 회)와 함께 사진을 찍어주세요"
        case .죽도시장_탐색:
            return "죽도시장의 숨은 단서를 찾아보세요"
        case .영일대_스피드_챌린지:
            return "20분 안에 영일대해수욕장에 도착하세요!"
        case .영일대_스카이워크_인증:
            return "영일대 스카이워크에서 바다를 배경으로 사진을 찍어주세요"
        case .영일대_일출_사진:
            return "영일대 일출 명소에서 일출 사진을 촬영하세요"
        case .포항운하_산책_후기:
            return "포항운하를 산책한 후 감상평을 남겨주세요"
        case .포항운하_숨은_조형물_찾기:
            return "운하 카페거리에 숨어있는 특별한 조형물을 찾아보세요"
        case .문화예술회관_스탬프:
            return "포항문화예술회관에서 최종 스탬프를 획득하세요"
        case .호미곶_해맞이광장_인증:
            return "호미곶 해맞이광장에 도착하세요"
        case .호미곶_상생의손_사진:
            return "호미곶 상생의 손 조형물과 함께 사진을 찍어주세요"
        case .구룡포_일본인가옥거리_탐방:
            return "구룡포 일본인가옥거리를 탐방하세요"
        case .구룡포_과메기_맛집_인증:
            return "구룡포 과메기 맛집에서 음식 사진을 찍어주세요"
        }
    }

    var locationName: String {
        switch self {
        case .포항역_스탬프_획득, .포항역_사진_촬영, .포항역_빠르게_벗어나기:
            return "포항역"
        case .죽도시장_맛집_인증샷, .죽도시장_탐색:
            return "죽도시장"
        case .영일대_스피드_챌린지, .영일대_스카이워크_인증, .영일대_일출_사진:
            return "영일대해수욕장"
        case .포항운하_산책_후기, .포항운하_숨은_조형물_찾기:
            return "포항운하"
        case .문화예술회관_스탬프:
            return "포항문화예술회관"
        case .호미곶_해맞이광장_인증, .호미곶_상생의손_사진:
            return "호미곶"
        case .구룡포_일본인가옥거리_탐방, .구룡포_과메기_맛집_인증:
            return "구룡포"
        }
    }

    var targetLocation: CLLocationCoordinate2D {
        switch self {
        case .포항역_스탬프_획득, .포항역_사진_촬영, .포항역_빠르게_벗어나기:
            return CLLocationCoordinate2D(latitude: 36.0441, longitude: 129.3644)
        case .죽도시장_맛집_인증샷, .죽도시장_탐색:
            return CLLocationCoordinate2D(latitude: 36.0325, longitude: 129.3656)
        case .영일대_스피드_챌린지, .영일대_스카이워크_인증, .영일대_일출_사진:
            return CLLocationCoordinate2D(latitude: 36.0756, longitude: 129.3825)
        case .포항운하_산책_후기, .포항운하_숨은_조형물_찾기:
            return CLLocationCoordinate2D(latitude: 36.0611, longitude: 129.3922)
        case .문화예술회관_스탬프:
            return CLLocationCoordinate2D(latitude: 36.0389, longitude: 129.3617)
        case .호미곶_해맞이광장_인증, .호미곶_상생의손_사진:
            return CLLocationCoordinate2D(latitude: 36.0764, longitude: 129.5653)
        case .구룡포_일본인가옥거리_탐방, .구룡포_과메기_맛집_인증:
            return CLLocationCoordinate2D(latitude: 35.9914, longitude: 129.5649)
        }
    }

    var timeLimitMinutes: Int? {
        switch self {
        case .포항역_빠르게_벗어나기:
            return 8
        case .영일대_스피드_챌린지:
            return 20
        default:
            return nil
        }
    }

    var points: Int {
        switch self {
        case .포항역_스탬프_획득:
            return 100
        case .포항역_사진_촬영:
            return 150
        case .포항역_빠르게_벗어나기:
            return 200
        case .죽도시장_맛집_인증샷:
            return 150
        case .죽도시장_탐색:
            return 100
        case .영일대_스피드_챌린지:
            return 200
        case .영일대_스카이워크_인증:
            return 150
        case .영일대_일출_사진:
            return 180
        case .포항운하_산책_후기:
            return 100
        case .포항운하_숨은_조형물_찾기:
            return 250
        case .문화예술회관_스탬프:
            return 150
        case .호미곶_해맞이광장_인증:
            return 120
        case .호미곶_상생의손_사진:
            return 180
        case .구룡포_일본인가옥거리_탐방:
            return 130
        case .구룡포_과메기_맛집_인증:
            return 160
        }
    }

    var requiresCamera: Bool {
        switch self {
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .포항운하_숨은_조형물_찾기, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증:
            return true
        default:
            return false
        }
    }

    var requiredProof: String {
        if requiresCamera {
            return "실제 카메라 촬영 사진"
        }

        switch type {
        case .stamp:
            return "위치 인증"
        case .photo:
            return "사진"
        case .timeLimit:
            return "위치 인증"
        case .message:
            return "텍스트 메시지"
        case .hidden:
            return "위치 인증"
        }
    }

    var minimumMessageLength: Int? {
        switch self {
        case .포항운하_산책_후기:
            return 10  // 최소 10글자
        default:
            return nil
        }
    }

    var acceptableRadius: Double {
        // 미션 완료로 인정하는 거리 (미터)
        switch self {
        case .포항역_빠르게_벗어나기:
            return 200  // 200m 이상 벗어나야 함
        default:
            return 50   // 50m 이내에 있어야 함
        }
    }
}

// MARK: - 퀘스트 타이머 설정
struct QuestTimerConfiguration {
    let questId: String
    let initialTimeMinutes: Int
    let startsImmediately: Bool  // 퀘스트 화면에 표시되자마자 시작
    let warningTimeMinutes: Int  // 경고를 표시할 시간

    static let `default` = QuestTimerConfiguration(
        questId: "default",
        initialTimeMinutes: 480,  // 8시간
        startsImmediately: true,
        warningTimeMinutes: 60    // 1시간 남았을 때 경고
    )

    static let trainStartQuest = QuestTimerConfiguration(
        questId: "train_start",
        initialTimeMinutes: 8,    // 첫 미션: 8분
        startsImmediately: true,
        warningTimeMinutes: 2     // 2분 남았을 때 경고
    )
}
