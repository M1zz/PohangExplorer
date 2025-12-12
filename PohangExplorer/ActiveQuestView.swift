import SwiftUI
import SwiftData
import PhotosUI
import UserNotifications
import UIKit

// MARK: - 카메라 컨트롤러
struct CameraPickerView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Binding var isPresented: Bool

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPickerView

        init(_ parent: CameraPickerView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
                print("📸 [CAMERA] 사진 촬영 완료")
            }
            parent.isPresented = false
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            print("📸 [CAMERA] 촬영 취소")
            parent.isPresented = false
        }
    }
}

// MARK: - 알림 관리자
class QuestNotificationManager {
    static let shared = QuestNotificationManager()

    private init() {}

    // 알림 권한 요청
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("📢 [NOTIFICATION] 알림 권한 허용됨")
            } else if let error = error {
                print("❌ [NOTIFICATION] 알림 권한 오류: \(error.localizedDescription)")
            } else {
                print("⚠️ [NOTIFICATION] 알림 권한 거부됨")
            }
        }
    }

    // 미션 종료 알림 스케줄링
    func scheduleMissionEndNotification(missionName: String, endTime: Date) -> String {
        let content = UNMutableNotificationContent()
        content.title = "⏰ 미션 시간 종료!"
        content.body = "'\(missionName)' 미션의 제한 시간이 종료되었습니다!"
        content.sound = .default
        content.badge = 1

        // 시간 기반 트리거
        let timeInterval = endTime.timeIntervalSince(Date())
        guard timeInterval > 0 else {
            print("⚠️ [NOTIFICATION] 종료 시간이 이미 지났습니다")
            return ""
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)

        // 고유 식별자 생성
        let identifier = "mission_end_\(UUID().uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ [NOTIFICATION] 알림 스케줄링 실패: \(error.localizedDescription)")
            } else {
                print("✅ [NOTIFICATION] 알림 스케줄링 성공: \(missionName)")
                print("📅 [NOTIFICATION] 종료 시간: \(endTime)")
            }
        }

        return identifier
    }

    // 미션 경고 알림 스케줄링 (종료 2분 전)
    func scheduleMissionWarningNotification(missionName: String, warningTime: Date) {
        let content = UNMutableNotificationContent()
        content.title = "⚠️ 미션 시간 경고"
        content.body = "'\(missionName)' 미션이 곧 종료됩니다! 서둘러주세요!"
        content.sound = .default

        let timeInterval = warningTime.timeIntervalSince(Date())
        guard timeInterval > 0 else { return }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
        let identifier = "mission_warning_\(UUID().uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("❌ [NOTIFICATION] 경고 알림 스케줄링 실패: \(error.localizedDescription)")
            } else {
                print("✅ [NOTIFICATION] 경고 알림 스케줄링 성공")
            }
        }
    }

    // 알림 취소
    func cancelNotification(identifier: String) {
        guard !identifier.isEmpty else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        print("🗑️ [NOTIFICATION] 알림 취소: \(identifier)")
    }

    // 모든 알림 취소
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("🗑️ [NOTIFICATION] 모든 알림 취소")
    }

    // 예정된 알림 확인 (디버깅용)
    func checkPendingNotifications() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("📋 [NOTIFICATION] 예정된 알림 개수: \(requests.count)")
            for request in requests {
                print("  - \(request.identifier): \(request.content.title)")
            }
        }
    }
}

