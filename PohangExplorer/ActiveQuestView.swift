import SwiftUI
import SwiftData
import PhotosUI
import UserNotifications
import UIKit
import AVFoundation
import ActivityKit
import MapKit

// MARK: - Mission Timer Attributes
struct MissionTimerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var isRunning: Bool
        var lastUpdateTime: Date
    }

    var missionName: String
    var missionType: String
    var totalSeconds: Int
    var startTime: Date
}

// MARK: - 카메라 권한 관리자
class CameraPermissionManager {
    static func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            print("📸 [CAMERA PERMISSION] 카메라 권한 허용됨")
            completion(true)
        case .notDetermined:
            print("📸 [CAMERA PERMISSION] 카메라 권한 요청 중...")
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    print("📸 [CAMERA PERMISSION] 권한 요청 결과: \(granted ? "허용" : "거부")")
                    completion(granted)
                }
            }
        case .denied, .restricted:
            print("📸 [CAMERA PERMISSION] 카메라 권한 거부됨")
            completion(false)
        @unknown default:
            print("📸 [CAMERA PERMISSION] 알 수 없는 권한 상태")
            completion(false)
        }
    }

    static func isCameraAvailable() -> Bool {
        return UIImagePickerController.isSourceTypeAvailable(.camera)
    }
}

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
    @State private var gameTimerStarted = false  // 게임 타이머 시작 여부
    @State private var hasWarnedLowEnergy = false  // 체력 부족 경고 표시 여부
    @State private var hasWarnedLowTime = false    // 시간 부족 경고 표시 여부
    @State private var showResourceStatus = false  // ResourceStatusBar 표시 여부
    @State private var showTimeline = false  // 타임라인 표시 여부
    @State private var showClearCodeInput = false  // 클리어 코드 입력 표시 여부

    // 플레이어 시간 감소용 타이머 (1초마다 틱)
    let playerTimeTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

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
                        // 상단 버튼들
                        HStack(spacing: 8) {
                            // 타임라인 버튼
                            Button {
                                showTimeline = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.caption)
                                    Text("히스토리")
                                        .font(.caption2)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(.purple.opacity(0.3))
                                        .overlay(
                                            Capsule()
                                                .stroke(.purple.opacity(0.6), lineWidth: 1)
                                        )
                                )
                            }

                            // 클리어 코드 버튼
                            Button {
                                showClearCodeInput = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "lock.shield.fill")
                                        .font(.caption)
                                    Text("코드입력")
                                        .font(.caption2)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(.yellow.opacity(0.3))
                                        .overlay(
                                            Capsule()
                                                .stroke(.yellow.opacity(0.6), lineWidth: 1)
                                        )
                                )
                            }

                            Spacer()

                            // 리소스 토글 버튼
                            Button {
                                withAnimation(.spring()) {
                                    showResourceStatus.toggle()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: showResourceStatus ? "eye.slash.fill" : "eye.fill")
                                        .font(.caption)
                                    Text(showResourceStatus ? "숨기기" : "상태 보기")
                                        .font(.caption2)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(.white.opacity(0.2))
                                        .overlay(
                                            Capsule()
                                                .stroke(.white.opacity(0.4), lineWidth: 1)
                                        )
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        // 리소스 상태바 (토글 가능)
                        if showResourceStatus {
                            ResourceStatusBar(player: player)
                                .padding(.horizontal, 20)
                                .padding(.top, 8)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        // 상단 진행 상태
                        QuestProgressHeader(
                            courseName: course.storyTitle,
                            currentMission: quest.currentMissionIndex + 1,
                            totalMissions: course.missions.count
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        // 메인 컨텐츠 (양쪽 여백 추가)
                        if quest.isShowingDialogue {
                            DialogueView(
                                dialogues: currentDialogues,
                                currentIndex: currentDialogueIndex,
                                onNext: handleDialogueNext,
                                onComplete: handleDialogueComplete,
                                player: player
                            )
                            .padding(.horizontal, 20)
                        } else {
                            MissionActiveView(
                                mission: currentMission!,
                                course: course,
                                quest: quest,
                                onComplete: handleMissionComplete
                            )
                            .padding(.horizontal, 20)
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
                print("🎮 [GAME] ActiveQuestView 화면 나타남")
                loadQuestData()

                // 게임 타이머 시작
                if !gameTimerStarted {
                    gameTimerStarted = true
                    print("⏰ [PLAYER TIMER] 게임 타이머 시작! (1초마다 1분 감소)")
                }
            }
            // 체력 시스템 제거됨 - 코드 입력 횟수 제한으로 대체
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
            .sheet(isPresented: $showTimeline) {
                MissionHistoryTimelineView()
            }
            .sheet(isPresented: $showClearCodeInput) {
                if let quest = activeQuest, let course = currentCourse {
                    ClearCodeInputView(quest: quest, course: course)
                }
            }
        }
    }

    private func checkResourceWarnings() {
        guard let player = player else { return }

        if player.isGameOver {
            showingGameOver = true
            return
        }

        // 체력 부족 경고 (한 번만 표시)
        if player.isLowEnergy && !hasWarnedLowEnergy && !showingLowEnergyAlert {
            print("⚠️ [WARNING] 체력 부족 경고 표시")
            showingLowEnergyAlert = true
            hasWarnedLowEnergy = true
        }

        // 체력이 회복되면 경고 플래그 리셋
        if !player.isLowEnergy && hasWarnedLowEnergy {
            print("✅ [WARNING] 체력 회복 - 경고 플래그 리셋")
            hasWarnedLowEnergy = false
        }

        // 시간 부족 경고 (한 번만 표시)
        if player.isLowTime && !hasWarnedLowTime && !showingLowTimeAlert {
            print("⚠️ [WARNING] 시간 부족 경고 표시")
            showingLowTimeAlert = true
            hasWarnedLowTime = true
        }

        // 시간이 회복되면 경고 플래그 리셋
        if !player.isLowTime && hasWarnedLowTime {
            print("✅ [WARNING] 시간 회복 - 경고 플래그 리셋")
            hasWarnedLowTime = false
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
            if quest.currentMissionIndex == 0 {
                // 첫 번째 미션 인트로 대화
                let dialogue = QuestDialogues.getStartingDialogues(
                    transportation: course.transportation,
                    courseName: course.name
                )
                currentDialogues = dialogue.introDialogues
                currentDialogueIndex = 0
                print("💬 [DIALOGUE] 첫 미션 인트로 대화 로드")
            } else if let mission = currentMission {
                // 두 번째 이후 미션 인트로 대화
                let dialogue = QuestDialogues.getMissionDialogue(
                    missionType: mission.type,
                    isSuccess: false,  // intro 대화
                    nextLocation: mission.locationName
                )
                currentDialogues = dialogue.introDialogues
                currentDialogueIndex = 0
                print("💬 [DIALOGUE] 미션 \(quest.currentMissionIndex + 1) 인트로 대화 로드: \(mission.title)")
            }

            // 대화 시작 시 타이머는 시작하지 않음 - 도전하기 버튼을 눌렀을 때 시작
            if let mission = currentMission {
                if let timeLimit = mission.timeLimit {
                    print("⏰ [TIMER] 대화 시작 - 타이머는 도전하기 버튼을 누르면 시작됩니다 (제한 시간: \(timeLimit)분)")
                } else {
                    print("⏰ [TIMER] 대화 시작 - 시간 제한 없는 미션입니다")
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
            print("🎯 [QUEST] 미션 시작: \(currentMission?.title ?? "Unknown")")
            print("⏰ [TIMER] 타이머는 도전하기 버튼을 누르면 시작됩니다")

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
        guard let quest = activeQuest, let player = player, let mission = currentMission, let course = currentCourse else { return }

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

            // 미션 완료 기록 저장
            let timeTaken = quest.missionStartTime != nil ? Int(Date().timeIntervalSince(quest.missionStartTime!) / 60) : nil
            let missionCompletion = MissionCompletion(
                missionId: mission.id.uuidString,
                scenarioId: course.id,
                points: mission.points,
                proofData: nil,  // TODO: 사진 데이터 추가 가능
                timeTaken: timeTaken
            )
            modelContext.insert(missionCompletion)
            print("📝 [MISSION HISTORY] 미션 완료 기록 저장: \(mission.title)")

            // 힌트 알파벳 수집
            let clearCode = course.clearCode
            let hintIndex = quest.currentMissionIndex
            if hintIndex < clearCode.count {
                let hintCharacter = String(clearCode[clearCode.index(clearCode.startIndex, offsetBy: hintIndex)])
                if !quest.collectedHints.contains(hintCharacter) {
                    quest.collectedHints.append(hintCharacter)
                    print("🔤 [HINT] 힌트 획득: \(hintCharacter) (\(quest.collectedHints.count)/\(clearCode.count))")
                }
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
        print("🎯 [NEXT MISSION] 미션 인덱스 증가: \(quest.currentMissionIndex - 1) → \(quest.currentMissionIndex)")

        if quest.currentMissionIndex < course.missions.count {
            // 다음 미션으로
            currentMission = course.missions[quest.currentMissionIndex]
            print("🎯 [NEXT MISSION] 다음 미션 설정: \(currentMission!.title)")

            // 다음 미션의 인트로 대화 표시
            quest.questState = "dialogue_intro"
            quest.currentDialogueIndex = 0
            updateDialogues()

            print("🎯 [NEXT MISSION] 상태 변경: dialogue_intro")
            try? modelContext.save()
        } else {
            // 모든 미션 완료
            print("🎯 [NEXT MISSION] 모든 미션 완료!")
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
    let player: PlayerProfile?

    @State private var elapsedSeconds: Int = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var currentDialogue: DialogueMessage? {
        guard currentIndex < dialogues.count else { return nil }
        return dialogues[currentIndex]
    }

    var isLastDialogue: Bool {
        currentIndex >= dialogues.count - 1
    }

    private var formattedElapsedTime: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(spacing: 0) {
            // 개발용 대화 건너뛰기 버튼
            Button {
                print("🔧 [DEV] 대화 즉시 완료 버튼 눌림")
                onComplete()
            } label: {
                HStack {
                    Image(systemName: "hammer.fill")
                    Text("DEV: 대화 건너뛰기")
                        .fontWeight(.bold)
                }
                .font(.caption)
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [.orange, .red],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.5), lineWidth: 1)
                )
            }
            .padding(.top, 10)

            // 대화 중 경과 시간 표시
            if player != nil {
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "timer")
                            .font(.caption)
                        Text("경과 시간")
                            .font(.caption)
                        Text(formattedElapsedTime)
                            .font(.caption)
                            .fontWeight(.bold)
                            .monospacedDigit()
                    }
                    .foregroundStyle(.white.opacity(0.7))

                    Text("게임이 진행 중입니다...")
                        .font(.caption2)
                        .foregroundStyle(.yellow.opacity(0.8))
                }
                .padding(.vertical, 8)
                .padding(.horizontal)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.white.opacity(0.1))
                )
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }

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
                        .padding(.horizontal, 20)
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
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .onReceive(timer) { _ in
            elapsedSeconds += 1
        }
    }
}

