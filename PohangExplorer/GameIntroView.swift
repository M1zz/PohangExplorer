import SwiftUI
import SwiftData

// MARK: - 플레이어 프로필
@Model
final class PlayerProfile {
    var id: UUID
    var nickname: String
    var level: Int
    var totalExp: Int
    var title: String
    var avatarIcon: String
    var createdAt: Date
    var totalPoints: Int
    var completedScenarios: Int
    var totalDistance: Double
    var preferredTheme: String?  // 선호 테마 (선택사항)
    var preferredTransportation: String?  // 선호 교통수단 (선택사항)

    // MARK: - 코드 입력 횟수 제한 시스템
    var codeAttempts: Int           // 현재 남은 코드 입력 횟수
    var maxCodeAttempts: Int        // 최대 코드 입력 횟수
    var nextAttemptRefillTime: Date?  // 다음 횟수 충전 시간

    // MARK: - 레거시 필드 (호환성 유지용 - 사용 안 함)
    var currentEnergy: Int = 100
    var maxEnergy: Int = 100
    var remainingTime: Int = 480
    var initialTime: Int = 480

    init(nickname: String) {
        self.id = UUID()
        self.nickname = nickname
        self.level = 1
        self.totalExp = 0
        self.title = "견습 탐정"
        self.avatarIcon = "person.circle.fill"
        self.createdAt = Date()
        self.totalPoints = 0
        self.completedScenarios = 0
        self.totalDistance = 0.0

        // 초기 코드 입력 횟수 설정
        self.maxCodeAttempts = 3
        self.codeAttempts = 3
        self.nextAttemptRefillTime = nil
    }

    var expToNextLevel: Int {
        level * 100
    }

    var currentLevelProgress: Double {
        guard expToNextLevel > 0 else { return 0 }
        return Double(totalExp % expToNextLevel) / Double(expToNextLevel)
    }

    // 탐정 계급 시스템
    var detectiveRank: String {
        switch level {
        case 1...2:
            return "견습 탐정"
        case 3...5:
            return "신참 탐정"
        case 6...9:
            return "일반 탐정"
        case 10...14:
            return "베테랑 탐정"
        case 15...19:
            return "수석 탐정"
        case 20...24:
            return "특급 탐정"
        case 25...29:
            return "명탐정"
        default:
            return "전설의 탐정"
        }
    }

    // 레벨업 시 계급 업데이트
    func updateRank() {
        self.title = detectiveRank
    }

    // MARK: - 코드 입력 횟수 관리 메서드

    /// 코드 입력 시도 (횟수 차감)
    func consumeCodeAttempt() {
        guard codeAttempts > 0 else { return }
        codeAttempts -= 1

        // 횟수가 0이 되면 30분 후 충전 시작
        if codeAttempts == 0 && nextAttemptRefillTime == nil {
            nextAttemptRefillTime = Date().addingTimeInterval(30 * 60) // 30분
        }
    }

    /// 충전 시간 체크 및 자동 복구
    func checkAndRefillAttempts() {
        guard let refillTime = nextAttemptRefillTime else { return }

        if Date() >= refillTime {
            // 충전 완료
            codeAttempts = maxCodeAttempts
            nextAttemptRefillTime = nil
        }
    }

    /// 남은 충전 시간 (초)
    var remainingRefillTime: TimeInterval {
        guard let refillTime = nextAttemptRefillTime else { return 0 }
        return max(0, refillTime.timeIntervalSince(Date()))
    }

    /// 충전 중인지 여부
    var isRefilling: Bool {
        nextAttemptRefillTime != nil && remainingRefillTime > 0
    }

    /// 코드 입력 가능 여부
    var canInputCode: Bool {
        return codeAttempts > 0
    }

    // MARK: - 레거시 메서드 (호환성 유지용 - 아무것도 안 함)
    func consumeEnergy(_ amount: Int) { }
    func recoverEnergy(_ amount: Int) { }
    func consumeTime(_ minutes: Int) { }
    func addTime(_ minutes: Int) { }

    var energyPercentage: Double { 1.0 }
    var timePercentage: Double { 1.0 }
    var isLowEnergy: Bool { false }
    var isLowTime: Bool { false }
    var isGameOver: Bool { false }
}

