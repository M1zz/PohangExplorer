import SwiftUI
import SwiftData

struct EnhancedGameMainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]
    @Query private var scenarios: [Scenario]

    @State private var selectedTransportation: TourCourse.TransportationType? = nil
    @State private var showingMenu = false
    @State private var showingProfile = false

    var player: PlayerProfile? {
        profiles.first
    }

    var allCourses: [TourCourse] {
        RecommendedCourses.trainCourses + RecommendedCourses.busCourses + RecommendedCourses.carCourses
    }

    var filteredCourses: [TourCourse] {
        var courses = allCourses

        // 교통수단 필터
        if let transportation = selectedTransportation {
            courses = courses.filter { $0.transportation == transportation }
        }

        return courses
    }

    // 완료된 시나리오 수
    var completedCount: Int {
        scenarios.filter { $0.isCompleted }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 배경
                BackgroundGradient()

                ScrollView {
                    VStack(spacing: 20) {
                        // 플레이어 상태 바
                        if let player = player {
                            PlayerStatusBar(player: player, completedCount: completedCount, totalCount: allCourses.count)
                                .onTapGesture {
                                    showingProfile = true
                                }
                        }

                        // 게임 타이틀
                        GameTitleHeader(completedCount: completedCount, totalCount: allCourses.count)

                        // 퀘스트 필터 (교통수단)
                        QuestFilterBar(selectedTransportation: $selectedTransportation)

                        // 시나리오/퀘스트 목록
                        LazyVStack(spacing: 16) {
                            ForEach(filteredCourses) { course in
                                NavigationLink {
                                    ScenarioDetailView(course: course)
                                } label: {
                                    EnhancedScenarioCard(
                                        course: course,
                                        scenario: findScenario(for: course)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingMenu = true
                    } label: {
                        Image(systemName: "line.3.horizontal.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                }
            }
            .sheet(isPresented: $showingMenu) {
                MenuView()
            }
            .sheet(isPresented: $showingProfile) {
                if let player = player {
                    PlayerProfileView(player: player)
                }
            }
        }
    }

    private func findScenario(for course: TourCourse) -> Scenario? {
        scenarios.first { $0.courseId == course.id.uuidString }
    }
}

// MARK: - 배경 그라디언트
struct BackgroundGradient: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.1, green: 0.2, blue: 0.45),
                Color(red: 0.2, green: 0.3, blue: 0.5),
                Color(red: 0.3, green: 0.2, blue: 0.4)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - 플레이어 상태 바
struct PlayerStatusBar: View {
    let player: PlayerProfile
    let completedCount: Int
    let totalCount: Int

    var body: some View {
        HStack(spacing: 16) {
            // 아바타
            Image(systemName: player.avatarIcon)
                .font(.system(size: 40))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    Circle()
                        .stroke(.white, lineWidth: 3)
                )

            // 플레이어 정보
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(player.nickname)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text("Lv.\(player.level)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.2))
                        )
                }

                // 경험치 바
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("EXP")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.8))

                        Spacer()

                        Text("\(player.totalExp) / \(player.expToNextLevel)")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.2))
                                .frame(height: 6)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * player.currentLevelProgress, height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }

            Spacer()

            // 완료 현황
            VStack(spacing: 4) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)

                Text("\(completedCount)/\(totalCount)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

// MARK: - 게임 타이틀 헤더
struct GameTitleHeader: View {
    let completedCount: Int
    let totalCount: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "map.fill")
                    .font(.title2)
                Text("포항 탐험")
                    .font(.system(size: 32, weight: .bold))
            }
            .foregroundStyle(.white)

            Text("숨겨진 미션을 완료하고 진정한 마스터가 되어라!")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }
}

// MARK: - 퀘스트 필터 바
struct QuestFilterBar: View {
    @Binding var selectedTransportation: TourCourse.TransportationType?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                QuestFilterButton(
                    title: "전체 퀘스트",
                    icon: "list.bullet.circle.fill",
                    isSelected: selectedTransportation == nil
                ) {
                    selectedTransportation = nil
                }

                ForEach(TourCourse.TransportationType.allCases, id: \.self) { type in
                    QuestFilterButton(
                        title: "\(type.rawValue) 루트",
                        icon: type.icon,
                        isSelected: selectedTransportation == type
                    ) {
                        selectedTransportation = type
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - 퀘스트 필터 버튼
struct QuestFilterButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))

                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ?
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        ) :
                        LinearGradient(
                            colors: [.white.opacity(0.2), .white.opacity(0.1)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? .white.opacity(0.5) : .clear, lineWidth: 1)
            )
            .foregroundStyle(.white)
        }
    }
}

// MARK: - 강화된 시나리오 카드
struct EnhancedScenarioCard: View {
    let course: TourCourse
    let scenario: Scenario?