// MARK: - 미션 활성화 뷰
struct MissionActiveView: View {
    let mission: Mission
    let course: TourCourse
    let quest: ActiveQuest
    let onComplete: (Bool) -> Void

    @State private var missionStarted = false  // 미션 도전 시작 여부
    @State private var photoTaken = false
    @State private var isNearLocation = false
    @State private var showingRestaurantList = false
    @State private var showingCamera = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var remainingSeconds: Int = 0
    @State private var timerColor: Color = .white

    // 벌칙 미션 관련
    @State private var showingPenaltyMission = false
    @State private var penaltyCompleted = false
    @State private var penaltySelfie: UIImage?
    @State private var showingPenaltyCamera = false

    // 카메라 권한 관련
    @State private var showingCameraPermissionAlert = false
    @State private var showingPhotoSourceOptions = false
    @State private var showingPhotoLibrary = false
    @State private var isPenaltyPhoto = false  // 벌칙 사진인지 구분

    // 타이머 업데이트용
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Live Activity
    @State private var missionActivity: Activity<MissionTimerAttributes>?

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // 개발용 버튼들
                HStack(spacing: 12) {
                    // 미션 성공 버튼
                    Button {
                        print("🔧 [DEV] 개발용 미션 즉시 성공 버튼 눌림")
                        completeMission()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("DEV: 성공")
                                .fontWeight(.bold)
                        }
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            LinearGradient(
                                colors: [.green, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }

                    // 미션 실패 버튼
                    Button {
                        print("🔧 [DEV] 개발용 미션 즉시 실패 버튼 눌림")
                        failMission()
                    } label: {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("DEV: 실패")
                                .fontWeight(.bold)
                        }
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            LinearGradient(
                                colors: [.orange, .red],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                }
                .padding(.top, 10)

                Spacer(minLength: 20)

                // 타이머 표시 (시간 제한이 있는 경우)
                if let timeLimit = mission.timeLimit {
                    if quest.missionEndTime != nil {
                        MissionTimerView(
                            remainingSeconds: remainingSeconds,
                            totalMinutes: timeLimit,
                            color: timerColor
                        )
                        .onAppear {
                            print("⏰ [TIMER VIEW] 타이머 뷰가 화면에 표시됨")
                            print("⏰ [TIMER VIEW] timeLimit: \(timeLimit)분, remainingSeconds: \(remainingSeconds)")
                        }
                    } else {
                        Text("타이머 대기 중...")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                            .onAppear {
                                print("⏰ [TIMER VIEW] 타이머가 시작되지 않아 '대기 중' 표시")
                                print("⏰ [TIMER VIEW] quest.missionEndTime: \(quest.missionEndTime?.description ?? "nil")")
                            }
                    }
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
                .padding(.horizontal, 20)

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
            .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)
            }

            Spacer(minLength: 20)

            // 액션 버튼
            VStack(spacing: 16) {
                if !missionStarted {
                    // 미션 시작 전: 도전하기 버튼만 표시
                    Button {
                        withAnimation(.spring()) {
                            missionStarted = true
                            print("🎯 [MISSION] 미션 도전 시작!")
                            print("🎯 [MISSION] missionStarted = true 설정 완료")

                            // 도전하기 버튼 클릭 시 타이머 시작
                            if let timeLimit = mission.timeLimit {
                                print("⏰ [TIMER] 미션에 시간 제한이 있습니다: \(timeLimit)분")
                                if quest.missionEndTime == nil {
                                    print("⏰ [TIMER] 도전하기 버튼 클릭 - 타이머 시작 (\(timeLimit)분)")
                                    print("⏰ [TIMER] 타이머 시작 전 - missionEndTime: \(quest.missionEndTime?.description ?? "nil")")
                                    quest.startMissionTimer(timeLimitMinutes: timeLimit)
                                    print("⏰ [TIMER] 타이머 시작 후 - missionEndTime: \(quest.missionEndTime?.description ?? "nil")")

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

                                    // 타이머 즉시 업데이트
                                    print("⏰ [TIMER] updateRemainingTime() 호출 전")
                                    updateRemainingTime()
                                    print("⏰ [TIMER] updateRemainingTime() 호출 후 - remainingSeconds: \(remainingSeconds)")

                                    // Live Activity 시작
                                    startMissionActivity()
                                } else {
                                    print("⏰ [TIMER] 타이머가 이미 시작되어 있습니다")
                                    print("⏰ [TIMER] 현재 missionEndTime: \(quest.missionEndTime?.description ?? "nil")")
                                }
                            } else {
                                print("⏰ [TIMER] 이 미션은 시간 제한이 없습니다")
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "flag.fill")
                            Text("도전하기")
                                .fontWeight(.bold)
                        }
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: .blue.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                } else {
                    // 미션 시작 후: 실제 미션 액션 버튼들 표시

                    // 사진 미션인 경우 카메라 버튼
                    if mission.type == .photo {
                        Button {
                            print("📸 [MISSION] 사진 촬영 버튼 클릭")
                            openPhotoSource(isPenalty: false)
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
                }

                // 부가 기능 버튼들 (항상 표시)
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
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showingRestaurantList) {
            RestaurantListView()
        }
        .fullScreenCover(isPresented: $showingCamera) {
            CameraPickerView(image: $capturedImage, isPresented: $showingCamera)
        }
        .fullScreenCover(isPresented: $showingPenaltyCamera) {
            CameraPickerView(image: $penaltySelfie, isPresented: $showingPenaltyCamera)
        }
        .photosPicker(isPresented: $showingPhotoLibrary, selection: $selectedPhoto, matching: .images)
        .onChange(of: selectedPhoto) { oldValue, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    if isPenaltyPhoto {
                        penaltySelfie = uiImage
                        print("📸 [PHOTO LIBRARY] 벌칙 사진 선택 완료")
                    } else {
                        capturedImage = uiImage
                        print("📸 [PHOTO LIBRARY] 미션 사진 선택 완료")
                    }
                }
            }
        }
        .confirmationDialog("사진 선택", isPresented: $showingPhotoSourceOptions) {
            Button("카메라로 촬영") {
                print("📸 [PHOTO SOURCE] 카메라 선택")
                if isPenaltyPhoto {
                    showingPenaltyCamera = true
                } else {
                    showingCamera = true
                }
            }
            Button("사진 라이브러리에서 선택") {
                print("📸 [PHOTO SOURCE] 사진 라이브러리 선택")
                showingPhotoLibrary = true
            }
            Button("취소", role: .cancel) {
                print("📸 [PHOTO SOURCE] 취소")
            }
        }
        .alert("카메라 권한 필요", isPresented: $showingCameraPermissionAlert) {
            Button("설정으로 이동") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("사진 라이브러리 사용") {
                showingPhotoLibrary = true
            }
            Button("취소", role: .cancel) {}
        } message: {
            Text("카메라를 사용하려면 설정에서 카메라 권한을 허용해주세요.\n또는 사진 라이브러리에서 사진을 선택할 수 있습니다.")
        }
        .sheet(isPresented: $showingPenaltyMission) {
            PenaltyMissionView(
                penaltySelfie: $penaltySelfie,
                showingCamera: $showingPenaltyCamera,
                penaltyCompleted: $penaltyCompleted,
                onRetry: retryMission,
                onGiveUp: {
                    print("🏳️ [PENALTY] 포기 선택")
                    onComplete(false)
                },
                onTakePhoto: {
                    print("📸 [PENALTY] 벌칙 사진 촬영 콜백")
                    openPhotoSource(isPenalty: true)
                }
            )
        }
        .onAppear {
            print("📱 [MISSION] MissionActiveView onAppear")
            print("📱 [MISSION] 미션 이름: \(mission.title)")
            print("📱 [MISSION] 미션 타입: \(mission.type)")
            print("📱 [MISSION] 시간 제한: \(mission.timeLimit?.description ?? "없음")")
            print("📱 [MISSION] missionStarted 상태: \(missionStarted)")

            // 타이머가 이미 시작되어 있는지 확인만 하고, 시작하지 않음
            if mission.timeLimit != nil {
                if quest.missionEndTime != nil {
                    print("⏰ [TIMER] 타이머가 이미 시작되었습니다 (대화 중 시작됨)")
                    print("⏰ [TIMER] 종료 시각: \(quest.missionEndTime!)")
                } else {
                    print("⏰ [TIMER] 타이머 대기 중 - 도전하기 버튼을 누르면 시작됩니다")
                }
            } else {
                print("⏰ [TIMER] 시간 제한 없는 미션입니다")
            }

            print("⏰ [TIMER] updateRemainingTime() 초기 호출")
            updateRemainingTime()
            print("⏰ [TIMER] 초기 remainingSeconds: \(remainingSeconds)")
        }
        .onReceive(timer) { _ in
            print("⏰ [TIMER TICK] 타이머 틱 발생 (1초마다 호출)")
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
        let previousSeconds = remainingSeconds
        remainingSeconds = quest.getRemainingTimeSeconds()

        print("⏰ [TIMER UPDATE] 이전: \(previousSeconds)초 → 현재: \(remainingSeconds)초")
        print("⏰ [TIMER UPDATE] missionEndTime: \(quest.missionEndTime?.description ?? "nil")")
        print("⏰ [TIMER UPDATE] 현재 시각: \(Date().description)")

        // 타이머 색상 변경
        if remainingSeconds <= 30 {
            timerColor = .red
            print("⏰ [TIMER COLOR] 빨강 (30초 이하)")
        } else if remainingSeconds <= 120 {
            timerColor = .orange
            print("⏰ [TIMER COLOR] 주황 (120초 이하)")
        } else {
            timerColor = .white
            print("⏰ [TIMER COLOR] 하양")
        }

        // Live Activity 업데이트
        updateMissionActivity()
    }

    private func checkTimeExpired() {
        if quest.isTimeExpired && mission.timeLimit != nil && !showingPenaltyMission {
            print("⏰ [TIMER] 시간 만료! 벌칙 미션 표시")
            showingPenaltyMission = true
        }
    }

    // MARK: - Live Activity Functions
    private func startMissionActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("📱 [LIVE ACTIVITY] Live Activity가 비활성화되어 있습니다")
            return
        }

        guard let timeLimit = mission.timeLimit, timeLimit > 0 else {
            print("📱 [LIVE ACTIVITY] 시간 제한 없는 미션 - Live Activity 시작 안 함")
            return
        }

        let attributes = MissionTimerAttributes(
            missionName: mission.title,
            missionType: mission.type.detectiveName,
            totalSeconds: timeLimit * 60,
            startTime: Date()
        )

        let initialState = MissionTimerAttributes.ContentState(
            remainingSeconds: remainingSeconds,
            isRunning: true,
            lastUpdateTime: Date()
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil)
            )
            missionActivity = activity
            print("📱 [LIVE ACTIVITY] Live Activity 시작 성공 - ID: \(activity.id)")
        } catch {
            print("❌ [LIVE ACTIVITY] Live Activity 시작 실패: \(error.localizedDescription)")
        }
    }

    private func updateMissionActivity() {
        guard let activity = missionActivity else {
            return
        }

        let updatedState = MissionTimerAttributes.ContentState(
            remainingSeconds: remainingSeconds,
            isRunning: true,
            lastUpdateTime: Date()
        )

        Task {
            await activity.update(.init(state: updatedState, staleDate: nil))
        }
    }

    private func endMissionActivity(success: Bool) {
        guard let activity = missionActivity else {
            return
        }

        let finalState = MissionTimerAttributes.ContentState(
            remainingSeconds: max(0, remainingSeconds),
            isRunning: false,
            lastUpdateTime: Date()
        )

        Task {
            await activity.end(.init(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
            print("📱 [LIVE ACTIVITY] Live Activity 종료 - 성공: \(success)")
        }

        missionActivity = nil
    }

    private func completeMission() {
        if quest.isTimeExpired && mission.timeLimit != nil {
            print("❌ [MISSION] 시간 초과로 실패 - 벌칙 미션 표시")
            endMissionActivity(success: false)
            showingPenaltyMission = true
        } else {
            print("✅ [MISSION] 미션 완료")
            endMissionActivity(success: true)
            onComplete(true)
        }
    }

    private func failMission() {
        print("💀 [PENALTY] 벌칙 미션 표시")
        endMissionActivity(success: false)
        showingPenaltyMission = true
    }

    private func retryMission() {
        print("🔄 [RETRY] 미션 재도전")
        showingPenaltyMission = false
        penaltyCompleted = false
        penaltySelfie = nil
        missionStarted = false
        photoTaken = false

        // 타이머 리셋
        if let timeLimit = mission.timeLimit {
            quest.clearMissionTimer()
            quest.startMissionTimer(timeLimitMinutes: timeLimit)
            updateRemainingTime()
        }
    }

    private func openPhotoSource(isPenalty: Bool = false) {
        isPenaltyPhoto = isPenalty
        print("📸 [PHOTO] 사진 소스 선택 - 벌칙: \(isPenalty)")

        // 카메라 사용 가능 여부 확인
        if CameraPermissionManager.isCameraAvailable() {
            print("📸 [PHOTO] 카메라 사용 가능 - 권한 체크 중...")
            CameraPermissionManager.checkCameraPermission { granted in
                if granted {
                    print("📸 [PHOTO] 카메라 권한 있음 - 선택 옵션 표시")
                    showingPhotoSourceOptions = true
                } else {
                    print("📸 [PHOTO] 카메라 권한 없음 - 사진 라이브러리만 사용")
                    if isPenalty {
                        showingPenaltyCamera = false
                        showingPhotoLibrary = true
                    } else {
                        showingCamera = false
                        showingPhotoLibrary = true
                    }
                    showingCameraPermissionAlert = true
                }
            }
        } else {
            print("📸 [PHOTO] 카메라 사용 불가 (시뮬레이터?) - 사진 라이브러리 사용")
            showingPhotoLibrary = true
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
        let formatted = String(format: "%d:%02d", minutes, seconds)
        print("⏰ [TIMER VIEW] 표시할 시간: \(formatted) (remainingSeconds: \(remainingSeconds))")
        return formatted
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
        .padding(.horizontal, 20)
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

// MARK: - 벌칙 미션 뷰
struct PenaltyMissionView: View {
    @Binding var penaltySelfie: UIImage?
    @Binding var showingCamera: Bool
    @Binding var penaltyCompleted: Bool
    let onRetry: () -> Void
    let onGiveUp: () -> Void
    let onTakePhoto: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // 배경
            LinearGradient(
                colors: [.black, .red.opacity(0.6), .orange.opacity(0.4)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()

                // 실패 아이콘
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.red)
                    .shadow(color: .red.opacity(0.5), radius: 20)

                // 실패 메시지
                Text("💀 미션 실패!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text("벌칙 미션을 완료하고 재도전하세요")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)

                Spacer()

                // 벌칙 미션 카드
                VStack(spacing: 20) {
                    HStack {
                        Image(systemName: "camera.fill")
                            .font(.title)
                            .foregroundStyle(.yellow)

                        Text("벌칙 미션: 실패의 셀카")
                            .font(.headline)
                            .foregroundStyle(.white)
                    }

                    Text("실패를 기록하기 위해 셀카를 찍어주세요.\n다음번엔 성공할 수 있을 거예요!")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)

                    // 셀카 촬영 버튼
                    if penaltySelfie == nil {
                        Button {
                            print("📸 [PENALTY] 벌칙 셀카 촬영 시작")
                            onTakePhoto()
                        } label: {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("실패 셀카 찍기")
                                    .fontWeight(.bold)
                            }
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.orange)
                            .cornerRadius(16)
                        }
                    } else {
                        // 촬영 완료
                        VStack(spacing: 12) {
                            Image(uiImage: penaltySelfie!)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .cornerRadius(12)

                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                Text("벌칙 완료!")
                                    .fontWeight(.bold)
                                    .foregroundStyle(.green)
                            }
                            .font(.headline)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(.yellow, lineWidth: 2)
                        )
                )
                .padding(.horizontal, 30)

                Spacer()

                // 액션 버튼
                VStack(spacing: 16) {
                    // 재도전 버튼 (벌칙 완료 후 활성화)
                    Button {
                        print("🔄 [PENALTY] 재도전 버튼 클릭")
                        dismiss()
                        onRetry()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("재도전하기")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: penaltySelfie != nil ? [.blue, .purple] : [.gray, .gray.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                    }
                    .disabled(penaltySelfie == nil)
                    .opacity(penaltySelfie != nil ? 1.0 : 0.5)

                    // 포기 버튼
                    Button {
                        print("🏳️ [PENALTY] 포기 버튼 클릭")
                        dismiss()
                        onGiveUp()
                    } label: {
                        HStack {
                            Image(systemName: "xmark")
                            Text("포기하기")
                                .fontWeight(.bold)
                        }
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                        )
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - 미션 히스토리 타임라인 뷰
struct MissionHistoryTimelineView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MissionCompletion.completedAt, order: .reverse) private var completions: [MissionCompletion]

    @State private var showMapView = false

    // 시나리오별로 그룹화된 완료 기록
    var groupedCompletions: [(scenario: TourCourse, missions: [MissionCompletion])] {
        let allCourses = RecommendedCourses.trainCourses + RecommendedCourses.busCourses + RecommendedCourses.carCourses

        // 시나리오 ID별로 그룹화
        var grouped: [UUID: [MissionCompletion]] = [:]
        for completion in completions {
            if grouped[completion.scenarioId] == nil {
                grouped[completion.scenarioId] = []
            }
            grouped[completion.scenarioId]?.append(completion)
        }

        // 코스 정보와 함께 반환
        return grouped.compactMap { scenarioId, missions in
            guard let course = allCourses.first(where: { $0.id == scenarioId }) else { return nil }
            return (course, missions.sorted { $0.completedAt > $1.completedAt })
        }.sorted { $0.missions.first?.completedAt ?? Date.distantPast > $1.missions.first?.completedAt ?? Date.distantPast }
    }

    var totalPoints: Int {
        completions.reduce(0) { $0 + $1.points }
    }

    var totalMissions: Int {
        completions.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 배경
                LinearGradient(
                    colors: [.black, .purple.opacity(0.4), .blue.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 통계 헤더 (항상 표시)
                    VStack(spacing: 16) {
                            HStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 50))
                                    .foregroundStyle(.yellow)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("탐정 활동 기록")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)

                                    Text("당신의 발자취")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.7))
                                }

                                Spacer()
                            }

                            HStack(spacing: 20) {
                                StatBadge(icon: "checkmark.circle.fill", value: "\(totalMissions)", label: "완료한 미션", color: .green)
                                StatBadge(icon: "star.fill", value: "\(totalPoints)", label: "획득 포인트", color: .yellow)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                        )
                        .padding(.horizontal)
                        .padding(.top)

                    // 보기 전환 버튼
                    Picker("보기 모드", selection: $showMapView) {
                        Label("타임라인", systemImage: "list.bullet").tag(false)
                        Label("지도", systemImage: "map.fill").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.vertical, 12)

                    // 타임라인 또는 지도
                    if showMapView {
                        MissionHistoryMapView(completions: completions, groupedCompletions: groupedCompletions)
                    } else {
                        ScrollView {
                            VStack(spacing: 24) {
                                // 타임라인
                                if completions.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "clock.badge.questionmark")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.white.opacity(0.5))

                                Text("아직 완료한 미션이 없습니다")
                                    .font(.headline)
                                    .foregroundStyle(.white.opacity(0.7))

                                Text("첫 번째 미션을 완료하고\n당신의 탐정 활동을 시작하세요!")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.5))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 60)
                        } else {
                            VStack(alignment: .leading, spacing: 24) {
                                ForEach(Array(groupedCompletions.enumerated()), id: \.offset) { index, group in
                                    ScenarioTimelineSection(
                                        scenario: group.scenario,
                                        completions: group.missions,
                                        isFirst: index == 0
                                    )
                                }
                            }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.vertical)
                        }
                    }
                }
            }
            .navigationTitle("미션 히스토리")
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