// MARK: - 활성 퀘스트 뷰 (선형 진행)
struct ActiveQuestView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]
    @Query private var activeQuests: [ActiveQuest]

    @State private var currentCourse: TourCourse?
    @State private var currentMission: Mission?
    @State private var currentDialogues: [DialogueMessage] = []
    @State private var currentDialogueIndex: Int = 0
    @State private var showingMissionView = false
    @State private var showingLowEnergyAlert = false
    @State private var showingLowTimeAlert = false
    @State private var showingGameOver = false

    var player: PlayerProfile? {
        profiles.first
    }

    var activeQuest: ActiveQuest? {
        guard let player = player else { return nil }
        return activeQuests.first { $0.playerId == player.id }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 배경
                LinearGradient(
                    colors: [.black, .blue.opacity(0.4), .purple.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if let quest = activeQuest, let course = currentCourse, let player = player {
                    VStack(spacing: 0) {
                        // 리소스 상태바
                        ResourceStatusBar(player: player)
                            .padding(.horizontal)
                            .padding(.top, 8)

                        // 상단 진행 상태
                        QuestProgressHeader(
                            courseName: course.name,
                            currentMission: quest.currentMissionIndex + 1,
                            totalMissions: course.missions.count
                        )
                        .padding()

                        // 메인 컨텐츠
                        if quest.isShowingDialogue {
                            DialogueView(
                                dialogues: currentDialogues,
                                currentIndex: currentDialogueIndex,
                                onNext: handleDialogueNext,
                                onComplete: handleDialogueComplete
                            )
                        } else {
                            MissionActiveView(
                                mission: currentMission!,
                                course: course,
                                quest: quest,
                                onComplete: handleMissionComplete
                            )
                        }
                    }
                } else {
                    // 퀘스트 로딩 또는 없음
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)

                        Text("퀘스트 준비 중...")
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadQuestData()
            }
            .onChange(of: player?.currentEnergy ?? 0) { oldValue, newValue in
                checkResourceWarnings()
            }
            .onChange(of: player?.remainingTime ?? 0) { oldValue, newValue in
                checkResourceWarnings()
            }
            .alert("⚠️ 체력 부족!", isPresented: $showingLowEnergyAlert) {
                Button("휴게소 찾기", role: .none) {
                    // 휴게소로 이동
                }
                Button("계속 진행", role: .cancel) {}
            } message: {
                Text("체력이 부족합니다! 근처 휴게소에서 체력을 회복하세요.")
            }
            .alert("⏰ 시간 부족!", isPresented: $showingLowTimeAlert) {
                Button("카페 찾기", role: .none) {
                    // 카페로 이동
                }
                Button("계속 진행", role: .cancel) {}
            } message: {
                Text("시간이 얼마 남지 않았습니다! 카페에서 휴식하세요.")
            }
            .fullScreenCover(isPresented: $showingGameOver) {
                GameOverView(player: player)
            }
        }
    }

    private func checkResourceWarnings() {
        guard let player = player else { return }

        if player.isGameOver {
            showingGameOver = true
            return
        }

        if player.isLowEnergy && !showingLowEnergyAlert {
            showingLowEnergyAlert = true
        }

        if player.isLowTime && !showingLowTimeAlert {
            showingLowTimeAlert = true
        }
    }

    private func loadQuestData() {
        print("🔄 [QUEST] loadQuestData() 시작")

        guard let quest = activeQuest else {
            print("❌ [QUEST] activeQuest가 nil입니다")
            return
        }

        print("✅ [QUEST] activeQuest 발견: courseId=\(quest.courseId), state=\(quest.questState)")

        // 코스 찾기
        let allCourses = RecommendedCourses.trainCourses + RecommendedCourses.busCourses + RecommendedCourses.carCourses
        print("🔍 [QUEST] 전체 코스 개수: \(allCourses.count)")

        currentCourse = allCourses.first { $0.id.uuidString == quest.courseId }

        guard let course = currentCourse else {
            print("❌ [QUEST] 코스를 찾을 수 없습니다. courseId=\(quest.courseId)")
            print("🔍 [QUEST] 사용 가능한 코스 ID들:")
            for c in allCourses {
                print("  - \(c.id.uuidString): \(c.name)")
            }
            return
        }

        print("✅ [QUEST] 코스 발견: \(course.name)")

        // 현재 미션 설정
        if quest.currentMissionIndex < course.missions.count {
            currentMission = course.missions[quest.currentMissionIndex]
            print("✅ [QUEST] 미션 설정: \(currentMission!.title)")
        } else {
            print("❌ [QUEST] 미션 인덱스 범위 초과: \(quest.currentMissionIndex)/\(course.missions.count)")
        }

        // 상태에 따라 대화 로드
        updateDialogues()
        print("✅ [QUEST] loadQuestData() 완료")
    }

    private func updateDialogues() {
        guard let quest = activeQuest, let course = currentCourse else { return }

        if quest.questState == "dialogue_intro" {
            // 첫 퀘스트 인트로 대화
            if quest.currentMissionIndex == 0 {
                let dialogue = QuestDialogues.getStartingDialogues(
                    transportation: course.transportation,
                    courseName: course.name
                )
                currentDialogues = dialogue.introDialogues
                currentDialogueIndex = 0

                // 대화 시작과 동시에 타이머 시작 (제한 시간이 있는 경우)
                if let mission = currentMission, let timeLimit = mission.timeLimit, quest.missionEndTime == nil {
                    print("⏰ [TIMER] 대화 시작과 동시에 타이머 자동 시작")
                    quest.startMissionTimer(timeLimitMinutes: timeLimit)

                    // Local Notification 스케줄링
                    if let endTime = quest.missionEndTime {
                        let notificationId = QuestNotificationManager.shared.scheduleMissionEndNotification(
                            missionName: mission.title,
                            endTime: endTime
                        )
                        quest.notificationIdentifier = notificationId

                        // 경고 알림 (종료 2분 전)
                        if timeLimit > 2 {
                            let warningTime = Calendar.current.date(byAdding: .minute, value: -2, to: endTime)!
                            QuestNotificationManager.shared.scheduleMissionWarningNotification(
                                missionName: mission.title,
                                warningTime: warningTime
                            )
                        }
                    }
                }
            }
        } else if quest.questState == "dialogue_success" {
            // 성공 대화
            if quest.currentMissionIndex == 0 {
                let dialogue = QuestDialogues.getStartingDialogues(
                    transportation: course.transportation,
                    courseName: course.name
                )
                currentDialogues = dialogue.successDialogues
            } else if let mission = currentMission {
                let nextLocation = quest.currentMissionIndex + 1 < course.missions.count
                    ? course.missions[quest.currentMissionIndex + 1].locationName
                    : nil
                let dialogue = QuestDialogues.getMissionDialogue(
                    missionType: mission.type,
                    isSuccess: true,
                    nextLocation: nextLocation
                )
                currentDialogues = dialogue.successDialogues
            }
            currentDialogueIndex = 0
        }
    }

    private func handleDialogueNext() {
        currentDialogueIndex += 1
    }

    private func handleDialogueComplete() {
        guard let quest = activeQuest else { return }

        if quest.questState == "dialogue_intro" {
            // 인트로 끝 -> 미션 시작
            quest.questState = "in_progress"

            // 미션 타이머 자동 시작
            if let mission = currentMission, let timeLimit = mission.timeLimit {
                print("🎯 [QUEST] 미션 시작: \(mission.title)")
                quest.startMissionTimer(timeLimitMinutes: timeLimit)

                // Local Notification 스케줄링
                if let endTime = quest.missionEndTime {
                    let notificationId = QuestNotificationManager.shared.scheduleMissionEndNotification(
                        missionName: mission.title,
                        endTime: endTime
                    )
                    quest.notificationIdentifier = notificationId

                    // 경고 알림 (종료 2분 전)
                    if timeLimit > 2 {
                        let warningTime = Calendar.current.date(byAdding: .minute, value: -2, to: endTime)!
                        QuestNotificationManager.shared.scheduleMissionWarningNotification(
                            missionName: mission.title,
                            warningTime: warningTime
                        )
                    }
                }
            }

            try? modelContext.save()
        } else if quest.questState == "dialogue_success" {
            // 성공 대화 끝 -> 다음 미션으로

            // 현재 미션의 알림 취소
            if let notificationId = quest.notificationIdentifier {
                QuestNotificationManager.shared.cancelNotification(identifier: notificationId)
            }
            quest.clearMissionTimer()

            moveToNextMission()
        }
    }

    private func handleMissionComplete(success: Bool) {
        guard let quest = activeQuest, let player = player, let mission = currentMission else { return }

        if success {
            // 리소스 소모
            let energyCost = getEnergyCost(for: mission.type)
            let timeCost = getTimeCost(for: mission.type)

            player.consumeEnergy(energyCost)
            player.consumeTime(timeCost)

            // 게임 오버 체크
            if player.isGameOver {
                quest.questState = "game_over"
                try? modelContext.save()
                return
            }

            quest.questState = "dialogue_success"
            updateDialogues()
            try? modelContext.save()
        } else {
            // 실패 시 다시 시도 (소량의 리소스 소모)
            player.consumeEnergy(5)
            player.consumeTime(5)
            quest.questState = "in_progress"
            try? modelContext.save()
        }
    }

    private func getEnergyCost(for type: MissionType) -> Int {
        switch type {
        case .stamp: return 15
        case .photo: return 10
        case .timeLimit: return 25
        case .message: return 12
        case .hidden: return 20
        }
    }

    private func getTimeCost(for type: MissionType) -> Int {
        switch type {
        case .stamp: return 10
        case .photo: return 5
        case .timeLimit: return 15
        case .message: return 8
        case .hidden: return 12
        }
    }

    private func moveToNextMission() {
        guard let quest = activeQuest, let course = currentCourse else { return }

        quest.currentMissionIndex += 1

        if quest.currentMissionIndex < course.missions.count {
            // 다음 미션으로
            currentMission = course.missions[quest.currentMissionIndex]
            quest.questState = "in_progress"
            try? modelContext.save()
        } else {
            // 모든 미션 완료
            quest.questState = "completed"
            try? modelContext.save()
            // TODO: 완료 화면으로 이동
        }
    }
}

