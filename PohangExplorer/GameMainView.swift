import SwiftUI
import SwiftData

struct GameMainView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var scenarios: [Scenario]

    @State private var selectedTransportation: TourCourse.TransportationType? = nil
    @State private var showingMenu = false

    // 모든 코스 가져오기
    var allCourses: [TourCourse] {
        RecommendedCourses.trainCourses + RecommendedCourses.busCourses + RecommendedCourses.carCourses
    }

    // 필터링된 코스
    var filteredCourses: [TourCourse] {
        if let transportation = selectedTransportation {
            return allCourses.filter { $0.transportation == transportation }
        }
        return allCourses
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 배경 그라디언트
                LinearGradient(
                    colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // 헤더
                        VStack(spacing: 8) {
                            Text("포항 탐험")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundStyle(.primary)

                            Text("시나리오를 선택하고 현실 세계에서 미션을 완료하세요!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)

                        // 교통수단 필터
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                TransportFilterButton(
                                    title: "전체",
                                    icon: "map.fill",
                                    isSelected: selectedTransportation == nil
                                ) {
                                    selectedTransportation = nil
                                }

                                ForEach(TourCourse.TransportationType.allCases, id: \.self) { type in
                                    TransportFilterButton(
                                        title: type.rawValue,
                                        icon: type.icon,
                                        isSelected: selectedTransportation == type
                                    ) {
                                        selectedTransportation = type
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        // 시나리오 카드 목록
                        LazyVStack(spacing: 16) {
                            ForEach(filteredCourses) { course in
                                NavigationLink {
                                    ScenarioDetailView(course: course)
                                } label: {
                                    ScenarioCard(course: course, scenario: findScenario(for: course))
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
                        Image(systemName: "line.3.horizontal")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingMenu) {
                MenuView()
            }
        }
    }

    // 코스에 해당하는 시나리오 찾기
    private func findScenario(for course: TourCourse) -> Scenario? {
        scenarios.first { $0.courseId == course.id.uuidString }
    }
}

// MARK: - 교통수단 필터 버튼
struct TransportFilterButton: View {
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
                    .font(.system(size: 15, weight: .semibold))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(isSelected ? .blue : .gray.opacity(0.2))
            .foregroundStyle(isSelected ? .white : .primary)
            .cornerRadius(20)
        }
    }
}

// MARK: - 시나리오 카드
struct ScenarioCard: View {
    let course: TourCourse
    let scenario: Scenario?

    var totalPoints: Int {
        course.missions.reduce(0) { $0 + $1.points }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 상단 헤더
            HStack {
                Image(systemName: course.transportation.icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(transportationColor)
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(course.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(course.transportation.startingPoint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // 난이도 배지
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                    Text(course.difficulty.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(difficultyColor.opacity(0.2))
                .foregroundStyle(difficultyColor)
                .cornerRadius(8)
            }
            .padding()

            Divider()

            // 설명
            Text(course.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .padding(.horizontal)
                .padding(.top, 12)

            // 통계 정보
            HStack(spacing: 20) {
                ScenarioStatItem(icon: "mappin.circle.fill", label: "\(course.places.count)개 장소", color: .blue)
                ScenarioStatItem(icon: "flag.fill", label: "\(course.missions.count)개 미션", color: .orange)
                ScenarioStatItem(icon: "clock.fill", label: course.duration, color: .green)
            }
            .padding()

            // 진행 상태 (시작된 경우)
            if let scenario = scenario, scenario.isStarted {
                VStack(spacing: 8) {
                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("진행 중")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundStyle(.yellow)
                                Text("\(scenario.earnedPoints) / \(totalPoints) 포인트")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                            }
                        }

                        Spacer()

                        if scenario.isCompleted {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.green)
                                Text("완료")
                                    .fontWeight(.semibold)
                            }
                            .font(.subheadline)
                        } else {
                            Text("\(scenario.completedMissionIds.count)/\(course.missions.count) 미션")
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                        }
                    }
                    .padding(.horizontal)

                    // 진행률 바
                    ProgressView(value: scenario.progress)
                        .tint(.blue)
                        .padding(.horizontal)
                }
                .padding(.bottom)
            } else {
                // 시작 전
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.blue)

                    Text("시작하기")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        Text("\(totalPoints) 포인트")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .background(.blue.opacity(0.05))
            }
        }
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
    }

    var transportationColor: Color {
        switch course.transportation {
        case .train: return .blue
        case .bus: return .green
        case .car: return .orange
        case .other: return .purple
        }
    }

    var difficultyColor: Color {
        switch course.difficulty.color {
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        default: return .gray
        }
    }
}

// MARK: - 시나리오 통계 아이템
struct ScenarioStatItem: View {
    let icon: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 메뉴 뷰
struct MenuView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("탐험 도구") {
                    NavigationLink {
                        MapExploreView()
                    } label: {
                        Label("지도 탐험", systemImage: "map.fill")
                    }

                    NavigationLink {
                        PlaceListView()
                    } label: {
                        Label("장소 목록", systemImage: "list.bullet")
                    }

                    NavigationLink {
                        StampCollectionView()
                    } label: {
                        Label("스탬프 수집", systemImage: "seal.fill")
                    }

                    NavigationLink {
                        TourCourseView()
                    } label: {
                        Label("추천 코스", systemImage: "map.circle.fill")
                    }
                }
            }
            .navigationTitle("메뉴")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - 시나리오 상세 뷰
struct ScenarioDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var locationManager: StampTourLocationManager
    @Query private var scenarios: [Scenario]

    let course: TourCourse

    @State private var showingStartAlert = false
    @State private var showingMissionSheet = false
    @State private var selectedMission: Mission?

    var scenario: Scenario? {
        scenarios.first { $0.courseId == course.id.uuidString }
    }

    var totalPoints: Int {
        course.missions.reduce(0) { $0 + $1.points }
    }

    var currentMissionIndex: Int {
        scenario?.currentMissionIndex ?? 0
    }

    var currentMission: Mission? {
        guard currentMissionIndex < course.missions.count else { return nil }
        return course.missions[currentMissionIndex]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 헤더 카드
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: course.transportation.icon)
                            .font(.system(size: 40))
                            .foregroundStyle(.white)
                            .frame(width: 80, height: 80)
                            .background(transportationColor)
                            .cornerRadius(20)

                        VStack(alignment: .leading, spacing: 8) {
                            Text(course.name)
                                .font(.title2)
                                .fontWeight(.bold)

                            Text(course.transportation.startingPoint)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            HStack {
                                Label(course.duration, systemImage: "clock.fill")
                                    .font(.caption)
                                Label(course.totalDistance, systemImage: "map.fill")
                                    .font(.caption)
                            }
                            .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }

                    Text(course.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)

                // 진행 상태
                if let scenario = scenario {
                    ScenarioProgressCard(
                        scenario: scenario,
                        totalMissions: course.missions.count,
                        totalPoints: totalPoints
                    )
                } else {
                    // 시작 전 상태
                    VStack(spacing: 16) {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.blue)

                        Text("시나리오 시작하기")
                            .font(.title3)
                            .fontWeight(.bold)

                        Text("총 \(course.missions.count)개의 미션을 완료하고\n\(totalPoints) 포인트를 획득하세요!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button {
                            showingStartAlert = true
                        } label: {
                            Text("시작하기")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue)
                                .cornerRadius(16)
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                    .background(.blue.opacity(0.05))
                    .cornerRadius(20)
                }

                // 현재 미션 (진행 중인 경우)
                if let scenario = scenario, scenario.isStarted && !scenario.isCompleted,
                   let mission = currentMission {
                    CurrentMissionCard(
                        mission: mission,
                        scenario: scenario,
                        onTap: {
                            selectedMission = mission
                            showingMissionSheet = true
                        }
                    )
                }

                // 미션 목록
                VStack(alignment: .leading, spacing: 12) {
                    Text("미션 목록")
                        .font(.headline)

                    ForEach(Array(course.missions.enumerated()), id: \.offset) { index, mission in
                        MissionRow(
                            mission: mission,
                            index: index,
                            isCompleted: scenario?.completedMissionIds.contains(mission.id.uuidString) ?? false,
                            isCurrent: index == currentMissionIndex,
                            isLocked: index > currentMissionIndex
                        )
                        .onTapGesture {
                            if let scenario = scenario,
                               scenario.completedMissionIds.contains(mission.id.uuidString) ||
                               index == currentMissionIndex {
                                selectedMission = mission
                                showingMissionSheet = true
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("시나리오 시작", isPresented: $showingStartAlert) {
            Button("취소", role: .cancel) { }
            Button("시작") {
                startScenario()
            }
        } message: {
            Text("\(course.name) 시나리오를 시작하시겠습니까?")
        }
        .sheet(isPresented: $showingMissionSheet) {
            if let mission = selectedMission, let scenario = scenario {
                MissionExecutionView(
                    mission: mission,
                    scenario: scenario,
                    course: course
                )
            }
        }
    }

    var transportationColor: Color {
        switch course.transportation {
        case .train: return .blue
        case .bus: return .green
        case .car: return .orange
        case .other: return .purple
        }
    }

    private func startScenario() {
        let newScenario = Scenario(
            courseId: course.id.uuidString,
            name: course.name,
            storyDescription: course.description
        )
        newScenario.totalPoints = totalPoints
        newScenario.isStarted = true
        newScenario.startedAt = Date()

        modelContext.insert(newScenario)
        try? modelContext.save()
    }
}

// MARK: - 시나리오 진행 카드
struct ScenarioProgressCard: View {
    let scenario: Scenario
    let totalMissions: Int
    let totalPoints: Int

    var progress: Double {
        guard totalPoints > 0 else { return 0 }
        return Double(scenario.earnedPoints) / Double(totalPoints)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("진행 현황")
                        .font(.headline)

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("미션")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(scenario.completedMissionIds.count)/\(totalMissions)")
                                .font(.title3)
                                .fontWeight(.bold)
                        }

                        Divider()
                            .frame(height: 40)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("포인트")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(.yellow)
                                Text("\(scenario.earnedPoints)/\(totalPoints)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                }

                Spacer()

                if scenario.isCompleted {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.green)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(Int(progress * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                    Spacer()
                }

                ProgressView(value: progress)
                    .tint(.blue)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
}

// MARK: - 현재 미션 카드
struct CurrentMissionCard: View {
    let mission: Mission
    let scenario: Scenario
    let onTap: () -> Void

    var missionColor: Color {
        switch mission.type {
        case .stamp: return .orange
        case .photo: return .blue
        case .timeLimit: return .red
        case .message: return .green
        case .hidden: return .purple
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "target")
                        .font(.title2)
                        .foregroundStyle(.white)

                    Text("현재 미션")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Spacer()

                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }

                Divider()
                    .background(.white.opacity(0.3))

                HStack {
                    Image(systemName: mission.type.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(.white.opacity(0.2))
                        .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(mission.title)
                            .font(.headline)
                            .foregroundStyle(.white)

                        Text(mission.description)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                            .lineLimit(2)

                        HStack {
                            Label(mission.locationName, systemImage: "mappin.circle.fill")
                                .font(.caption)

                            Spacer()

                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                Text("\(mission.points)p")
                            }
                            .font(.caption)
                        }
                        .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [missionColor, missionColor.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(20)
            .shadow(color: missionColor.opacity(0.3), radius: 10, x: 0, y: 5)
        }
    }
}

// MARK: - 미션 행
struct MissionRow: View {
    let mission: Mission
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool
    let isLocked: Bool

    var missionColor: Color {
        switch mission.type.color {
        case "orange": return .orange
        case "blue": return .blue
        case "red": return .red
        case "green": return .green
        case "purple": return .purple
        default: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isCompleted ? .green : isCurrent ? missionColor : .gray.opacity(0.3))
                    .frame(width: 40, height: 40)

                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                } else if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.white)
                        .font(.caption)
                } else {
                    Text("\(index + 1)")
                        .foregroundStyle(.white)
                        .fontWeight(.bold)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(mission.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    if isCurrent && !isCompleted {
                        Text("진행 중")
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.blue)
                            .foregroundStyle(.white)
                            .cornerRadius(8)
                    }
                }

                Text(mission.locationName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Image(systemName: mission.type.icon)
                    .foregroundStyle(missionColor)

                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                    Text("\(mission.points)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(isCompleted ? .green.opacity(0.05) : isCurrent ? missionColor.opacity(0.05) : .gray.opacity(0.05))
        .cornerRadius(12)
        .opacity(isLocked ? 0.5 : 1.0)
    }
}

// MARK: - 미션 수행 뷰 (기본)
struct MissionExecutionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let mission: Mission
    let scenario: Scenario
    let course: TourCourse

    @State private var proofText = ""
    @State private var showingSuccess = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 미션 헤더
                    VStack(spacing: 16) {
                        Image(systemName: mission.type.icon)
                            .font(.system(size: 60))
                            .foregroundStyle(missionColor)

                        Text(mission.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text(mission.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()

                    // 미션 정보
                    VStack(spacing: 16) {
                        InfoRow(icon: "mappin.circle.fill", title: "위치", value: mission.locationName)
                        InfoRow(icon: "doc.text.fill", title: "증거물", value: mission.requiredProof)
                        if let timeLimit = mission.timeLimit {
                            InfoRow(icon: "clock.fill", title: "제한시간", value: "\(timeLimit)분")
                        }
                        InfoRow(icon: "star.fill", title: "포인트", value: "\(mission.points)")
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)

                    // 미션 타입별 UI
                    switch mission.type {
                    case .message:
                        VStack(alignment: .leading, spacing: 12) {
                            Text("메시지 작성")
                                .font(.headline)

                            TextEditor(text: $proofText)
                                .frame(height: 150)
                                .padding(8)
                                .background(.gray.opacity(0.1))
                                .cornerRadius(12)
                        }
                        .padding()

                    case .photo:
                        Button {
                            // 사진 촬영 기능 (추후 구현)
                        } label: {
                            Label("사진 촬영", systemImage: "camera.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue)
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                        }
                        .padding()

                    default:
                        EmptyView()
                    }

                    // 완료 버튼
                    Button {
                        completeMission()
                    } label: {
                        Text("미션 완료")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(missionColor)
                            .cornerRadius(16)
                    }
                    .padding()
                }
            }
            .navigationTitle("미션 수행")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
            .alert("미션 완료!", isPresented: $showingSuccess) {
                Button("확인") {
                    dismiss()
                }
            } message: {
                Text("\(mission.points) 포인트를 획득했습니다!")
            }
        }
    }

    var missionColor: Color {
        switch mission.type.color {
        case "orange": return .orange
        case "blue": return .blue
        case "red": return .red
        case "green": return .green
        case "purple": return .purple
        default: return .gray
        }
    }

    private func completeMission() {
        // 미션 완료 처리
        scenario.completedMissionIds.append(mission.id.uuidString)
        scenario.earnedPoints += mission.points
        scenario.currentMissionIndex += 1

        // 모든 미션 완료 확인
        if scenario.currentMissionIndex >= course.missions.count {
            scenario.isCompleted = true
            scenario.completedAt = Date()
        }

        // 미션 완료 기록
        let completion = MissionCompletion(
            missionId: mission.id.uuidString,
            scenarioId: scenario.id,
            points: mission.points
        )
        modelContext.insert(completion)

        try? modelContext.save()
        showingSuccess = true
    }
}

// MARK: - 정보 행
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    GameMainView()
        .modelContainer(for: [Place.self, Visit.self, District.self, Scenario.self, MissionCompletion.self, Achievement.self], inMemory: true)
}