// MARK: - 미션 마커 데이터 모델
struct MissionMarker: Identifiable {
    let id: UUID
    let mission: Mission
    let completion: MissionCompletion
    let scenario: TourCourse
    let coordinate: CLLocationCoordinate2D
    let color: Color
}

// MARK: - 미션 히스토리 지도 뷰
struct MissionHistoryMapView: View {
    let completions: [MissionCompletion]
    let groupedCompletions: [(scenario: TourCourse, missions: [MissionCompletion])]

    @State private var selectedMission: (mission: Mission, completion: MissionCompletion, scenario: TourCourse)?
    @State private var mapRegion = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 36.019, longitude: 129.343),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        )
    )

    var missionMarkers: [MissionMarker] {
        var markers: [MissionMarker] = []
        let colors: [Color] = [.blue, .purple, .green, .orange, .pink, .red, .cyan]

        for (scenarioIndex, group) in groupedCompletions.enumerated() {
            for completion in group.missions {
                if let mission = group.scenario.missions.first(where: { $0.id.uuidString == completion.missionId }),
                   let place = group.scenario.places.first(where: { $0.name == mission.locationName }) {
                    let marker = MissionMarker(
                        id: completion.id,
                        mission: mission,
                        completion: completion,
                        scenario: group.scenario,
                        coordinate: CLLocationCoordinate2D(
                            latitude: place.latitude,
                            longitude: place.longitude
                        ),
                        color: colors[scenarioIndex % colors.count]
                    )
                    markers.append(marker)
                }
            }
        }
        return markers
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $mapRegion) {
                ForEach(missionMarkers) { marker in
                    Annotation(marker.mission.locationName, coordinate: marker.coordinate) {
                        MissionMarkerView(
                            mission: marker.mission,
                            completion: marker.completion,
                            scenario: marker.scenario,
                            color: marker.color,
                            onTap: {
                                selectedMission = (marker.mission, marker.completion, marker.scenario)
                            }
                        )
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic))

            // 선택된 미션 정보 카드
            if let selected = selectedMission {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button {
                            selectedMission = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .padding(.trailing, 8)
                        .padding(.top, 8)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        // 시나리오 정보
                        Text(selected.scenario.storyTitle)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(.blue.opacity(0.3))
                            )

                        // 미션 정보
                        HStack {
                            Image(systemName: missionIcon(for: selected.mission.type.rawValue))
                                .font(.title)
                                .foregroundStyle(.green)
                                .frame(width: 50)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(selected.mission.locationName)
                                    .font(.headline)
                                    .foregroundStyle(.white)

                                Text(selected.mission.description)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineLimit(2)
                            }

                            Spacer()
                        }

                        Divider()
                            .background(.white.opacity(0.3))

                        // 완료 정보
                        HStack {
                            Label {
                                Text(selected.completion.completedAt, style: .date)
                            } icon: {
                                Image(systemName: "calendar")
                            }
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))

                            Spacer()

                            Label {
                                Text("\(selected.completion.points) pt")
                            } icon: {
                                Image(systemName: "star.fill")
                            }
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        }
                    }
                    .padding()
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                )
                .padding()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onAppear {
            // 첫 번째 미션 위치로 카메라 이동
            if let firstMarker = missionMarkers.first {
                mapRegion = .region(
                    MKCoordinateRegion(
                        center: firstMarker.coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                    )
                )
            }
        }
    }

    private func missionIcon(for type: String) -> String {
        switch type {
        case "arrival": return "mappin.circle.fill"
        case "stamp": return "seal.fill"
        case "photo": return "camera.fill"
        case "quiz": return "questionmark.circle.fill"
        case "restaurant": return "fork.knife"
        default: return "checkmark.circle.fill"
        }
    }
}