// MARK: - 퀘스트 진행 상태 헤더
struct QuestProgressHeader: View {
    let courseName: String
    let currentMission: Int
    let totalMissions: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "scope")
                    .font(.title2)
                Text(courseName)
                    .font(.headline)
            }
            .foregroundStyle(.white)

            // 진행 바
            HStack(spacing: 12) {
                ForEach(1...totalMissions, id: \.self) { index in
                    Circle()
                        .fill(index <= currentMission ? Color.yellow : Color.white.opacity(0.3))
                        .frame(width: 10, height: 10)
                }
            }

            Text("미션 \(currentMission) / \(totalMissions)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
}

// MARK: - 대화 뷰
struct DialogueView: View {
    let dialogues: [DialogueMessage]
    let currentIndex: Int
    let onNext: () -> Void
    let onComplete: () -> Void

    var currentDialogue: DialogueMessage? {
        guard currentIndex < dialogues.count else { return nil }
        return dialogues[currentIndex]
    }

    var isLastDialogue: Bool {
        currentIndex >= dialogues.count - 1
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            if let dialogue = currentDialogue {
                VStack(spacing: 20) {
                    // 화자 아이콘
                    Image(systemName: dialogue.speakerIcon)
                        .font(.system(size: 60))
                        .foregroundStyle(.yellow)

                    // 화자 이름
                    Text(dialogue.speaker)
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.8))

                    // 대화 내용
                    Text(dialogue.text)
                        .font(.title3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .transition(.opacity.combined(with: .scale))
            }

            Spacer()

            // 진행 버튼
            Button {
                withAnimation {
                    if isLastDialogue {
                        onComplete()
                    } else {
                        onNext()
                    }
                }
            } label: {
                HStack {
                    Text(isLastDialogue ? "미션 시작" : "다음")
                        .fontWeight(.bold)
                    Image(systemName: "arrow.right")
                }
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.white)
                .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - 미션 활성화 뷰
struct MissionActiveView: View {
    let mission: Mission
    let course: TourCourse
    let quest: ActiveQuest
    let onComplete: (Bool) -> Void

    @State private var photoTaken = false
    @State private var isNearLocation = false
    @State private var showingRestaurantList = false
    @State private var showingCamera = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var remainingSeconds: Int = 0
    @State private var timerColor: Color = .white

    // 타이머 업데이트용
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                Spacer(minLength: 20)

                // 타이머 표시 (시간 제한이 있는 경우)
                if let timeLimit = mission.timeLimit, quest.missionEndTime != nil {
                    MissionTimerView(
                        remainingSeconds: remainingSeconds,
                        totalMinutes: timeLimit,
                        color: timerColor
                    )
                }

                // 미션 타입 아이콘
                Image(systemName: getMissionIcon())
                    .font(.system(size: 80))
                    .foregroundStyle(.yellow)

            // 미션 제목
            Text(mission.type.detectiveName)
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(.white)

            // 미션 설명
            Text(mission.description)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            // 목표 위치
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                    Text("목표 위치")
                        .font(.headline)
                }
                .foregroundStyle(.white.opacity(0.7))

                Text(mission.locationName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(0.1))
            )

