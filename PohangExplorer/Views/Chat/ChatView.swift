import SwiftUI

struct ChatView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router

    private var messages: [ChatMessage] { store.journey.messages }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
                            MessageRow(
                                message: message,
                                startsRun: index == 0 || messages[index - 1].speaker != message.speaker
                            )
                            .id(message.id)
                            .transition(.asymmetric(
                                insertion: .scale(scale: 0.92, anchor: message.speaker == .player ? .bottomTrailing : .bottomLeading)
                                    .combined(with: .opacity),
                                removal: .identity
                            ))
                        }
                        if store.isTyping || store.isCheckingLocation {
                            TypingRow(checkingLocation: store.isCheckingLocation)
                                .id("typing")
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                }
                .defaultScrollAnchor(.bottom)
                .scrollDismissesKeyboard(.interactively)
                .simultaneousGesture(TapGesture().onEnded { store.hurry() })
                .onChange(of: messages.count) { scrollToEnd(proxy) }
                .onChange(of: store.isTyping) { scrollToEnd(proxy) }
                .onChange(of: store.visiblePrompt) { scrollToEnd(proxy) }
            }
            .background(Theme.chatBackground)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ComposerView()
            }
            .navigationTitle(Script.guideName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text(Script.guideName).font(.headline)
                        Text(store.isTyping || store.revealing != nil ? "입력 중…" : "영일현 · 해를 지켜보는 사람")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .contentTransition(.opacity)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        router.showSettings = true
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("설정")
                }
            }
        }
    }

    private func scrollToEnd(_ proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.25)) {
            if store.isTyping || store.isCheckingLocation {
                proxy.scrollTo("typing", anchor: .bottom)
            } else if let last = messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - 말풍선

/// 한 글자씩 써지는 글. 아직 안 쓴 글자는 투명하게 두어
/// 말풍선 크기와 줄바꿈이 처음부터 고정된다(글이 써지며 튀지 않는다).
struct TypewriterText: View {
    let text: String
    /// nil이면 전부 보인다.
    let visible: Int?

    var body: some View {
        Text(attributed)
            .animation(nil, value: visible)
    }

    private var attributed: AttributedString {
        var result = AttributedString(text)
        guard let visible, visible < text.count else { return result }
        let start = result.characters.index(result.startIndex, offsetBy: visible)
        result[start..<result.endIndex].foregroundColor = .clear
        return result
    }
}

struct MessageRow: View {
    let message: ChatMessage
    let startsRun: Bool

    var body: some View {
        switch message.speaker {
        case .player:
            HStack {
                Spacer(minLength: 56)
                PlayerContent(content: message.content)
            }
            .padding(.top, startsRun ? 10 : 0)
        case .guide:
            IncomingRow(id: message.id, name: Script.guideName, avatar: "日", tint: Theme.dawn,
                        bubble: Theme.guideBubble, serif: false,
                        content: message.content, startsRun: startsRun)
        case let .voice(name):
            IncomingRow(id: message.id, name: name, avatar: "書", tint: Theme.gold,
                        bubble: Theme.voiceBubble, serif: true,
                        content: message.content, startsRun: startsRun)
        case .system:
            SystemRow(content: message.content)
                .padding(.vertical, 10)
        }
    }
}

private struct IncomingRow: View {
    @Environment(JourneyStore.self) private var store
    let id: UUID
    let name: String
    let avatar: String
    let tint: Color
    let bubble: Color
    let serif: Bool
    let content: ChatMessage.Content
    let startsRun: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Group {
                if startsRun {
                    Text(avatar)
                        .font(.system(size: 16, weight: .semibold, design: .serif))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(tint.gradient, in: Circle())
                        .accessibilityHidden(true)
                } else {
                    Color.clear.frame(width: 34, height: 1)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                if startsRun {
                    Text(name).font(.caption).foregroundStyle(.secondary)
                }
                switch content {
                case let .text(text):
                    TypewriterText(text: text, visible: store.visibleCount(for: id))
                        .font(serif ? .system(.body, design: .serif).italic() : .body)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 9)
                        .background(bubble, in: BubbleShape(incoming: true))
                        .textSelection(.enabled)
                case let .audio(file, duration, levels):
                    AudioBubble(file: file, duration: duration, levels: levels, tint: tint, incoming: true)
                case let .photo(asset):
                    PhotoBubble(asset: asset)
                default:
                    EmptyView()
                }
            }
            Spacer(minLength: 40)
        }
        .padding(.top, startsRun ? 10 : 0)
        .accessibilityElement(children: .combine)
    }
}