// MARK: - 게임 인트로 뷰
struct GameIntroView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]

    @Binding var hasCompletedIntro: Bool

    @State private var showingStory = true
    @State private var storyPhase = 0
    @State private var showingNameInput = false
    @State private var showingTransportationSelection = false
    @State private var playerName = ""
    @State private var selectedTransportation: TourCourse.TransportationType?
    @State private var isCreatingPlayer = false  // 중복 생성 방지

    let storyTexts = [
        "2025년 1월 15일, 포항시...",
        "연쇄 절도 사건의 용의자 '그림자'\n포항 곳곳에 흔적을 남기고 사라졌다.",
        "15개의 사건 현장, 98개의 단서...\n당신은 이 미스터리를 풀 수 있는가?",
        "탐정이여, 지금 수사를 시작하라..."
    ]

    var body: some View {
        ZStack {
            // 배경 - 미스터리 다크 테마
            LinearGradient(
                colors: [.black, .blue.opacity(0.4), .purple.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            if showingStory {
                StoryPhaseView(
                    text: storyTexts[min(storyPhase, storyTexts.count - 1)],
                    phase: storyPhase,
                    totalPhases: storyTexts.count
                ) {
                    withAnimation {
                        if storyPhase < storyTexts.count - 1 {
                            storyPhase += 1
                        } else {
                            showingStory = false
                            showingNameInput = true
                        }
                    }
                }
            } else if showingNameInput {
                PlayerCreationView(playerName: $playerName) {
                    withAnimation {
                        showingNameInput = false
                        showingTransportationSelection = true
                    }
                }
            } else if showingTransportationSelection {
                TransportationSelectionView(selectedTransportation: $selectedTransportation) {
                    createPlayer()
                }
            }
        }
    }

    private func createPlayer() {
        // 중복 생성 방지
        guard !isCreatingPlayer else {
            print("⚠️ [DEBUG] 이미 플레이어 생성 중입니다. 중복 실행 방지")
            return
        }

        // 이미 프로필이 있는지 확인
        if !profiles.isEmpty {
            print("⚠️ [DEBUG] 이미 프로필이 존재합니다. 새로 생성하지 않고 기존 프로필 사용")
            hasCompletedIntro = true
            return
        }

        isCreatingPlayer = true
        print("🔍 [DEBUG] createPlayer() 시작 - 새 프로필 생성")

        let profile = PlayerProfile(nickname: playerName.isEmpty ? "Detective" : playerName)
        print("🔍 [DEBUG] PlayerProfile 생성 완료: \(profile.nickname)")

        // 교통수단이 선택되지 않았으면 기차를 기본값으로
        let transportation = selectedTransportation ?? .train
        print("🔍 [DEBUG] 선택된 교통수단: \(selectedTransportation?.rawValue ?? "없음") -> 사용할 교통수단: \(transportation.rawValue)")

        profile.preferredTransportation = transportation.rawValue
        modelContext.insert(profile)
        print("🔍 [DEBUG] PlayerProfile modelContext에 insert 완료")

        // 교통수단에 따라 첫 코스 선택
        let firstCourse = getFirstCourse(for: transportation)
        print("🔍 [DEBUG] 첫 코스 선택 완료: \(firstCourse.name), ID: \(firstCourse.id.uuidString)")

        // ActiveQuest 생성
        let activeQuest = ActiveQuest(playerId: profile.id, courseId: firstCourse.id.uuidString)
        print("🔍 [DEBUG] ActiveQuest 생성 완료: playerId=\(profile.id), courseId=\(firstCourse.id.uuidString)")

        modelContext.insert(activeQuest)
        print("🔍 [DEBUG] ActiveQuest modelContext에 insert 완료")

        do {
            try modelContext.save()
            print("✅ [DEBUG] modelContext.save() 성공 - 프로필과 퀘스트 저장됨")
            print("✅ [DEBUG] 인트로 완료 - GameRootView로 전환됩니다")

            // 저장 성공 후 화면 전환 (충분한 지연 시간)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation {
                    hasCompletedIntro = true
                }
                print("✅ [DEBUG] hasCompletedIntro = true 설정 완료")
            }
        } catch {
            print("❌ [DEBUG] modelContext.save() 실패: \(error)")
            print("❌ [DEBUG] 저장 실패로 인해 화면 전환이 안됩니다")
            isCreatingPlayer = false  // 실패 시 다시 시도 가능하도록
        }

        print("🔍 [DEBUG] createPlayer() 완료")
    }

    // 디버그용: 모든 데이터 삭제 (일반적으로 사용 안 함)
    private func clearOldData() {
        print("🗑️ [DEBUG] 기존 데이터 정리 시작")

        // 기존 프로필 삭제
        let profileDescriptor = FetchDescriptor<PlayerProfile>()
        if let profiles = try? modelContext.fetch(profileDescriptor) {
            for profile in profiles {
                modelContext.delete(profile)
                print("🗑️ [DEBUG] 기존 프로필 삭제: \(profile.nickname)")
            }
        }

        // 기존 퀘스트 삭제
        let questDescriptor = FetchDescriptor<ActiveQuest>()
        if let quests = try? modelContext.fetch(questDescriptor) {
            for quest in quests {
                modelContext.delete(quest)
                print("🗑️ [DEBUG] 기존 퀘스트 삭제")
            }
        }

        try? modelContext.save()
        print("✅ [DEBUG] 기존 데이터 정리 완료")
    }

    private func getFirstCourse(for transportation: TourCourse.TransportationType) -> TourCourse {
        switch transportation {
        case .train:
            return RecommendedCourses.trainCourses[0]
        case .bus:
            return RecommendedCourses.busCourses[0]
        case .car:
            return RecommendedCourses.carCourses[0]
        case .other:
            return RecommendedCourses.trainCourses[0]  // 기본값
        }
    }
}