            // 성공 조건
            VStack(alignment: .leading, spacing: 12) {
                Text("성공 조건")
                    .font(.headline)
                    .foregroundStyle(.white)

                MissionConditionRow(
                    icon: getMissionIcon(),
                    text: mission.type.rawValue,
                    isCompleted: photoTaken
                )

                if mission.type == .timeLimit {
                    MissionConditionRow(
                        icon: "clock.fill",
                        text: "제한 시간 내 완료",
                        isCompleted: !quest.isTimeExpired
                    )
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(0.1))
            )
            .padding(.horizontal, 40)

            // 촬영한 사진 미리보기
            if let image = capturedImage {
                VStack(spacing: 8) {
                    Text("촬영한 사진")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }

            Spacer(minLength: 20)

            // 액션 버튼
            VStack(spacing: 16) {
                // 사진 미션인 경우 카메라 버튼
                if mission.type == .photo {
                    Button {
                        showingCamera = true
                    } label: {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text(photoTaken ? "사진 촬영 완료" : "사진 촬영하기")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(photoTaken ? .green : .yellow)
                        .cornerRadius(16)
                    }
                    .disabled(photoTaken)
                    .opacity(photoTaken ? 0.8 : 1.0)
                } else {
                    // 다른 미션 타입의 완료 버튼
                    Button {
                        completeMission()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("미션 완료")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.yellow)
                        .cornerRadius(16)
                    }
                }

                Button {
                    showingRestaurantList = true
                } label: {
                    HStack {
                        Image(systemName: "fork.knife")
                        Text("휴게소 방문하기")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.green, .green.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                }

                Button {
                    // TODO: 지도에서 위치 확인
                } label: {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("지도에서 위치 확인")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.white.opacity(0.1))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showingRestaurantList) {
            RestaurantListView()
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraPickerView(image: $capturedImage, isPresented: $showingCamera)
        }
        .onAppear {
            print("📱 [MISSION] MissionActiveView onAppear")

            // 타이머 자동 시작 (제한 시간이 있고, 아직 시작되지 않은 경우)
            if let timeLimit = mission.timeLimit, quest.missionEndTime == nil {
                print("⏰ [TIMER] 미션 화면 진입 - 타이머 자동 시작")
                quest.startMissionTimer(timeLimitMinutes: timeLimit)

                // Local Notification 스케줄링
                if let endTime = quest.missionEndTime {
                    let notificationId = QuestNotificationManager.shared.scheduleMissionEndNotification(
                        missionName: mission.title,
                        endTime: endTime
                    )
                    quest.notificationIdentifier = notificationId

                    // 경고 알림 (종료 2분 전)
                    if timeLimit > 2 {
                        let warningTime = Calendar.current.date(byAdding: .minute, value: -2, to: endTime)!
                        QuestNotificationManager.shared.scheduleMissionWarningNotification(
                            missionName: mission.title,
                            warningTime: warningTime
                        )
                    }
                }
            }

            updateRemainingTime()
        }
        .onReceive(timer) { _ in
            updateRemainingTime()
            checkTimeExpired()
        }
        .onChange(of: capturedImage) { oldValue, newValue in
            if newValue != nil {
                photoTaken = true
                print("✅ [CAMERA] 사진 촬영 완료 - 미션 성공 처리")

                // 사진 촬영 완료 후 1.5초 뒤 미션 완료
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    completeMission()
                }
            }
        }
    }

    private func updateRemainingTime() {
        remainingSeconds = quest.getRemainingTimeSeconds()

        // 타이머 색상 변경
        if remainingSeconds <= 30 {
            timerColor = .red
        } else if remainingSeconds <= 120 {
            timerColor = .orange
        } else {
            timerColor = .white
        }
    }

    private func checkTimeExpired() {
        if quest.isTimeExpired && mission.timeLimit != nil {
            print("⏰ [TIMER] 시간 만료!")
            onComplete(false)
        }
    }

    private func completeMission() {
        if quest.isTimeExpired && mission.timeLimit != nil {
            print("❌ [MISSION] 시간 초과로 실패")
            onComplete(false)
        } else {
            print("✅ [MISSION] 미션 완료")
            onComplete(true)
        }
    }

    private func getMissionIcon() -> String {
        switch mission.type {
        case .stamp: return "camera.fill"
        case .photo: return "photo.fill"
        case .timeLimit: return "timer"
        case .message: return "message.fill"
        case .hidden: return "eye.fill"
        }
    }
}

