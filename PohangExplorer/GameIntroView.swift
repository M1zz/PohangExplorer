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
}

// MARK: - 게임 인트로 뷰
struct GameIntroView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]

    @State private var showingStory = true
    @State private var storyPhase = 0
    @State private var showingNameInput = false
    @State private var playerName = ""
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
                    createPlayer()
                }
            }
        }
    }

    private func createPlayer() {
        let profile = PlayerProfile(nickname: playerName.isEmpty ? "Detective" : playerName)
        modelContext.insert(profile)
        try? modelContext.save()

        withAnimation {
            isComplete = true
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

                HStack(spacing: 20) {
                    ForEach(avatarOptions, id: \.self) { avatar in
                        Button {
                            selectedAvatar = avatar
                        } label: {
                            Image(systemName: avatar)
                                .font(.system(size: 40))
                                .foregroundStyle(.white)
                                .frame(width: 70, height: 70)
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
            }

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
            .padding(.horizontal, 40)

            // 시작 버튼
            Button {
                onCreate()
            } label: {
                HStack {
                    Image(systemName: "shield.checkered")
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
            .disabled(playerName.isEmpty)
            .opacity(playerName.isEmpty ? 0.5 : 1.0)

            Spacer()
        }
    }
}

// MARK: - 게임 루트 뷰 (인트로 + 메인)
struct GameRootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]

    var hasProfile: Bool {
        !profiles.isEmpty
    }

    var body: some View {
        Group {
            if hasProfile {
                EnhancedGameMainView()
            } else {
                GameIntroView()
            }
        }
    }
}

#Preview {
    GameRootView()
        .modelContainer(for: [PlayerProfile.self, Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self], inMemory: true)
}
