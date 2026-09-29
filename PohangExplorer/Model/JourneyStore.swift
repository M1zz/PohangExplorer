import CoreLocation
import Foundation
import Observation
import SwiftUI
import UIKit

/// 여정 상태와 대화 진행을 맡는다.
/// 이야기는 순서가 아니라 상태로 흐른다: 어떤 흔적이 몇 개 있는지만 본다.
@MainActor
@Observable
final class JourneyStore {
    private(set) var journey: Journey
    /// 상대가 입력 중인 것처럼 보여줄지.
    private(set) var isTyping = false
    /// 지금 한 글자씩 써지고 있는 메시지와 그 진행.
    private(set) var revealing: UUID?
    private(set) var revealedCount = 0
    private(set) var isCheckingLocation = false

    private var pumping = false
    private let fileURL: URL

    static let flickerThreshold = 3

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Journey", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        fileURL = base.appendingPathComponent("journey.json")
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode(Journey.self, from: data) {
            journey = saved
        } else {
            journey = Journey()
        }
    }

    // MARK: - 조회

    var completedNodes: [NodeID] { journey.visitOrder }

    func isCompleted(_ node: NodeID) -> Bool {
        journey.visitOrder.contains(node)
    }

    /// 입력창에 보여줄 프롬프트. 메시지가 도착하는 중에는 숨긴다.
    var visiblePrompt: Prompt? {
        guard journey.queue.isEmpty, revealing == nil, !isCheckingLocation else { return nil }
        return journey.prompt
    }

    var canHoldRitual: Bool {
        journey.visitOrder.count >= Self.flickerThreshold
    }

    func fill(_ text: String) -> String {
        text.replacingOccurrences(of: "{name}", with: journey.playerName.isEmpty ? "여행자" : journey.playerName)
    }

    // MARK: - 1단 서원

    func bootstrap() {
        if journey.messages.isEmpty && journey.queue.isEmpty {
            enqueue(Script.opening.map(guide))
            journey.prompt = .name
            save()
        }
        pump()
    }

    func submitName(_ raw: String) {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        journey.playerName = name
        post(.player, .text(name))
        enqueue(Script.askWish.map(guide))
        journey.prompt = .wish
        save()
        pump()
    }

    func submitWish(_ raw: String) {
        let wish = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !wish.isEmpty else { return }
        journey.wish = wish
        post(.player, .text(wish))
        enqueue(Script.afterWish.map(guide))
        journey.prompt = .chips([Chip(title: "지도 열기", action: .openMap)])
        save()
        pump()
    }

    // MARK: - 2단 수집

    /// 지도나 칩에서 지점을 고르면 호출된다. 어떤 지점도 다른 지점에 의존하지 않는다.
    func begin(_ id: NodeID) {
        guard journey.wish != nil else {
            enqueue([guide(Script.wishFirst)])
            pump()
            return
        }
        let node = Catalog.node(id)
        journey.activeNode = id
        journey.prompt = nil
        post(.system, .card(.node(id)))

        if id == .homigot {
            guard canHoldRitual else {
                enqueue(Script.homigotNeedsMore.map(guide))
                journey.prompt = .chips([Chip(title: "지도 열기", action: .openMap)])
                finishTurn()
                return
            }
            guard SunClock.isRitualOpen() || DebugFlags.ignoreSunrise else {
                var lines = Script.homigotLocked.map(guide)
                if let sunrise = SunClock.nextSunrise() {
                    lines.append(guide(Script.sunriseNotice(sunrise)))
                    lines.append(ChatMessage(speaker: .system, content: .card(.sunrise(sunrise))))
                }
                enqueue(lines)
                journey.prompt = .chips([
                    Chip(title: "일출 알림 받기", action: .remindSunrise),
                    Chip(title: "지도 열기", action: .openMap),
                ])
                finishTurn()
                return
            }
        }
        save()
        Task { await checkArrival(node) }
    }

    private func checkArrival(_ node: Node) async {
        if DebugFlags.ignoreLocation {
            arrive(node.id)
            return
        }
        isCheckingLocation = true
        let location = await LocationService.shared.currentLocation()
        isCheckingLocation = false

        guard let location else {
            enqueue([guide(Script.noLocation)])
            journey.prompt = arrivalChips(node.id)
            finishTurn()
            return
        }
        let distance = location.distance(from: CLLocation(latitude: node.latitude, longitude: node.longitude))
        if distance <= node.radius {
            arrive(node.id)
        } else {
            enqueue([guide(Script.tooFar(node, meters: distance))])
            journey.prompt = arrivalChips(node.id)
            finishTurn()
        }
    }

    private func arrivalChips(_ id: NodeID) -> Prompt {
        .chips([
            Chip(title: "다시 확인", action: .recheck(id)),
            Chip(title: "현장에 있어요", action: .trustArrival(id)),
            Chip(title: "다른 곳 고르기", action: .openMap),
        ])
    }

    private func arrive(_ id: NodeID) {
        let node = Catalog.node(id)
        journey.activeNode = id

        if id == .homigot {
            enqueue(ritualOpening())
        } else {
            var lines = journey.hasSeenSilk ? node.after : node.before
            if let night = node.nightMission, SunClock.isNight() {
                lines += night
            } else {
                lines += node.mission
            }
            lines += crossReference(id)
            var messages = lines.map(line)
            if isCompleted(id) {
                messages.append(guide(Script.revisit))
            }
            enqueue(messages)
        }
        ask(node, slotAt: 0)
    }

    /// 교차 참조는 보너스로만. 한쪽만 가도 각각 온전히 풀린다.
    private func crossReference(_ id: NodeID) -> [Line] {
        switch id {
        case .chilpo where isCompleted(.yeongildae):
            [Line(speaker: .guide, text: "…그러고 보니 이 문양, 영일대에서 찍은 불빛과 같은 모양이에요. 양쪽을 다 본 사람만 알아요.")]
        case .yeongildae where isCompleted(.chilpo):
            [Line(speaker: .guide, text: "…저 불빛 배열, 칠포리 바위에 새겨진 문양과 닮았어요. 양쪽을 다 본 사람만 알아요.")]
        default:
            []
        }
    }

    private func ask(_ node: Node, slotAt index: Int) {
        let slot = node.slots[index]
        enqueue([guide(slot.prompt)])
        journey.prompt = .trace(node.id, slot.id)
        finishTurn()
    }

    func submit(_ value: TraceValue, node id: NodeID, slot slotID: String) {
        let node = Catalog.node(id)
        guard let index = node.slots.firstIndex(where: { $0.id == slotID }) else { return }
        let trace = Trace(node: id, slot: slotID, value: value)
        journey.traces.append(trace)
        post(.player, .trace(trace.id))
        enqueue([guide(node.slots[index].reaction)])
        advance(node, after: index)
    }

    func skip(node id: NodeID, slot slotID: String) {
        let node = Catalog.node(id)
        guard let index = node.slots.firstIndex(where: { $0.id == slotID }),
              node.slots[index].optional else { return }
        post(.player, .text("이건 넘어갈게요."))
        advance(node, after: index)
    }

    private func advance(_ node: Node, after index: Int) {
        if index + 1 < node.slots.count {
            ask(node, slotAt: index + 1)
        } else if node.id == .homigot {
            completeRitual()
        } else {
            complete(node)
        }
    }

    private func complete(_ node: Node) {
        if !journey.visitOrder.contains(node.id) {
            journey.visitOrder.append(node.id)
        }
        journey.activeNode = nil
        enqueue([guide(node.weaveHint)])

        if journey.flickerAt == nil && journey.visitOrder.count >= Self.flickerThreshold {
            journey.flickerAt = Date()
            enqueue([ChatMessage(speaker: .system, content: .text(Script.flickerSystem))]
                    + Script.flicker.map(guide)
                    + [ChatMessage(speaker: .system, content: .card(.flicker))])
        } else {
            enqueue([guide(Script.afterNode)])
        }
        journey.prompt = .chips(idleChips())
        finishTurn()
    }

    private func idleChips() -> [Chip] {
        var chips = [Chip(title: "지도 열기", action: .openMap)]
        if journey.flickerAt != nil {
            chips.append(Chip(title: "첫 재생 다시 보기", action: .openFlicker))
        }
        if journey.ritualAt != nil {
            chips.append(Chip(title: "비단 보기", action: .openSilk))
        }
        return chips
    }

    // MARK: - 4단 제사

    private func ritualOpening() -> [ChatMessage] {
        var messages = Script.confession.map(guide)
        messages += Script.handPhotos.map { ChatMessage(speaker: .guide, content: .photo($0)) }
        messages.append(guide(Script.leftHand))
        if let wish = journey.wish {
            messages.append(guide("“\(wish)”"))
        }
        if case let .text(words)? = journey.latest(.jukdo, "words")?.value {
            messages.append(guide("시장에서 받아 온 목소리로 {name}님을 불러요."))
            messages.append(ChatMessage(speaker: .voice("죽도시장 상인"), content: .text(fill("“\(words)”"))))
            if case let .audio(file, duration, levels)? = journey.latest(.jukdo, "voice")?.value {
                messages.append(ChatMessage(speaker: .voice("죽도시장 상인"), content: .audio(file: file, duration: duration, levels: levels)))
            }
        }
        if case let .ordering(order)? = journey.latest(.yeonohrang, "order")?.value {
            messages.append(guide("{name}님의 설화를 읽을게요."))
            let myth = order.compactMap { Catalog.storyCards[safe: $0] }.joined(separator: "\n")
            messages.append(guide(myth))
        }
        if case let .form(fields)? = journey.latest(.steelworks, "notebook")?.value,
           let temperature = fields["temperature"].flatMap({ Int($0) }) {
            messages.append(guide(Script.fireLine(temperature: temperature)))
        }
        if case let .audio(file, duration, levels)? = journey.latest(.bogyeongsa, "water")?.value {
            messages.append(guide("열두 폭포에서 얻은 물소리를 깔아둘게요."))
            messages.append(ChatMessage(speaker: .guide, content: .audio(file: file, duration: duration, levels: levels)))
        } else {
            messages.append(guide("파도 소리가 들려요. 그걸로 충분해요."))
        }
        if case let .form(fields)? = journey.latest(.guryongpo, "letter")?.value,
           let reply = fields["reply"], !reply.isEmpty {
            let recipient = fields["recipient"].flatMap { $0.isEmpty ? nil : $0 } ?? "그 사람"
            messages.append(guide("구룡포에서 쓴 답장도 부칠게요. \(recipient)에게."))
            messages.append(guide("“\(reply)”"))
        }
        messages.append(guide("해가 뜨기 직전이에요. 가장 어두운 순간이에요."))
        if case let .text(sea)? = journey.latest(.igari, "sea")?.value {
            messages.append(guide("“\(sea)”"))
        }
        return messages
    }

    private func completeRitual() {
        journey.activeNode = nil
        journey.ritualAt = Date()
        enqueue([
            guide(Script.ending(choice: journey.latest(.oeosa, "choice")?.value)),
            ChatMessage(speaker: .system, content: .text(Script.woven)),
            ChatMessage(speaker: .system, content: .card(.silk)),
            guide(Script.afterRitual),
        ])
        journey.prompt = .chips(idleChips())
        finishTurn()
    }

    // MARK: - 칩

    /// 화면 이동이 필요한 칩은 `Router`가 처리하고, 이야기 쪽 동작만 여기서 한다.
    func handle(_ action: ChipAction) {
        switch action {
        case let .recheck(id):
            post(.player, .text("다시 확인해줘요."))
            journey.prompt = nil
            save()
            Task { await checkArrival(Catalog.node(id)) }
        case let .trustArrival(id):
            post(.player, .text("지금 현장에 있어요."))
            enqueue([guide(Script.trusted)])
            arrive(id)
        case .remindSunrise:
            guard let sunrise = SunClock.nextSunrise() else { return }
            Task {
                if await SunriseReminder.schedule(for: sunrise) {
                    enqueue([guide(Script.reminderSet)])
                } else {
                    enqueue([guide("알림 권한이 꺼져 있어요. 설정에서 켜주면 알려드릴게요.")])
                }
                journey.prompt = .chips([Chip(title: "지도 열기", action: .openMap)])
                finishTurn()
            }
        case .openMap, .openSilk, .openFlicker:
            break
        }
    }

    // MARK: - 초기화

    func reset() {
        AudioPlayer.shared.stop()
        MediaStore.removeAll()
        SunriseReminder.cancel()
        journey = Journey()
        isTyping = false
        save()
        bootstrap()
    }

    // MARK: - 메시지 큐

    private func guide(_ text: String) -> ChatMessage {
        ChatMessage(speaker: .guide, content: .text(fill(text)))
    }

    private func line(_ line: Line) -> ChatMessage {
        if let photo = line.photo {
            return ChatMessage(speaker: line.speaker, content: .photo(photo))
        }
        return ChatMessage(speaker: line.speaker, content: .text(fill(line.text)))
    }

    /// 즉시 대화에 올린다 (플레이어 말, 시스템 카드).
    private func post(_ speaker: Speaker, _ content: ChatMessage.Content) {
        // 앞선 대사가 남아 있으면 순서가 섞이지 않게 먼저 모두 내보낸다.
        flushQueue()
        if speaker == .player { Haptics.send() }
        withAnimation(Self.arrival) {
            journey.messages.append(ChatMessage(speaker: speaker, content: content))
        }
    }

    /// 메시지 칸의 글자 수. 써지는 중이 아니면 nil(전부 보임).
    func visibleCount(for id: UUID) -> Int? {
        revealing == id ? revealedCount : nil
    }

    /// 대화를 탭하면 지금 쓰고 있는 문장을 바로 끝낸다.
    func hurry() {
        revealing = nil
    }

    private func enqueue(_ messages: [ChatMessage]) {
        journey.queue.append(contentsOf: messages)
    }

    private func finishTurn() {
        save()
        pump()
    }

    private func flushQueue() {
        journey.messages.append(contentsOf: journey.queue)
        journey.queue.removeAll()
        isTyping = false
        revealing = nil
    }

    private static let arrival = Animation.spring(duration: 0.32, bounce: 0.18)

    /// 대기열의 메시지를 하나씩 도착시킨다.
    /// 잠깐 "입력 중"을 보여준 뒤 말풍선을 띄우고, 글자를 한 자씩 채운다.
    private func pump() {
        guard !pumping else { return }
        pumping = true
        Task {
            defer { pumping = false; isTyping = false; revealing = nil }
            while let next = journey.queue.first {
                isTyping = true
                try? await Task.sleep(for: .milliseconds(Self.thinking(for: next)))
                guard journey.queue.first?.id == next.id else { continue }
                journey.queue.removeFirst()
                var delivered = next
                delivered.date = Date()
                isTyping = false

                let typed = Self.typedText(delivered)
                if typed != nil { revealing = delivered.id; revealedCount = 0 }
                withAnimation(Self.arrival) { journey.messages.append(delivered) }
                save()
                Haptics.arrive(delivered)

                if let typed { await type(typed, id: delivered.id) }
                // 문장 사이 호흡
                try? await Task.sleep(for: .milliseconds(journey.queue.isEmpty ? 0 : 280))
            }
        }
    }

    private func type(_ text: String, id: UUID) async {
        let characters = Array(text)
        // 긴 문장은 빠르게: 한 글자 38ms, 한 문장 최대 약 1.9초.
        let perCharacter = max(12, min(38, 1900 / max(1, characters.count)))
        for index in characters.indices {
            guard revealing == id else { return }
            revealedCount = index + 1
            if !characters[index].isWhitespace && index % 2 == 0 {
                Haptics.keystroke()
            }
            let pause = ".,?!…".contains(characters[index]) ? perCharacter * 4 : perCharacter
            try? await Task.sleep(for: .milliseconds(pause))
        }
        if revealing == id { revealing = nil }
    }

    /// 타이핑으로 보여줄 글. 상대가 보내는 글만, 동작 줄이기가 꺼져 있을 때만.
    private static func typedText(_ message: ChatMessage) -> String? {
        guard !UIAccessibility.isReduceMotionEnabled,
              case let .text(text) = message.content else { return nil }
        switch message.speaker {
        case .guide, .voice: return text
        case .player, .system: return nil
        }
    }

    /// "입력 중"을 보여주는 시간. 글자는 이어서 써지므로 짧게 둔다.
    private static func thinking(for message: ChatMessage) -> Int {
        switch message.content {
        case let .text(text): min(900, 380 + text.count * 6)
        case .card: 600
        case .photo: 1000
        default: 700
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(journey)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            assertionFailure("여정을 저장하지 못했어요: \(error)")
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

/// 개발용 스위치. 릴리즈 빌드에서는 항상 꺼져 있다.
enum DebugFlags {
    static var ignoreSunrise: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "debug.ignoreSunrise")
        #else
        false
        #endif
    }

    static var ignoreLocation: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "debug.ignoreLocation")
        #else
        false
        #endif
    }
}