// MARK: - 미션 타이머 뷰
struct MissionTimerView: View {
    let remainingSeconds: Int
    let totalMinutes: Int
    let color: Color

    private var formattedTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var progress: Double {
        let totalSeconds = Double(totalMinutes * 60)
        return min(1.0, max(0.0, Double(remainingSeconds) / totalSeconds))
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "timer")
                    .font(.title2)
                Text("남은 시간")
                    .font(.headline)
            }
            .foregroundStyle(color)

            Text(formattedTime)
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .foregroundStyle(color)

            // 진행 바
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(color.opacity(0.2))
                        .frame(height: 8)

                    Capsule()
                        .fill(color)
                        .frame(width: geometry.size.width * progress, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color, lineWidth: 2)
                )
        )
        .padding(.horizontal, 40)
    }
}

// MARK: - 미션 조건 행
struct MissionConditionRow: View {
    let icon: String
    let text: String
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(isCompleted ? .green : .white.opacity(0.5))

            Text(text)
                .foregroundStyle(isCompleted ? .green : .white.opacity(0.8))

            Spacer()

            if isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Image(systemName: "circle")
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
        .font(.subheadline)
    }
}

// MARK: - 맛집/휴게소 목록 뷰
struct RestaurantListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]

    var player: PlayerProfile? {
        profiles.first
    }

    // 포항 맛집 샘플 데이터
    let sampleRestaurants: [Restaurant] = [
        Restaurant(name: "죽도시장 물회", category: .seafood, latitude: 36.0321, longitude: 129.3656, description: "싱싱한 포항 물회 맛집", specialBonus: "체력 +60"),
        Restaurant(name: "구룡포 과메기", category: .seafood, latitude: 35.9914, longitude: 129.5649, description: "구룡포 특산 과메기", specialBonus: "체력 +50"),
        Restaurant(name: "포항 순두부", category: .korean, latitude: 36.0190, longitude: 129.3435, description: "부드러운 순두부 전문점", specialBonus: "체력 +50"),
        Restaurant(name: "바다카페", category: .cafe, latitude: 36.0277, longitude: 129.3736, description: "바다 뷰 카페", specialBonus: "시간 +30분"),
        Restaurant(name: "포항분식", category: .snack, latitude: 36.0190, longitude: 129.3400, description: "학생들의 인기 분식집", specialBonus: "체력 +30, 시간 +10분")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.black, .green.opacity(0.3), .blue.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        // 안내 메시지
                        VStack(spacing: 8) {
                            Image(systemName: "fork.knife.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.yellow)

                            Text("휴게소에서 체력과 시간을 회복하세요!")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                        }
                        .padding()

                        // 맛집 목록
                        ForEach(sampleRestaurants) { restaurant in
                            RestaurantCard(restaurant: restaurant) {
                                visitRestaurant(restaurant)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("휴게소")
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

    private func visitRestaurant(_ restaurant: Restaurant) {
        guard let player = player else { return }

        // 체력 회복
        player.recoverEnergy(restaurant.category.energyRecovery)

        // 시간 보너스
        player.addTime(restaurant.category.timeBonus)

        // 방문 기록
        let visit = RestaurantVisit(playerId: player.id, restaurantName: restaurant.name, category: restaurant.category)
        modelContext.insert(visit)

        try? modelContext.save()

        dismiss()
    }
}

// MARK: - 맛집 카드
struct RestaurantCard: View {
    let restaurant: Restaurant
    let onVisit: () -> Void

    private var categoryColor: Color {
        switch restaurant.category.color {
        case "red": return .red
        case "orange": return .orange
        case "brown": return .brown
        case "pink": return .pink
        case "blue": return .blue
        default: return .gray
        }
    }

    var body: some View {
        Button(action: onVisit) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: restaurant.category.icon)
                        .font(.system(size: 30))
                        .foregroundStyle(categoryColor)
                        .frame(width: 50)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(restaurant.name)
                            .font(.headline)
                            .foregroundStyle(.white)

                        Text(restaurant.category.rawValue)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                    }

                    Spacer()
                }

                Text(restaurant.description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))

                Divider()
                    .background(.white.opacity(0.3))

                HStack(spacing: 20) {
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.green)
                        Text("+\(restaurant.category.energyRecovery)")
                            .fontWeight(.bold)
                    }

                    if restaurant.category.timeBonus > 0 {
                        HStack(spacing: 6) {
                            Image(systemName: "clock.fill")
                                .foregroundStyle(.blue)
                            Text("+\(restaurant.category.timeBonus)분")
                                .fontWeight(.bold)
                        }
                    }

                    Spacer()

                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundStyle(.yellow)
                }
                .font(.caption)
                .foregroundStyle(.white)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(categoryColor.opacity(0.5), lineWidth: 1)
                    )
            )
        }
    }
}