// MARK: - 미션 마커 뷰
struct MissionMarkerView: View {
    let mission: Mission
    let completion: MissionCompletion
    let scenario: TourCourse
    let color: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)
                    .shadow(radius: 4)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
            }
        }
    }
}

// MARK: - 통계 뱃지
struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)

                Text(label)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.2))
        )
    }
}

// MARK: - 시나리오 타임라인 섹션
struct ScenarioTimelineSection: View {
    let scenario: TourCourse
    let completions: [MissionCompletion]
    let isFirst: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 시나리오 헤더
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 50, height: 50)

                    Image(systemName: scenario.transportation.icon)
                        .font(.title3)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(scenario.storyTitle)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text(scenario.name)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))

                    HStack(spacing: 12) {
                        Label("\(completions.count) 미션", systemImage: "checkmark.circle")
                            .font(.caption2)
                            .foregroundStyle(.green)

                        let totalPoints = completions.reduce(0) { $0 + $1.points }
                        Label("\(totalPoints) 포인트", systemImage: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }

                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
            )

            // 미션 타임라인
            VStack(spacing: 0) {
                ForEach(Array(completions.enumerated()), id: \.element.id) { index, completion in
                    MissionTimelineItem(
                        completion: completion,
                        scenario: scenario,
                        isLast: index == completions.count - 1
                    )
                }
            }
        }
    }
}