    var totalPoints: Int {
        course.missions.reduce(0) { $0 + $1.points }
    }

    var isCompleted: Bool {
        scenario?.isCompleted ?? false
    }

    var isInProgress: Bool {
        scenario?.isStarted ?? false && !isCompleted
    }

    var difficultyStars: Int {
        switch course.difficulty {
        case .easy: return 1
        case .moderate: return 2
        case .hard: return 3
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 상태 배지
            if isCompleted || isInProgress {
                HStack {
                    Spacer()
                    HStack(spacing: 6) {
                        Image(systemName: isCompleted ? "checkmark.seal.fill" : "clock.fill")
                        Text(isCompleted ? "완료" : "진행 중")
                            .font(.caption)
                            .fontWeight(.bold)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(isCompleted ? .green : .orange)
                    )
                    .padding([.top, .trailing], 12)
                }
            }

            VStack(alignment: .leading, spacing: 16) {
                // 헤더
                HStack(spacing: 16) {
                    // 아이콘
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [transportationColor, transportationColor.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)

                        Image(systemName: course.transportation.icon)
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    .shadow(color: transportationColor.opacity(0.3), radius: 8, x: 0, y: 4)

                    VStack(alignment: .leading, spacing: 6) {
                        // 난이도 표시
                        HStack(spacing: 2) {
                            ForEach(0..<3) { index in
                                Image(systemName: index < difficultyStars ? "star.fill" : "star")
                                    .font(.caption2)
                                    .foregroundStyle(index < difficultyStars ? .yellow : .gray.opacity(0.3))
                            }

                            Text(course.difficulty.rawValue)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .padding(.leading, 4)
                        }

                        Text(course.name)
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Text(course.transportation.startingPoint)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                // 설명
                Text(course.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Divider()

                // 정보
                HStack(spacing: 16) {
                    InfoChip(icon: "flag.fill", text: "\(course.missions.count)", color: .orange)
                    InfoChip(icon: "mappin.circle.fill", text: "\(course.places.count)", color: .blue)
                    InfoChip(icon: "clock.fill", text: course.duration, color: .green)

                    Spacer()

                    // 포인트
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        Text("\(totalPoints)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.orange.opacity(0.1))
                    )
                }

                // 진행률 (진행 중인 경우)
                if let scenario = scenario, scenario.isStarted {
                    VStack(spacing: 6) {
                        HStack {
                            Text("진행률")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text("\(Int(scenario.progress * 100))%")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.blue)
                        }

                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(.gray.opacity(0.2))
                                    .frame(height: 6)

                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue, .purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geometry.size.width * scenario.progress, height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(.top, 8)
                }
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isInProgress ? .blue : .white.opacity(0.2), lineWidth: isInProgress ? 2 : 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }

    var transportationColor: Color {
        switch course.transportation {
        case .train: return .blue
        case .bus: return .green
        case .car: return .orange
        case .other: return .purple
        }
    }
}

// MARK: - 정보 칩
struct InfoChip: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)

            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 플레이어 프로필 뷰
struct PlayerProfileView: View {
    @Environment(\.dismiss) private var dismiss
    let player: PlayerProfile

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()

                ScrollView {
                    VStack(spacing: 24) {
                        // 아바타
                        VStack(spacing: 16) {
                            Image(systemName: player.avatarIcon)
                                .font(.system(size: 80))
                                .foregroundStyle(.white)
                                .frame(width: 140, height: 140)
                                .background(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [.blue, .purple],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .overlay(
                                    Circle()
                                        .stroke(.white, lineWidth: 4)
                                )

                            VStack(spacing: 8) {
                                Text(player.nickname)
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)

                                Text(player.title)
                                    .font(.subheadline)
                                    .foregroundStyle(.yellow)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(.white.opacity(0.2))
                                    )

                                Text("Level \(player.level)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            }
                        }
                        .padding(.top, 20)

                        // 통계
                        VStack(spacing: 16) {
                            ProfileStatRow(icon: "star.fill", label: "총 포인트", value: "\(player.totalPoints)", color: .yellow)
                            ProfileStatRow(icon: "checkmark.seal.fill", label: "완료한 시나리오", value: "\(player.completedScenarios)", color: .green)
                            ProfileStatRow(icon: "location.fill", label: "이동 거리", value: String(format: "%.1fkm", player.totalDistance), color: .blue)
                            ProfileStatRow(icon: "calendar", label: "시작일", value: player.createdAt.formatted(date: .abbreviated, time: .omitted), color: .orange)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                        )
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("프로필")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
    }
}

// MARK: - 프로필 통계 행
struct ProfileStatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 40)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.primary)

            Spacer()

            Text(value)
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

#Preview {
    EnhancedGameMainView()
        .modelContainer(for: [PlayerProfile.self, Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self], inMemory: true)
}