private struct PlayerContent: View {
    @Environment(JourneyStore.self) private var store
    let content: ChatMessage.Content

    var body: some View {
        switch content {
        case let .text(text):
            PlayerText(text: text)
        case let .trace(id):
            if let trace = store.journey.trace(id: id) {
                TraceBubble(trace: trace)
            }
        case let .audio(file, duration, levels):
            AudioBubble(file: file, duration: duration, levels: levels, tint: .white, incoming: false)
        case .card, .photo:
            EmptyView()
        }
    }
}

struct PlayerText: View {
    let text: String

    var body: some View {
        Text(text)
            .foregroundStyle(.white)
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .background(Theme.dawn, in: BubbleShape(incoming: false))
            .textSelection(.enabled)
    }
}

struct BubbleShape: Shape {
    let incoming: Bool

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 18
        let small: CGFloat = 6
        return Path(roundedRect: rect, cornerRadii: RectangleCornerRadii(
            topLeading: incoming ? small : radius,
            bottomLeading: radius,
            bottomTrailing: radius,
            topTrailing: incoming ? radius : small
        ))
    }
}

private struct SystemRow: View {
    @Environment(Router.self) private var router
    @Environment(JourneyStore.self) private var store
    let content: ChatMessage.Content

    var body: some View {
        HStack {
            Spacer()
            switch content {
            case let .text(text):
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.quaternary.opacity(0.5), in: Capsule())
            case let .card(card):
                cardView(card)
            default:
                EmptyView()
            }
            Spacer()
        }
    }

    @ViewBuilder
    private func cardView(_ card: Card) -> some View {
        switch card {
        case let .node(id):
            let node = Catalog.node(id)
            VStack(spacing: 2) {
                Text("— \(node.silkName)")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(Theme.thread(id))
                Text(node.name).font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .overlay(Capsule().stroke(Theme.thread(id).opacity(0.5)))
        case .flicker:
            Button {
                router.showFlicker = true
            } label: {
                Label("첫 재생 보기", systemImage: "sun.max.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Theme.ink, in: Capsule())
                    .foregroundStyle(Theme.gold)
            }
        case .silk:
            Button {
                router.tab = .silk
            } label: {
                VStack(spacing: 6) {
                    SilkThumbnail()
                    Text("나의 비단 보기").font(.subheadline.weight(.semibold))
                }
                .padding(12)
                .background(Theme.guideBubble, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
        case let .sunrise(date):
            VStack(spacing: 4) {
                Image(systemName: "sunrise.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.dawn)
                Text("호미곶 일출").font(.caption).foregroundStyle(.secondary)
                Text(date, format: .dateTime.month().day().hour().minute())
                    .font(.headline.monospacedDigit())
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(Theme.guideBubble, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

private struct TypingRow: View {
    let checkingLocation: Bool
    @State private var phase = 0.0

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Color.clear.frame(width: 34, height: 1)
            if checkingLocation {
                Label("위치를 확인하는 중", systemImage: "location.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 9)
                    .background(Theme.guideBubble, in: BubbleShape(incoming: true))
            } else {
                HStack(spacing: 4) {
                    ForEach(0..<3) { index in
                        Circle()
                            .frame(width: 7, height: 7)
                            .opacity(0.3 + 0.7 * abs(sin(phase + Double(index) * 0.6)))
                    }
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Theme.guideBubble, in: BubbleShape(incoming: true))
                .onAppear {
                    withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                        phase = .pi
                    }
                }
            }
            Spacer()
        }
        .padding(.top, 6)
        .accessibilityLabel(checkingLocation ? "위치를 확인하는 중" : "일관이 입력 중")
    }
}