// MARK: - 미션 타임라인 아이템
struct MissionTimelineItem: View {
    let completion: MissionCompletion
    let scenario: TourCourse
    let isLast: Bool

    var mission: Mission? {
        scenario.missions.first { $0.id.uuidString == completion.missionId }
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd HH:mm"
        return formatter.string(from: completion.completedAt)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // 타임라인 인디케이터
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(.green)
                        .frame(width: 20, height: 20)

                    Circle()
                        .fill(.white)
                        .frame(width: 8, height: 8)
                }

                if !isLast {
                    Rectangle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 2)
                        .frame(minHeight: 60)
                }
            }

            // 미션 정보
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    if let mission = mission {
                        Image(systemName: getMissionIcon(mission.type))
                            .font(.caption)
                            .foregroundStyle(.yellow)

                        Text(mission.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                    } else {
                        Text("미션 정보 없음")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.5))
                    }

                    Spacer()

                    Text("+\(completion.points)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(.yellow.opacity(0.2))
                        )
                }

                HStack(spacing: 16) {
                    Label(formattedDate, systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))

                    if let timeTaken = completion.timeTaken {
                        Label("\(timeTaken)분 소요", systemImage: "timer")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(0.1))
            )
        }
        .padding(.bottom, isLast ? 0 : 8)
    }

    private func getMissionIcon(_ type: MissionType) -> String {
        switch type {
        case .stamp: return "camera.fill"
        case .photo: return "photo.fill"
        case .timeLimit: return "timer"
        case .message: return "message.fill"
        case .hidden: return "eye.fill"
        }
    }
}