// MARK: - 스토리 페이즈 뷰
struct StoryPhaseView: View {
    let text: String
    let phase: Int
    let totalPhases: Int
    let onNext: () -> Void

    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // 스토리 텍스트
            Text(text)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .opacity(opacity)

            Spacer()

            // 진행 표시
            HStack(spacing: 12) {
                ForEach(0..<totalPhases, id: \.self) { index in
                    Circle()
                        .fill(index <= phase ? Color.white : Color.white.opacity(0.3))
                        .frame(width: 10, height: 10)
                }
            }
            .padding(.bottom, 60)

            // 탭하여 계속
            Text("탭하여 계속")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.bottom, 40)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onNext()
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) {
                opacity = 1.0
            }
        }
    }
}

// MARK: - 플레이어 생성 뷰
struct PlayerCreationView: View {
    @Binding var playerName: String
    let onCreate: () -> Void

    @State private var selectedAvatar = "person.circle.fill"

    let avatarOptions = [
        "person.fill.questionmark",
        "magnifyingglass.circle.fill",
        "person.badge.shield.checkmark.fill",
        "eye.circle.fill",
        "binoculars.fill"
    ]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 타이틀
            VStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 60))
                    .foregroundStyle(.yellow)

                Text("탐정 신분증 발급")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text("사건 수사를 위한 탐정 정보를 입력하세요")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }

            // 아바타 선택
            VStack(spacing: 16) {
                Text("아바타 선택")
                    .font(.headline)
                    .foregroundStyle(.white)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(avatarOptions, id: \.self) { avatar in
                            Button {
                                selectedAvatar = avatar
                            } label: {
                                Image(systemName: avatar)
                                    .font(.system(size: 32))
                                    .foregroundStyle(.white)
                                    .frame(width: 60, height: 60)
                                    .background(
                                        Circle()
                                            .fill(selectedAvatar == avatar ? Color.white.opacity(0.3) : Color.white.opacity(0.1))
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(selectedAvatar == avatar ? Color.white : Color.clear, lineWidth: 3)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.horizontal, 20)

            // 닉네임 입력
            VStack(alignment: .leading, spacing: 12) {
                Text("탐정 코드명")
                    .font(.headline)
                    .foregroundStyle(.white)

                TextField("코드명을 입력하세요", text: $playerName)
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.white.opacity(0.2))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.white.opacity(0.5), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 30)

            // 시작 버튼
            Button {
                onCreate()
            } label: {
                HStack {
                    Image(systemName: "shield.checkered")
                    Text("다음 단계")
                        .fontWeight(.bold)
                }
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.white)
                .cornerRadius(16)
            }
            .padding(.horizontal, 30)
            .disabled(playerName.isEmpty)
            .opacity(playerName.isEmpty ? 0.5 : 1.0)

            Spacer()
        }
        .onTapGesture {
            // 키보드 숨기기
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

// MARK: - 교통수단 선택 뷰
struct TransportationSelectionView: View {
    @Binding var selectedTransportation: TourCourse.TransportationType?
    let onCreate: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // 타이틀
            VStack(spacing: 12) {
                Image(systemName: "map.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.yellow)

                Text("포항 도착 방법")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text("어떻게 포항에 오셨나요?\n시작 위치를 추천해드릴게요")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
            }

            // 교통수단 선택 카드
            VStack(spacing: 16) {
                TransportationCard(
                    transportation: .train,
                    startLocation: "포항역",
                    isSelected: selectedTransportation == .train
                ) {
                    withAnimation(.spring()) {
                        selectedTransportation = .train
                    }
                }

                TransportationCard(
                    transportation: .bus,
                    startLocation: "시외버스터미널",
                    isSelected: selectedTransportation == .bus
                ) {
                    withAnimation(.spring()) {
                        selectedTransportation = .bus
                    }
                }

                TransportationCard(
                    transportation: .car,
                    startLocation: "포항IC",
                    isSelected: selectedTransportation == .car
                ) {
                    withAnimation(.spring()) {
                        selectedTransportation = .car
                    }
                }

                TransportationCard(
                    transportation: .other,
                    startLocation: "기타 위치",
                    isSelected: selectedTransportation == .other
                ) {
                    withAnimation(.spring()) {
                        selectedTransportation = .other
                    }
                }
            }
            .padding(.horizontal, 30)

            // 시작 버튼
            Button {
                print("🔘 [DEBUG] '수사 시작하기' 버튼 눌림!")
                print("🔘 [DEBUG] 현재 선택된 교통수단: \(selectedTransportation?.rawValue ?? "없음")")
                onCreate()
                print("🔘 [DEBUG] onCreate() 호출 완료")
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("수사 시작하기")
                        .fontWeight(.bold)
                }
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.white)
                .cornerRadius(16)
            }
            .padding(.horizontal, 40)

            Spacer()
        }
    }
}

