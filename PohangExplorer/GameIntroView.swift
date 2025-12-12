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

    // MARK: - 리소스 관리
    var currentEnergy: Int  // 현재 체력
    var maxEnergy: Int      // 최대 체력
    var remainingTime: Int  // 남은 시간 (분)
    var initialTime: Int    // 초기 제한 시간 (분)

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

        // 초기 리소스 설정
        self.maxEnergy = 100
        self.currentEnergy = 100
        self.initialTime = 480  // 8시간
        self.remainingTime = 480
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

    // MARK: - 리소스 관리 메서드
    func consumeEnergy(_ amount: Int) {
        currentEnergy = max(0, currentEnergy - amount)
    }

    func recoverEnergy(_ amount: Int) {
        currentEnergy = min(maxEnergy, currentEnergy + amount)
    }

    func consumeTime(_ minutes: Int) {
        remainingTime = max(0, remainingTime - minutes)
    }

    func addTime(_ minutes: Int) {
        remainingTime = min(initialTime, remainingTime + minutes)
    }

    var energyPercentage: Double {
        guard maxEnergy > 0 else { return 0 }
        return Double(currentEnergy) / Double(maxEnergy)
    }

    var timePercentage: Double {
        guard initialTime > 0 else { return 0 }
        return Double(remainingTime) / Double(initialTime)
    }

    var isLowEnergy: Bool {
        currentEnergy < 30
    }

    var isLowTime: Bool {
        remainingTime < 60
    }

    var isGameOver: Bool {
        currentEnergy <= 0 || remainingTime <= 0
    }
}

// MARK: - 게임 인트로 뷰
struct GameIntroView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]

    @State private var showingStory = true
    @State private var storyPhase = 0
    @State private var showingNameInput = false
    @State private var showingTransportationSelection = false
    @State private var playerName = ""
    @State private var selectedTransportation: TourCourse.TransportationType?
    @State private var isComplete = false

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
        print("🔍 [DEBUG] createPlayer() 시작")

        // 기존 데이터 정리 (버그 수정)
        clearOldData()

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
            print("✅ [DEBUG] modelContext.save() 성공")
        } catch {
            print("❌ [DEBUG] modelContext.save() 실패: \(error)")
        }

        print("🔍 [DEBUG] isComplete를 true로 설정")
        withAnimation {
            isComplete = true
        }
        print("🔍 [DEBUG] createPlayer() 완료")
    }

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

    var hasProfile: Bool {
        !profiles.isEmpty
    }

    var hasActiveQuest: Bool {
        guard let player = profiles.first else { return false }
        return activeQuests.first { $0.playerId == player.id && $0.questState != "completed" } != nil
    }

    var body: some View {
        Group {
            if !hasProfile {
                GameIntroView()
                    .onAppear {
                        print("📍 [DEBUG] GameRootView: 프로필 없음 -> GameIntroView 표시")
                    }
            } else if hasActiveQuest {
                ActiveQuestView()
                    .onAppear {
                        print("📍 [DEBUG] GameRootView: 활성 퀘스트 있음 -> ActiveQuestView 표시")
                    }
            } else {
                EnhancedGameMainView()
                    .onAppear {
                        print("📍 [DEBUG] GameRootView: 프로필만 있음 -> EnhancedGameMainView 표시")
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
}

#Preview {
    GameRootView()
        .modelContainer(for: [PlayerProfile.self, Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self, ActiveQuest.self, RestaurantVisit.self], inMemory: true)
}
