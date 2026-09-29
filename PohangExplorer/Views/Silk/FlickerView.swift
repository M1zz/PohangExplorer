import SwiftUI

/// 3단 깜빡임. 새 연출이 아니라, 내가 남긴 흔적 세 개의 첫 재생이다.
struct FlickerView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var step = -1
    @State private var sunOpacity = 1.0

    private var traces: [Trace] {
        store.journey.visitOrder.prefix(JourneyStore.flickerThreshold).compactMap { node in
            Catalog.node(node).slots.lazy.compactMap { store.journey.latest(node, $0.id) }.first
        }
    }

    var body: some View {
        ZStack {
            Theme.ink.ignoresSafeArea()

            switch step {
            case -1:
                Circle()
                    .fill(RadialGradient(colors: [Theme.gold, Theme.dawn], center: .center, startRadius: 4, endRadius: 90))
                    .frame(width: 160, height: 160)
                    .opacity(sunOpacity)
                    .shadow(color: Theme.dawn.opacity(sunOpacity), radius: 40)
            case 0..<traces.count:
                let trace = traces[step]
                VStack(spacing: 20) {
                    Text("— \(Catalog.node(trace.node).silkName)")
                        .font(.system(.subheadline, design: .serif))
                        .foregroundStyle(Theme.thread(trace.node))
                    TraceBubble(trace: trace)
                        .frame(maxWidth: 300)
                    Text(Catalog.node(trace.node).name)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .id(step)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            default:
                VStack(spacing: 24) {
                    Text("{name}님이 걸어온 길이\n처음으로 이어졌어요.".replacingOccurrences(of: "{name}", with: store.journey.playerName))
                        .font(.system(.title3, design: .serif))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                    Button("대화로 돌아가기") { dismiss() }
                        .buttonStyle(.borderedProminent)
                }
                .transition(.opacity)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { advance() }
        .task { await play() }
        .accessibilityAction(named: "다음") { advance() }
    }

    private func play() async {
        for _ in 0..<2 {
            withAnimation(.easeIn(duration: 0.18)) { sunOpacity = 0.08 }
            Haptics.blink()
            try? await Task.sleep(for: .milliseconds(260))
            withAnimation(.easeOut(duration: 0.5)) { sunOpacity = 1 }
            try? await Task.sleep(for: .milliseconds(700))
        }
        while step < traces.count {
            advance()
            try? await Task.sleep(for: .seconds(3))
        }
    }

    private func advance() {
        guard step < traces.count else { return }
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.6)) { step += 1 }
    }
}
