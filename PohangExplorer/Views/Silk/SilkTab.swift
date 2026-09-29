import SwiftUI

struct SilkTab: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router
    @State private var rendered: UIImage?

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.journey.ritualAt != nil {
                    woven
                } else {
                    loom
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("비단")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let rendered, store.journey.ritualAt != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: Image(uiImage: rendered),
                                  preview: SharePreview("나의 영일 비단", image: Image(uiImage: rendered))) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel("비단 공유")
                    }
                }
            }
        }
    }

    // MARK: 짜인 비단

    private var woven: some View {
        let data = SilkData.make(from: store.journey)
        return VStack(spacing: 20) {
            SilkCanvas(data: data)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
            Text("내가 넣은 것만으로 짜여서, 누구의 비단과도 같지 않아요.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let rendered {
                ShareLink(item: Image(uiImage: rendered),
                          preview: SharePreview("나의 영일 비단", image: Image(uiImage: rendered))) {
                    Label("비단 저장·공유", systemImage: "square.and.arrow.up")
                        .modifier(ActionButtonStyle(prominent: true))
                }
                .frame(maxWidth: SilkCanvas.width)
            }
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .task(id: store.journey.traces.count) { render(data) }
    }

    private func render(_ data: SilkData) {
        let renderer = ImageRenderer(content: SilkCanvas(data: data))
        renderer.scale = 3
        rendered = renderer.uiImage
    }

    // MARK: 짜기 전

    private var loom: some View {
        VStack(spacing: 24) {
            LoomView(order: store.journey.visitOrder)
                .frame(height: 260)
                .padding(.horizontal, 32)

            VStack(spacing: 8) {
                Text("비단은 호미곶에서 해가 뜰 때 짜여요.")
                    .font(.headline)
                Text("걸어온 순서대로 실이 걸리고 있어요.\n안 간 곳은 아직 짜지 않은 실로 남아요.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if store.journey.flickerAt != nil {
                Button {
                    router.showFlicker = true
                } label: {
                    Label("첫 재생 다시 보기", systemImage: "sun.max")
                        .modifier(ActionButtonStyle(prominent: false))
                }
                .padding(.horizontal, 32)
            }
        }
        .padding(.vertical, 32)
    }
}

/// 베틀. 완성한 지점의 실이 순서대로 팽팽히 걸리고, 나머지는 느슨하게 늘어져 있다.
private struct LoomView: View {
    let order: [NodeID]

    var body: some View {
        let unwoven = NodeID.independent.filter { !order.contains($0) }
        Canvas { context, size in
            let total = NodeID.independent.count
            let step = size.width / CGFloat(total + 1)
            // 위아래 빔
            for y in [CGFloat(4), size.height - 4] {
                context.fill(Path(roundedRect: CGRect(x: 0, y: y - 4, width: size.width, height: 8), cornerRadius: 4),
                             with: .color(Theme.gold.opacity(0.7)))
            }
            for (index, node) in order.enumerated() {
                let x = CGFloat(index + 1) * step
                var path = Path()
                path.move(to: CGPoint(x: x, y: 8))
                path.addLine(to: CGPoint(x: x, y: size.height - 8))
                context.stroke(path, with: .color(Theme.thread(node)), lineWidth: 3)
            }
            for index in unwoven.indices {
                let x = CGFloat(order.count + index + 1) * step
                var path = Path()
                path.move(to: CGPoint(x: x, y: 8))
                path.addCurve(to: CGPoint(x: x + 4, y: size.height * 0.55),
                              control1: CGPoint(x: x + 10, y: size.height * 0.2),
                              control2: CGPoint(x: x - 10, y: size.height * 0.4))
                context.stroke(path, with: .color(.secondary.opacity(0.5)),
                               style: StrokeStyle(lineWidth: 1.2, dash: [4, 4]))
            }
        }
        .accessibilityLabel("걸린 실과 아직 짜지 않은 실")
    }
}