// MARK: - 교통수단 카드
struct TransportationCard: View {
    let transportation: TourCourse.TransportationType
    let startLocation: String
    let isSelected: Bool
    let onTap: () -> Void

    var transportationColor: Color {
        switch transportation {
        case .train: return .blue
        case .bus: return .green
        case .car: return .orange
        case .other: return .purple
        }
    }

    var transportationIcon: String {
        switch transportation {
        case .train: return "tram.fill"
        case .bus: return "bus.fill"
        case .car: return "car.fill"
        case .other: return "figure.walk"
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // 아이콘
                Image(systemName: transportationIcon)
                    .font(.system(size: 32))
                    .foregroundStyle(isSelected ? .white : transportationColor)
                    .frame(width: 50)

                // 정보
                VStack(alignment: .leading, spacing: 4) {
                    Text(transportation.rawValue)
                        .font(.headline)
                        .foregroundStyle(isSelected ? .white : .white.opacity(0.9))

                    Text("출발: \(startLocation)")
                        .font(.subheadline)
                        .foregroundStyle(isSelected ? .white.opacity(0.8) : .white.opacity(0.6))
                }

                Spacer()

                // 선택 표시
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.white)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? transportationColor : transportationColor.opacity(0.2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.white : transportationColor.opacity(0.5), lineWidth: isSelected ? 3 : 1)
            )
        }
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(), value: isSelected)
    }
}

