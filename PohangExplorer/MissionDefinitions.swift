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

    // 시나리오 2: 죽도시장 전용 미션들
    case 죽도시장_도착_확인
    case 죽도시장_상인_인터뷰
    case 죽도시장_물회_사진
    case 죽도시장_골동품_단서_발견
    case 죽도시장_회센터_스탬프

    // 시나리오 3: 영일대 전용 미션들
    case 영일대_도착_인증
    case 영일대_스카이워크_사진
    case 영일대_암호메모_발견
    case 영일대_파도소리_녹음
    case 영일대_전망대_스탬프

    // 시나리오 4: 포항운하 전용 미션들
    case 포항운하_도착_확인
    case 포항운하_카페거리_탐색
    case 포항운하_조형물_사진
    case 포항운하_도난품_발견
    case 포항운하_산책후기_작성

    // 시나리오 5: 문화예술회관 전용 미션들
    case 문화예술회관_도착
    case 문화예술회관_전시작품_촬영
    case 문화예술회관_그림자와_대면
    case 문화예술회관_최종증거_수집
    case 문화예술회관_범인_체포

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

        // 시나리오 2: 죽도시장
        case .죽도시장_도착_확인: return "죽도시장 도착 인증"
        case .죽도시장_상인_인터뷰: return "상인에게 단서 얻기"
        case .죽도시장_물회_사진: return "죽도시장 물회 인증샷"
        case .죽도시장_골동품_단서_발견: return "훔쳐간 골동품 흔적 찾기"
        case .죽도시장_회센터_스탬프: return "횟센터 스탬프 획득"

        // 시나리오 3: 영일대
        case .영일대_도착_인증: return "영일대 도착 확인"
        case .영일대_스카이워크_사진: return "스카이워크 단서 촬영"
        case .영일대_암호메모_발견: return "암호가 적힌 메모 발견"
        case .영일대_파도소리_녹음: return "파도소리 속 단서"
        case .영일대_전망대_스탬프: return "전망대 스탬프 획득"

        // 시나리오 4: 포항운하
        case .포항운하_도착_확인: return "포항운하 도착 인증"
        case .포항운하_카페거리_탐색: return "카페거리 수상한 인물 추적"
        case .포항운하_조형물_사진: return "의심스러운 조형물 촬영"
        case .포항운하_도난품_발견: return "숨겨진 도난품 발견"
        case .포항운하_산책후기_작성: return "증거 기록 작성"

        // 시나리오 5: 문화예술회관
        case .문화예술회관_도착: return "문화예술회관 도착"
        case .문화예술회관_전시작품_촬영: return "훔친 전시작품 확인"
        case .문화예술회관_그림자와_대면: return "범인 '그림자'와 조우"
        case .문화예술회관_최종증거_수집: return "결정적 증거 확보"
        case .문화예술회관_범인_체포: return "범인 체포 완료"
        }
    }

    var type: MissionType {
        switch self {
        case .포항역_스탬프_획득, .문화예술회관_스탬프, .죽도시장_회센터_스탬프, .영일대_전망대_스탬프:
            return .stamp
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증,
             .죽도시장_물회_사진, .영일대_스카이워크_사진, .포항운하_조형물_사진, .문화예술회관_전시작품_촬영:
            return .photo
        case .포항역_빠르게_벗어나기, .영일대_스피드_챌린지:
            return .timeLimit
        case .포항운하_산책_후기, .포항운하_산책후기_작성:
            return .message
        case .포항운하_숨은_조형물_찾기, .죽도시장_탐색, .호미곶_해맞이광장_인증, .구룡포_일본인가옥거리_탐방,
             .죽도시장_도착_확인, .죽도시장_상인_인터뷰, .죽도시장_골동품_단서_발견,
             .영일대_도착_인증, .영일대_암호메모_발견, .영일대_파도소리_녹음,
             .포항운하_도착_확인, .포항운하_카페거리_탐색, .포항운하_도난품_발견,
             .문화예술회관_도착, .문화예술회관_그림자와_대면, .문화예술회관_최종증거_수집, .문화예술회관_범인_체포:
            return .hidden
        }
    }

    var successCondition: MissionCondition {
        switch self {
        case .포항역_스탬프_획득, .문화예술회관_스탬프, .죽도시장_회센터_스탬프, .영일대_전망대_스탬프:
            return .지정된_장소에_도착
        case .포항역_사진_촬영:
            return .실제_카메라로_사진_촬영
        case .포항역_빠르게_벗어나기:
            return .시간안에_지정된_장소에서_벗어나기
        case .죽도시장_맛집_인증샷, .구룡포_과메기_맛집_인증, .죽도시장_물회_사진:
            return .음식_사진_촬영
        case .영일대_스피드_챌린지:
            return .시간안에_지정된_장소에_도착
        case .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진, .영일대_스카이워크_사진, .문화예술회관_전시작품_촬영:
            return .특정_배경이_포함된_사진_촬영
        case .포항운하_산책_후기, .포항운하_산책후기_작성:
            return .텍스트_메시지_작성
        case .포항운하_숨은_조형물_찾기, .포항운하_조형물_사진:
            return .조형물_사진_촬영
        case .죽도시장_탐색, .호미곶_해맞이광장_인증, .구룡포_일본인가옥거리_탐방,
             .죽도시장_도착_확인, .죽도시장_상인_인터뷰, .죽도시장_골동품_단서_발견,
             .영일대_도착_인증, .영일대_암호메모_발견, .영일대_파도소리_녹음,
             .포항운하_도착_확인, .포항운하_카페거리_탐색, .포항운하_도난품_발견,
             .문화예술회관_도착, .문화예술회관_그림자와_대면, .문화예술회관_최종증거_수집, .문화예술회관_범인_체포:
            return .지정된_장소에_도착
        }
    }

    var failureCondition: MissionCondition {
        switch self {
        case .포항역_빠르게_벗어나기:
            return .시간내_지정된장소_벗어나기_실패
        case .영일대_스피드_챌린지:
            return .시간내_지정된장소_도착_실패
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증, .포항운하_숨은_조형물_찾기,
             .죽도시장_물회_사진, .영일대_스카이워크_사진, .포항운하_조형물_사진, .문화예술회관_전시작품_촬영:
            return .사진_촬영_실패
        case .포항운하_산책_후기, .포항운하_산책후기_작성:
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

        // 시나리오 2: 죽도시장
        case .죽도시장_도착_확인:
            return "죽도시장에 도착하여 탐정 활동을 시작하세요"
        case .죽도시장_상인_인터뷰:
            return "시장 상인들에게 수상한 인물에 대해 물어보세요"
        case .죽도시장_물회_사진:
            return "죽도시장 명물 물회를 촬영하여 잠복 활동을 위장하세요"
        case .죽도시장_골동품_단서_발견:
            return "훔쳐간 골동품의 흔적을 찾아내세요"
        case .죽도시장_회센터_스탬프:
            return "죽도시장 회센터에서 스탬프를 획득하세요"

        // 시나리오 3: 영일대
        case .영일대_도착_인증:
            return "용의자가 향한 영일대해수욕장에 도착하세요"
        case .영일대_스카이워크_사진:
            return "스카이워크에서 발견된 단서를 촬영하세요"
        case .영일대_암호메모_발견:
            return "숨겨진 암호 메모 '물길을 따라가라'를 발견하세요"
        case .영일대_파도소리_녹음:
            return "파도소리 속에 숨겨진 추가 단서를 확인하세요"
        case .영일대_전망대_스탬프:
            return "영일대 전망대에서 스탬프를 획득하세요"

        // 시나리오 4: 포항운하
        case .포항운하_도착_확인:
            return "암호가 가리키는 포항운하에 도착하세요"
        case .포항운하_카페거리_탐색:
            return "운하 카페거리에서 수상한 인물을 추적하세요"
        case .포항운하_조형물_사진:
            return "의심스러운 조형물 주변을 촬영하세요"
        case .포항운하_도난품_발견:
            return "조형물 뒤에 숨겨진 도난품을 발견하세요"
        case .포항운하_산책후기_작성:
            return "발견한 증거와 현장 상황을 기록으로 남기세요"

        // 시나리오 5: 문화예술회관
        case .문화예술회관_도착:
            return "최종 결전의 장소인 포항문화예술회관에 도착하세요"
        case .문화예술회관_전시작품_촬영:
            return "범인이 훔친 전시작품들을 확인하고 촬영하세요"
        case .문화예술회관_그림자와_대면:
            return "마침내 문화의 도둑 '그림자'와 대면하세요"
        case .문화예술회관_최종증거_수집:
            return "범인을 체포하기 위한 결정적 증거를 수집하세요"
        case .문화예술회관_범인_체포:
            return "모든 증거를 확보하고 범인을 체포하세요!"
        }
    }

    var locationName: String {
        switch self {
        case .포항역_스탬프_획득, .포항역_사진_촬영, .포항역_빠르게_벗어나기:
            return "포항역"
        case .죽도시장_맛집_인증샷, .죽도시장_탐색, .죽도시장_도착_확인, .죽도시장_상인_인터뷰, .죽도시장_물회_사진, .죽도시장_골동품_단서_발견, .죽도시장_회센터_스탬프:
            return "죽도시장"
        case .영일대_스피드_챌린지, .영일대_스카이워크_인증, .영일대_일출_사진, .영일대_도착_인증, .영일대_스카이워크_사진, .영일대_암호메모_발견, .영일대_파도소리_녹음, .영일대_전망대_스탬프:
            return "영일대해수욕장"
        case .포항운하_산책_후기, .포항운하_숨은_조형물_찾기, .포항운하_도착_확인, .포항운하_카페거리_탐색, .포항운하_조형물_사진, .포항운하_도난품_발견, .포항운하_산책후기_작성:
            return "포항운하"
        case .문화예술회관_스탬프, .문화예술회관_도착, .문화예술회관_전시작품_촬영, .문화예술회관_그림자와_대면, .문화예술회관_최종증거_수집, .문화예술회관_범인_체포:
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
        case .죽도시장_맛집_인증샷, .죽도시장_탐색, .죽도시장_도착_확인, .죽도시장_상인_인터뷰, .죽도시장_물회_사진, .죽도시장_골동품_단서_발견, .죽도시장_회센터_스탬프:
            return CLLocationCoordinate2D(latitude: 36.0325, longitude: 129.3656)
        case .영일대_스피드_챌린지, .영일대_스카이워크_인증, .영일대_일출_사진, .영일대_도착_인증, .영일대_스카이워크_사진, .영일대_암호메모_발견, .영일대_파도소리_녹음, .영일대_전망대_스탬프:
            return CLLocationCoordinate2D(latitude: 36.0756, longitude: 129.3825)
        case .포항운하_산책_후기, .포항운하_숨은_조형물_찾기, .포항운하_도착_확인, .포항운하_카페거리_탐색, .포항운하_조형물_사진, .포항운하_도난품_발견, .포항운하_산책후기_작성:
            return CLLocationCoordinate2D(latitude: 36.0611, longitude: 129.3922)
        case .문화예술회관_스탬프, .문화예술회관_도착, .문화예술회관_전시작품_촬영, .문화예술회관_그림자와_대면, .문화예술회관_최종증거_수집, .문화예술회관_범인_체포:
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

        // 시나리오 2: 죽도시장 (탐정 스토리)
        case .죽도시장_도착_확인:
            return 100
        case .죽도시장_상인_인터뷰:
            return 150
        case .죽도시장_물회_사진:
            return 150
        case .죽도시장_골동품_단서_발견:
            return 200
        case .죽도시장_회센터_스탬프:
            return 120

        // 시나리오 3: 영일대 (탐정 스토리)
        case .영일대_도착_인증:
            return 100
        case .영일대_스카이워크_사진:
            return 150
        case .영일대_암호메모_발견:
            return 200
        case .영일대_파도소리_녹음:
            return 150
        case .영일대_전망대_스탬프:
            return 120

        // 시나리오 4: 포항운하 (탐정 스토리)
        case .포항운하_도착_확인:
            return 100
        case .포항운하_카페거리_탐색:
            return 150
        case .포항운하_조형물_사진:
            return 150
        case .포항운하_도난품_발견:
            return 250
        case .포항운하_산책후기_작성:
            return 120

        // 시나리오 5: 문화예술회관 (탐정 스토리 - 최종)
        case .문화예술회관_도착:
            return 150
        case .문화예술회관_전시작품_촬영:
            return 200
        case .문화예술회관_그림자와_대면:
            return 300
        case .문화예술회관_최종증거_수집:
            return 250
        case .문화예술회관_범인_체포:
            return 500
        }
    }

    var requiresCamera: Bool {
        switch self {
        case .포항역_사진_촬영, .죽도시장_맛집_인증샷, .영일대_스카이워크_인증, .영일대_일출_사진, .포항운하_숨은_조형물_찾기, .호미곶_상생의손_사진, .구룡포_과메기_맛집_인증,
             .죽도시장_물회_사진, .영일대_스카이워크_사진, .포항운하_조형물_사진, .문화예술회관_전시작품_촬영:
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

// MARK: - Mission 객체 생성 Extension
extension MissionDefinition {
    /// MissionDefinition을 실제 Mission 객체로 변환
    func toMission() -> Mission {
        return Mission(
            type: self.type,
            title: self.displayName,
            description: self.description,
            locationName: self.locationName,
            requiredProof: self.requiredProof,
            timeLimit: self.timeLimitMinutes,
            points: self.points
        )
    }
}

// MARK: - 미션 관리자
struct MissionManager {
    /// 특정 미션 가져오기
    static func getMission(_ definition: MissionDefinition) -> Mission {
        return definition.toMission()
    }

    /// 여러 미션을 한 번에 가져오기
    static func getMissions(_ definitions: [MissionDefinition]) -> [Mission] {
        return definitions.map { $0.toMission() }
    }
}

// MARK: - 코스별 미션 세트 정의
extension MissionManager {
    /// 도심 문화 탐방 코스 미션들 (탐정 스토리 라인)
    static var 도심문화탐방_미션들: [Mission] {
        getMissions([
            // 시나리오 1: 포항역 (튜토리얼에서 완료)
            .포항역_스탬프_획득,

            // 시나리오 2: 죽도시장
            .죽도시장_도착_확인,
            .죽도시장_상인_인터뷰,
            .죽도시장_물회_사진,
            .죽도시장_골동품_단서_발견,
            .죽도시장_회센터_스탬프,

            // 시나리오 3: 영일대해수욕장
            .영일대_도착_인증,
            .영일대_스카이워크_사진,
            .영일대_암호메모_발견,
            .영일대_파도소리_녹음,
            .영일대_전망대_스탬프,

            // 시나리오 4: 포항운하
            .포항운하_도착_확인,
            .포항운하_카페거리_탐색,
            .포항운하_조형물_사진,
            .포항운하_도난품_발견,
            .포항운하_산책후기_작성,

            // 시나리오 5: 문화예술회관 (최종)
            .문화예술회관_도착,
            .문화예술회관_전시작품_촬영,
            .문화예술회관_그림자와_대면,
            .문화예술회관_최종증거_수집,
            .문화예술회관_범인_체포
        ])
    }

    /// 해안 절경 드라이브 코스 미션들
    static var 해안절경드라이브_미션들: [Mission] {
        getMissions([
            .포항역_스탬프_획득,
            .호미곶_상생의손_사진,
            .호미곶_해맞이광장_인증,
            .구룡포_일본인가옥거리_탐방,
            .구룡포_과메기_맛집_인증
        ])
    }

    /// 역사문화 체험 코스 미션들
    static var 역사문화체험_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "역사여행 시작", description: "포항역에서 역사문화 탐방의 시작을 알리세요", locationName: "포항역", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "가장 인상깊은 전시작품", description: "시립미술관에서 가장 마음에 드는 작품과 함께 사진을 남기세요", locationName: "포항시립미술관", requiredProof: "작품 사진", points: 150),
            createCustomMission(type: .message, title: "고찰에서의 명상", description: "오어사에서 느낀 평온함을 글로 표현해주세요", locationName: "오어사", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "읍성 탐방 완료", description: "흥해읍성을 돌아보고 스탬프를 획득하세요", locationName: "흥해읍성", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .hidden, title: "철강의 역사 퀴즈", description: "포스코역사관에서 포스코 설립 연도를 찾아보세요", locationName: "포스코역사관", requiredProof: "연도 텍스트", points: 200),
            createCustomMission(type: .photo, title: "역사관 전시물 인증", description: "포스코역사관의 대표 전시물을 촬영하세요", locationName: "포스코역사관", requiredProof: "전시물 사진", points: 150)
        ]
    }

    /// 가족 나들이 코스 미션들
    static var 가족나들이_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "가족여행 출발!", description: "온 가족이 함께 포항역에서 여행을 시작하세요", locationName: "포항역", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "해양생물과 함께", description: "해양과학관에서 가장 좋아하는 해양생물과 사진을 찍어주세요", locationName: "포항해양과학관", requiredProof: "생물 사진", points: 150),
            createCustomMission(type: .hidden, title: "모래성 건축가", description: "영일대 해변에서 가족이 함께 만든 모래성을 촬영하세요", locationName: "영일대해수욕장", requiredProof: "모래성 사진", points: 200),
            createCustomMission(type: .stamp, title: "영일대 스탬프", description: "영일대해수욕장에서 스탬프를 획득하세요", locationName: "영일대해수욕장", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .message, title: "가족 여행 소감", description: "아이들과 함께한 여행의 소감을 남겨주세요", locationName: "송도해수욕장", requiredProof: "텍스트 메시지", points: 100),
            createCustomMission(type: .photo, title: "환호공원 놀이터", description: "환호공원에서 아이들이 노는 모습을 사진으로 남기세요", locationName: "환호공원", requiredProof: "가족 사진", points: 150)
        ]
    }

    /// 자연 힐링 코스 미션들
    static var 자연힐링_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "힐링 여행 시작", description: "포항역에서 자연 힐링 여행을 시작하세요", locationName: "포항역", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "계곡의 청정함", description: "청하골 계곡의 맑은 물을 촬영하세요", locationName: "청하골", requiredProof: "계곡 사진", points: 150),
            createCustomMission(type: .message, title: "자연에서의 명상", description: "청하골 계곡에서 느낀 평화로움을 글로 남겨주세요", locationName: "청하골", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "칠포 해변 스탬프", description: "한적한 칠포해수욕장에서 스탬프를 획득하세요", locationName: "칠포해수욕장", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .hidden, title: "월포 일출 명당 찾기", description: "월포해수욕장에서 최고의 일출 포인트를 찾아보세요", locationName: "월포해수욕장", requiredProof: "일출 포인트 사진", points: 200),
            createCustomMission(type: .photo, title: "청하한우 인증", description: "청하 명품 한우 요리와 함께 사진을 찍어주세요", locationName: "청하한우마을", requiredProof: "음식 사진", points: 200)
        ]
    }

    /// 송도 포스텍 코스 미션들
    static var 송도포스텍_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "버스터미널 출발", description: "포항시외버스터미널에서 여정을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "송도 해변 인증", description: "송도해수욕장의 파도와 함께 사진을 찍어주세요", locationName: "송도해수욕장", requiredProof: "해변 사진", points: 150),
            createCustomMission(type: .timeLimit, title: "포스텍 스피드 투어", description: "30분 안에 포스텍에 도착하세요", locationName: "포스텍", requiredProof: "위치 인증", timeLimit: 30, points: 200),
            createCustomMission(type: .stamp, title: "명문대 스탬프", description: "포스텍 캠퍼스에서 스탬프를 획득하세요", locationName: "포스텍", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .message, title: "강변 산책 후기", description: "형산강둘레길을 걸으며 느낀 감상을 남겨주세요", locationName: "형산강둘레길", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .hidden, title: "야경 명소 발견", description: "제철소 전망대에서 가장 아름다운 야경 포인트를 찾아보세요", locationName: "포항제철소 전망대", requiredProof: "야경 사진", points: 250)
        ]
    }

    /// 동해안 일주 코스 미션들
    static var 동해안일주_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "동해안 일주 출발", description: "포항시외버스터미널에서 긴 여정을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .timeLimit, title: "호미곶 극한 챌린지", description: "90분 안에 호미곶에 도착하세요!", locationName: "호미곶", requiredProof: "위치 인증", timeLimit: 90, points: 300),
            createCustomMission(type: .photo, title: "상생의 손 일출", description: "호미곶 상생의 손 조형물과 바다를 배경으로 사진을 찍어주세요", locationName: "호미곶", requiredProof: "조형물 사진", points: 200),
            createCustomMission(type: .stamp, title: "구룡포항 스탬프", description: "구룡포항에서 스탬프를 획득하세요", locationName: "구룡포항", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .message, title: "어항의 삶", description: "구룡포항에서 본 어부들의 삶에 대한 소감을 남겨주세요", locationName: "구룡포항", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .hidden, title: "장기곶 숨은 등대", description: "장기곶에서 가장 오래된 등대를 찾아보세요", locationName: "장기곶", requiredProof: "등대 사진", points: 250),
            createCustomMission(type: .photo, title: "영일대 피날레", description: "영일대해수욕장에서 여정의 마지막을 기념하는 사진을 남기세요", locationName: "영일대해수욕장", requiredProof: "기념 사진", points: 200)
        ]
    }

    /// 맛집 투어 코스 미션들
    static var 맛집투어_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "맛집 투어 시작", description: "포항시외버스터미널에서 미식 여행을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "죽도시장 물회 인증", description: "죽도시장의 신선한 물회와 함께 사진을 찍어주세요", locationName: "죽도시장", requiredProof: "음식 사진", points: 200),
            createCustomMission(type: .message, title: "물회 맛 평가", description: "죽도시장 물회를 먹고 맛에 대한 평가를 남겨주세요", locationName: "죽도시장", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "과메기 명인 스탬프", description: "구룡포 과메기거리에서 스탬프를 획득하세요", locationName: "구룡포 과메기거리", requiredProof: "위치 인증", points: 200),
            createCustomMission(type: .photo, title: "대게 인증샷", description: "양포항에서 싱싱한 대게와 함께 사진을 남기세요", locationName: "양포항", requiredProof: "음식 사진", points: 200),
            createCustomMission(type: .hidden, title: "순대 맛집의 비밀", description: "연일읍 순대골목에서 가장 오래된 맛집을 찾아보세요", locationName: "연일읍 순대골목", requiredProof: "가게 사진", points: 200)
        ]
    }

    /// 내연산 트레킹 코스 미션들
    static var 내연산트레킹_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "자연 탐방 출발", description: "포항시외버스터미널에서 자연 탐방을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "12폭포 중 가장 아름다운 폭포", description: "내연산 12폭포 중 가장 인상깊은 폭포를 촬영하세요", locationName: "내연산", requiredProof: "폭포 사진", points: 200),
            createCustomMission(type: .timeLimit, title: "산악 트레킹 챌린지", description: "3시간 안에 내연산 트레킹을 완료하세요", locationName: "내연산", requiredProof: "완료 인증", timeLimit: 180, points: 300),
            createCustomMission(type: .message, title: "고찰에서의 깨달음", description: "보경사에서 느낀 평화와 깨달음을 글로 남겨주세요", locationName: "보경사", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "보경사 스탬프", description: "천년 고찰 보경사에서 스탬프를 획득하세요", locationName: "보경사", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .hidden, title: "칠포 숨은 명당", description: "칠포해수욕장에서 현지인만 아는 조용한 포인트를 찾아보세요", locationName: "칠포해수욕장", requiredProof: "숨은 장소 사진", points: 250)
        ]
    }

    /// 문화예술 탐방 코스 미션들
    static var 문화예술탐방_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "문화예술 여행 시작", description: "포항시외버스터미널에서 문화예술 탐방을 시작하세요", locationName: "포항시외버스터미널", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "예술작품 인증", description: "시립미술관에서 가장 감동적인 작품을 촬영하세요", locationName: "포항시립미술관", requiredProof: "작품 사진", points: 150),
            createCustomMission(type: .message, title: "예술에 대한 소감", description: "시립미술관 전시를 보고 느낀 점을 글로 남겨주세요", locationName: "포항시립미술관", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "스페이스워크 스탬프", description: "복합문화공간 스페이스워크에서 스탬프를 획득하세요", locationName: "스페이스워크", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .hidden, title: "공연장 숨은 역사", description: "포항문화예술회관의 건립 연도를 찾아보세요", locationName: "포항문화예술회관", requiredProof: "연도 텍스트", points: 200),
            createCustomMission(type: .photo, title: "근대 건축물 발견", description: "구시가지에서 가장 오래된 건축물을 찾아 촬영하세요", locationName: "구시가지 골목투어", requiredProof: "건축물 사진", points: 200)
        ]
    }

    /// 포항 완전정복 코스 미션들
    static var 포항완전정복_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "완전정복 도전 시작", description: "포항IC에서 하루 완전정복 챌린지를 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .message, title: "고찰의 평화", description: "보경사에서 느낀 고요함을 글로 표현해주세요", locationName: "보경사", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .timeLimit, title: "호미곶 드라이브 챌린지", description: "60분 안에 호미곶에 도착하세요!", locationName: "호미곶", requiredProof: "위치 인증", timeLimit: 60, points: 300),
            createCustomMission(type: .photo, title: "상생의 손 인증", description: "호미곶의 상징 상생의 손과 함께 사진을 남기세요", locationName: "호미곶", requiredProof: "조형물 사진", points: 200),
            createCustomMission(type: .stamp, title: "역사거리 스탬프", description: "구룡포 근대문화역사거리에서 스탬프를 획득하세요", locationName: "구룡포 근대문화역사거리", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .hidden, title: "일본인가옥의 비밀", description: "일본인가옥거리에서 가장 오래된 가옥을 찾아보세요", locationName: "구룡포 근대문화역사거리", requiredProof: "가옥 사진", points: 250),
            createCustomMission(type: .photo, title: "영일대 일몰", description: "영일대해수욕장에서 아름다운 일몰 사진을 찍어주세요", locationName: "영일대해수욕장", requiredProof: "일몰 사진", points: 200),
            createCustomMission(type: .stamp, title: "죽도시장 피날레", description: "죽도시장에서 하루 여정의 마지막 스탬프를 획득하세요", locationName: "죽도시장", requiredProof: "위치 인증", points: 200)
        ]
    }

    /// 산사순례 코스 미션들
    static var 산사순례_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "산사순례 출발", description: "포항IC에서 산사순례 여정을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "오어사 고찰 인증", description: "신라시대 고찰 오어사의 전각을 촬영하세요", locationName: "오어사", requiredProof: "사찰 사진", points: 150),
            createCustomMission(type: .message, title: "치유의 숲 명상", description: "운제산 치유의 숲에서 느낀 힐링의 경험을 글로 남겨주세요", locationName: "운제산 치유의 숲", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "치유의 숲 스탬프", description: "운제산 치유의 숲에서 스탬프를 획득하세요", locationName: "운제산 치유의 숲", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .photo, title: "12폭포 컬렉션", description: "내연산 12폭포 중 3개 이상의 폭포를 촬영하세요", locationName: "내연산 12폭포", requiredProof: "폭포 사진들", points: 250),
            createCustomMission(type: .hidden, title: "보경사 숨은 보물", description: "보경사에서 천년 역사의 유물을 찾아보세요", locationName: "보경사", requiredProof: "유물 사진", points: 250),
            createCustomMission(type: .stamp, title: "보경사 최종 스탬프", description: "천년 고찰 보경사에서 순례의 마지막 스탬프를 획득하세요", locationName: "보경사", requiredProof: "위치 인증", points: 200)
        ]
    }

    /// 해안 드라이브 코스 미션들
    static var 해안드라이브_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "해안 드라이브 시작", description: "포항IC에서 동해안 드라이브를 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "월포 일출 명소", description: "월포해수욕장의 아름다운 해안선을 촬영하세요", locationName: "월포해수욕장", requiredProof: "해안 사진", points: 150),
            createCustomMission(type: .stamp, title: "호미곶 스탬프", description: "한반도 최동단 호미곶에서 스탬프를 획득하세요", locationName: "호미곶", requiredProof: "위치 인증", points: 200),
            createCustomMission(type: .message, title: "최동단에서의 소감", description: "한반도 최동단에 서서 느낀 감정을 글로 남겨주세요", locationName: "호미곶", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .photo, title: "구룡포 어항 풍경", description: "구룡포항의 생동감 넘치는 어항 모습을 담아주세요", locationName: "구룡포항", requiredProof: "어항 사진", points: 150),
            createCustomMission(type: .hidden, title: "장기곶 등대 역사", description: "장기곶 등대의 역사를 찾아보세요", locationName: "장기곶", requiredProof: "등대 정보 텍스트", points: 200),
            createCustomMission(type: .photo, title: "영일대 야경 인증", description: "영일대해수욕장의 환상적인 야경을 촬영하세요", locationName: "영일대해수욕장", requiredProof: "야경 사진", points: 250)
        ]
    }

    /// 온천 힐링 코스 미션들
    static var 온천힐링_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "힐링 여행 출발", description: "포항IC에서 온천 힐링 여행을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "북부 해변의 고요함", description: "한적한 북부해수욕장의 평화로운 풍경을 담아주세요", locationName: "북부해수욕장", requiredProof: "해변 사진", points: 150),
            createCustomMission(type: .message, title: "온천욕 후기", description: "청하온천에서의 힐링 경험을 글로 남겨주세요", locationName: "청하온천", requiredProof: "텍스트 메시지", points: 200),
            createCustomMission(type: .stamp, title: "청하온천 스탬프", description: "청하온천에서 스탬프를 획득하세요", locationName: "청하온천", requiredProof: "위치 인증", points: 150),
            createCustomMission(type: .photo, title: "계곡의 청정함", description: "청하골 계곡의 맑은 자연을 사진으로 남기세요", locationName: "청하골", requiredProof: "계곡 사진", points: 150),
            createCustomMission(type: .hidden, title: "한우마을 명인 찾기", description: "청하한우마을에서 한우 명인을 찾아보세요", locationName: "청하한우마을", requiredProof: "명인 인증", points: 200),
            createCustomMission(type: .photo, title: "청하한우 미식", description: "청하 명품 한우 요리를 촬영하세요", locationName: "청하한우마을", requiredProof: "음식 사진", points: 200)
        ]
    }

    /// 남부권 어촌체험 코스 미션들
    static var 남부권어촌체험_미션들: [Mission] {
        [
            createCustomMission(type: .stamp, title: "어촌 체험 시작", description: "포항IC에서 남부권 어촌 체험을 시작하세요", locationName: "포항IC", requiredProof: "위치 인증", points: 100),
            createCustomMission(type: .photo, title: "구룡포항 어선 인증", description: "구룡포항의 색색깔 어선들을 촬영하세요", locationName: "구룡포항", requiredProof: "어선 사진", points: 150),
            createCustomMission(type: .message, title: "어촌의 삶", description: "구룡포항에서 느낀 어촌 사람들의 삶에 대해 글을 남겨주세요", locationName: "구룡포항", requiredProof: "텍스트 메시지", points: 150),
            createCustomMission(type: .stamp, title: "양포항 대게 스탬프", description: "대게 명소 양포항에서 스탬프를 획득하세요", locationName: "양포항", requiredProof: "위치 인증", points: 200),
            createCustomMission(type: .photo, title: "대게 미식 인증", description: "양포항의 싱싱한 대게 요리를 촬영하세요", locationName: "양포항", requiredProof: "음식 사진", points: 200),
            createCustomMission(type: .hidden, title: "장기읍성 역사 퀴즈", description: "장기읍성의 건립 시기를 찾아보세요", locationName: "장기읍성", requiredProof: "역사 정보 텍스트", points: 200),
            createCustomMission(type: .photo, title: "장기곶 일몰 인증", description: "장기곶 등대에서 환상적인 일몰을 촬영하세요", locationName: "장기곶 등대", requiredProof: "일몰 사진", points: 250)
        ]
    }

    // MARK: - 커스텀 미션 생성 헬퍼
    /// MissionDefinition에 없는 특수 미션을 직접 생성
    static func createCustomMission(
        type: MissionType,
        title: String,
        description: String,
        locationName: String,
        requiredProof: String,
        timeLimit: Int? = nil,
        points: Int
    ) -> Mission {
        return Mission(
            type: type,
            title: title,
            description: description,
            locationName: locationName,
            requiredProof: requiredProof,
            timeLimit: timeLimit,
            points: points
        )
    }
}