// MARK: - 클리어 코드 입력 뷰
struct ClearCodeInputView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [PlayerProfile]
    let quest: ActiveQuest
    let course: TourCourse

    @State private var codeInput: String = ""
    @State private var showResult = false
    @State private var isCorrect = false
    @State private var currentTime = Date()

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var player: PlayerProfile? {
        profiles.first
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.black, .indigo.opacity(0.6), .purple.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        VStack(spacing: 16) {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 70))
                                .foregroundStyle(.yellow)

                            Text("시나리오 클리어 코드")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)

                            Text(course.storyTitle)
                                .font(.headline)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        .padding(.top, 40)

                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundStyle(.yellow)
                                Text("수집한 힌트")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }

                            if quest.collectedHints.isEmpty {
                                Text("아직 수집한 힌트가 없습니다.\n미션을 완료하여 힌트를 모으세요!")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.6))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 30)
                            } else {
                                HStack(spacing: 12) {
                                    ForEach(quest.collectedHints, id: \.self) { hint in
                                        Text(hint)
                                            .font(.title)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.white)
                                            .frame(width: 50, height: 50)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(.yellow.opacity(0.3))
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12)
                                                            .stroke(.yellow, lineWidth: 2)
                                                    )
                                            )
                                    }
                                }
                                .frame(maxWidth: .infinity)

                                Text("\(quest.collectedHints.count) / \(course.clearCode.count) 힌트 수집")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                        )
                        .padding(.horizontal)

                        // 코드 입력 횟수 표시
                        if let player = player {
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "number.circle.fill")
                                        .foregroundStyle(.cyan)
                                    Text("남은 입력 횟수")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                    Spacer()
                                    Text("\(player.codeAttempts) / \(player.maxCodeAttempts)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(player.canInputCode ? .cyan : .red)
                                }

                                if player.isRefilling {
                                    VStack(spacing: 8) {
                                        HStack {
                                            Image(systemName: "clock.fill")
                                                .foregroundStyle(.orange)
                                            Text("충전 중...")
                                                .font(.subheadline)
                                                .foregroundStyle(.white.opacity(0.9))
                                        }

                                        Text(formatRefillTime(player.remainingRefillTime))
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.orange)
                                            .monospacedDigit()

                                        ProgressView(value: 1 - (player.remainingRefillTime / (30 * 60)))
                                            .tint(.orange)
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.orange.opacity(0.1))
                                    )
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.ultraThinMaterial)
                            )
                            .padding(.horizontal)
                        }

                        VStack(spacing: 20) {
                            Text("클리어 코드 입력")
                                .font(.headline)
                                .foregroundStyle(.white)

                            TextField("코드를 입력하세요", text: $codeInput)
                                .textFieldStyle(.plain)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.white.opacity(0.1))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(.white.opacity(0.3), lineWidth: 2)
                                        )
                                )
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()

                            Button {
                                checkCode()
                            } label: {
                                HStack {
                                    if let player = player, !player.canInputCode {
                                        Image(systemName: "lock.fill")
                                    }
                                    Text(player?.canInputCode == true ? "확인" : "입력 횟수 없음")
                                }
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(player?.canInputCode == true ? .blue : .gray)
                                )
                            }
                            .disabled(codeInput.isEmpty || player?.canInputCode != true)
                            .opacity((codeInput.isEmpty || player?.canInputCode != true) ? 0.5 : 1.0)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                        )
                        .padding(.horizontal)

                        if showResult {
                            VStack(spacing: 16) {
                                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(isCorrect ? .green : .red)

                                Text(isCorrect ? "시나리오 클리어!" : "코드가 올바르지 않습니다")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)

                                if isCorrect {
                                    Text("축하합니다! 이 시나리오를 완료했습니다.")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.8))
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(isCorrect ? .green.opacity(0.2) : .red.opacity(0.2))
                            )
                            .padding(.horizontal)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("클리어 코드")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
            .onReceive(timer) { _ in
                currentTime = Date()
                player?.checkAndRefillAttempts()
            }
            .onAppear {
                player?.checkAndRefillAttempts()
            }
        }
    }

    private func checkCode() {
        guard let player = player else { return }

        // 입력 횟수 차감
        player.consumeCodeAttempt()
        try? modelContext.save()
        print("🔢 [CODE] 코드 입력 시도, 남은 횟수: \(player.codeAttempts)")

        let trimmedInput = codeInput.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
        isCorrect = trimmedInput == course.clearCode.uppercased()

        withAnimation(.spring()) {
            showResult = true
        }

        if isCorrect {
            // 시나리오 클리어 처리
            completeScenarioAndMoveToNext()

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                dismiss()
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation {
                    showResult = false
                    codeInput = ""
                }
            }
        }
    }

    private func formatRefillTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }

    private func completeScenarioAndMoveToNext() {
        guard let player = player else { return }

        // 현재 시나리오 완료 처리
        quest.questState = "completed"
        player.completedScenarios += 1
        print("🎉 [CLEAR] 시나리오 클리어! 코드: \(course.clearCode)")
        print("🎉 [CLEAR] 완료한 시나리오 수: \(player.completedScenarios)")

        // 플레이어의 선호 교통수단 확인
        let transportationType: TourCourse.TransportationType
        if let preferredTransportation = player.preferredTransportation,
           let type = TourCourse.TransportationType(rawValue: preferredTransportation) {
            transportationType = type
        } else {
            transportationType = .train
        }

        // 해당 교통수단의 코스 목록 가져오기
        let allCourses: [TourCourse]
        switch transportationType {
        case .train:
            allCourses = RecommendedCourses.trainCourses
        case .bus:
            allCourses = RecommendedCourses.busCourses
        case .car:
            allCourses = RecommendedCourses.carCourses
        case .other:
            allCourses = RecommendedCourses.trainCourses
        }

        // 현재 코스의 인덱스 찾기
        if let currentIndex = allCourses.firstIndex(where: { $0.id.uuidString == quest.courseId }) {
            let nextIndex = currentIndex + 1

            if nextIndex < allCourses.count {
                // 다음 시나리오가 있음
                let nextCourse = allCourses[nextIndex]
                print("➡️ [NEXT] 다음 시나리오로 이동: \(nextCourse.name)")

                // 새로운 퀘스트 생성
                let newQuest = ActiveQuest(playerId: player.id, courseId: nextCourse.id.uuidString)
                modelContext.insert(newQuest)

                // 현재 퀘스트 삭제 (또는 보관)
                modelContext.delete(quest)

                try? modelContext.save()
                print("✅ [NEXT] 새 시나리오 시작: \(nextCourse.storyTitle)")
            } else {
                // 모든 시나리오 완료
                print("🎊 [COMPLETE] 모든 시나리오를 완료했습니다!")
                try? modelContext.save()
            }
        } else {
            // 현재 코스를 찾을 수 없음 - 그냥 완료 처리
            try? modelContext.save()
        }
    }
}

#Preview {
    ActiveQuestView()
        .modelContainer(for: [PlayerProfile.self, ActiveQuest.self], inMemory: true)
}