// MARK: - 리소스 상태바
struct ResourceStatusBar: View {
    let player: PlayerProfile

    private var energyColor: Color {
        if player.currentEnergy > 50 {
            return .green
        } else if player.currentEnergy > 30 {
            return .orange
        } else {
            return .red
        }
    }

    private var timeColor: Color {
        if player.remainingTime > 120 {
            return .blue
        } else if player.remainingTime > 60 {
            return .orange
        } else {
            return .red
        }
    }

    private var formattedTime: String {
        let hours = player.remainingTime / 60
        let minutes = player.remainingTime % 60
        return String(format: "%d:%02d", hours, minutes)
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                // 체력
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(energyColor)
                        .font(.caption)

                    Text("\(player.currentEnergy)/\(player.maxEnergy)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }

                Spacer()

                // 시간
                HStack(spacing: 8) {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(timeColor)
                        .font(.caption)

                    Text(formattedTime)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("남음")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }

            // 진행 바
            HStack(spacing: 12) {
                // 체력 바
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(.white.opacity(0.2))
                            .frame(height: 6)

                        Capsule()
                            .fill(energyColor)
                            .frame(width: geometry.size.width * player.energyPercentage, height: 6)
                    }
                }
                .frame(height: 6)

                // 시간 바
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(.white.opacity(0.2))
                            .frame(height: 6)

                        Capsule()
                            .fill(timeColor)
                            .frame(width: geometry.size.width * player.timePercentage, height: 6)
                    }
                }
                .frame(height: 6)
            }
            .frame(height: 6)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(player.isLowEnergy || player.isLowTime ? Color.red.opacity(0.5) : Color.white.opacity(0.2), lineWidth: player.isLowEnergy || player.isLowTime ? 2 : 1)
                )
        )
    }
}