// MARK: - 게임 루트 뷰 (인트로 + 메인)
struct GameRootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]
    @Query private var activeQuests: [ActiveQuest]

    @AppStorage("hasCompletedIntro") private var hasCompletedIntro = false

    var hasProfile: Bool {
        !profiles.isEmpty
    }

    var hasActiveQuest: Bool {
        guard let player = profiles.first else { return false }
        return activeQuests.first { $0.playerId == player.id && $0.questState != "completed" } != nil
    }

    var body: some View {
        Group {
            if hasActiveQuest {
                ActiveQuestView()
                    .onAppear {
                        print("📍 [DEBUG] GameRootView: 활성 퀘스트 있음 -> ActiveQuestView 표시")
                    }
            } else if hasProfile {
                // 프로필은 있지만 활성 퀘스트가 없는 경우 -> 자동으로 새 퀘스트 시작
                ActiveQuestView()
                    .onAppear {
                        print("📍 [DEBUG] GameRootView: 프로필만 있음 -> 자동으로 퀘스트 생성")
                        createAutoQuest()
                    }
            } else {
                // 프로필도 없는 경우 - 인트로로 돌아가기
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.orange)

                    Text("프로필을 찾을 수 없습니다")
                        .font(.headline)

                    Text("데이터 동기화 중...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ProgressView()
                        .padding()

                    // 수동 리셋 버튼 (디버깅용)
                    Button {
                        print("🔧 [DEBUG] 수동 리셋 버튼 클릭")
                        hasCompletedIntro = false
                    } label: {
                        Text("인트로로 돌아가기")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    }
                    .padding()
                }
                .onAppear {
                    print("⚠️ [DEBUG] GameRootView: 프로필 없음")
                    print("⚠️ [DEBUG] profiles.count: \(profiles.count)")
                    print("⚠️ [DEBUG] activeQuests.count: \(activeQuests.count)")

                    // 2초 후 자동으로 인트로로 돌아가기
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        print("⚠️ [DEBUG] 자동 리셋 실행")
                        hasCompletedIntro = false
                    }
                }
            }
        }
        .onAppear {
            print("📱 [DEBUG] GameRootView onAppear")
            print("📱 [DEBUG] profiles.count: \(profiles.count)")
            print("📱 [DEBUG] activeQuests.count: \(activeQuests.count)")
            if let player = profiles.first {
                print("📱 [DEBUG] 플레이어 ID: \(player.id)")
                print("📱 [DEBUG] 플레이어 닉네임: \(player.nickname)")
            }
        }
    }

    private func createAutoQuest() {
        guard let player = profiles.first else { return }

        print("🎯 [AUTO QUEST] 자동 퀘스트 생성 시작")

        // 플레이어의 선호 교통수단 확인
        let transportationType: TourCourse.TransportationType
        if let preferredTransportation = player.preferredTransportation,
           let type = TourCourse.TransportationType(rawValue: preferredTransportation) {
            transportationType = type
        } else {
            transportationType = .train  // 기본값
        }
        print("🎯 [AUTO QUEST] 선호 교통수단: \(transportationType.rawValue)")

        // 교통수단에 맞는 첫 번째 코스 선택
        let firstCourse = getFirstCourse(for: transportationType)
        print("🎯 [AUTO QUEST] 선택된 코스: \(firstCourse.name)")

        // ActiveQuest 생성
        let activeQuest = ActiveQuest(playerId: player.id, courseId: firstCourse.id.uuidString)
        modelContext.insert(activeQuest)

        do {
            try modelContext.save()
            print("✅ [AUTO QUEST] 퀘스트 자동 생성 완료")
        } catch {
            print("❌ [AUTO QUEST] 퀘스트 생성 실패: \(error)")
        }
    }

    private func getFirstCourse(for transportation: TourCourse.TransportationType) -> TourCourse {
        switch transportation {
        case .train:
            return RecommendedCourses.trainCourses[0]
        case .bus:
            return RecommendedCourses.busCourses[0]
        case .car:
            return RecommendedCourses.carCourses[0]
        case .other:
            return RecommendedCourses.trainCourses[0]  // 기본값
        }
    }
}

#Preview {
    GameRootView()
        .modelContainer(for: [PlayerProfile.self, Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self, ActiveQuest.self, RestaurantVisit.self], inMemory: true)
}