// MARK: - 게임 오버 뷰
struct GameOverView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let player: PlayerProfile?

    var gameOverReason: String {
        guard let player = player else { return "알 수 없는 이유" }
        if player.currentEnergy <= 0 {
            return "체력 고갈"
        } else if player.remainingTime <= 0 {
            return "시간 초과"
        } else {
            return "임무 실패"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black, .red.opacity(0.4), .orange.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // 게임 오버 아이콘
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.red)

                // 게임 오버 메시지
                VStack(spacing: 16) {
                    Text("임무 실패")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundStyle(.white)

                    Text(gameOverReason)
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.8))

                    if let player = player {
                        VStack(spacing: 8) {
                            Text("최종 기록")
                                .font(.headline)
                                .foregroundStyle(.white.opacity(0.7))

                            HStack(spacing: 40) {
                                VStack {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(.yellow)
                                    Text("\(player.totalPoints)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                    Text("포인트")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.6))
                                }

                                VStack {
                                    Image(systemName: "flag.checkered")
                                        .foregroundStyle(.green)
                                    Text("\(player.completedScenarios)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                    Text("완료")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                        )
                    }
                }

                Spacer()

                // 액션 버튼
                VStack(spacing: 16) {
                    Button {
                        restartGame()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("다시 시작")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .cornerRadius(16)
                    }

                    Button {
                        returnToMenu()
                    } label: {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("메인 메뉴")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white.opacity(0.2))
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 60)
            }
        }
    }

    private func restartGame() {
        guard let player = player else { return }

        // 리소스 초기화
        player.currentEnergy = player.maxEnergy
        player.remainingTime = player.initialTime

        // 액티브 퀘스트 삭제 후 재생성
        let playerId = player.id
        let descriptor = FetchDescriptor<ActiveQuest>(
            predicate: #Predicate { $0.playerId == playerId }
        )
        if let quests = try? modelContext.fetch(descriptor) {
            for quest in quests {
                modelContext.delete(quest)
            }
        }

        try? modelContext.save()
        dismiss()
    }

    private func returnToMenu() {
        guard let player = player else { return }

        // 액티브 퀘스트 삭제
        let playerId = player.id
        let descriptor = FetchDescriptor<ActiveQuest>(
            predicate: #Predicate { $0.playerId == playerId }
        )
        if let quests = try? modelContext.fetch(descriptor) {
            for quest in quests {
                modelContext.delete(quest)
            }
        }

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    ActiveQuestView()
        .modelContainer(for: [PlayerProfile.self, ActiveQuest.self], inMemory: true)
}
