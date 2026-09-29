import SwiftUI

/// 흔적을 엮은 비단 한 장. 세로로 길어서 그대로 저장·공유할 수 있다.
/// 위 끝에 서원 문장, 아래 끝에 일출 사진이 맞물린다. 등급은 없고 무늬만 다르다.
struct SilkCanvas: View {
    let data: SilkData
    static let width: CGFloat = 360

    private let ink = Theme.ink

    var body: some View {
        VStack(spacing: 0) {
            header
            ForEach(Array(data.order.enumerated()), id: \.element) { index, node in
                band(node, index: index)
            }
            if data.unwovenCount > 0 {
                UnwovenFringe(count: data.unwovenCount)
                    .frame(height: 64)
            }
            footer
        }
        .frame(width: Self.width)
        .background { background }
        .overlay { border }
        .clipped()
        .environment(\.colorScheme, .light)
    }

    // MARK: 바탕

    private var background: some View {
        ZStack {
            Theme.silk
            if let panorama = data.panorama {
                // 사진이 비단 크기를 바꾸지 않도록 빈 틀 위에 얹는다.
                Color.clear.overlay {
                    Image(uiImage: panorama)
                        .resizable()
                        .scaledToFill()
                        .saturation(0.55)
                        .opacity(0.32)
                }
                .clipped()
            } else {
                // 바탕 사진이 없으면 빈 하늘
                LinearGradient(colors: [Color(hex: "DCE6EE"), Theme.silk], startPoint: .top, endPoint: .bottom)
                    .opacity(0.8)
            }
            WarpThreads(colors: data.order.map(Theme.thread))
        }
    }

    // MARK: 머리 · 발

    private var header: some View {
        VStack(spacing: 14) {
            Text("迎\n日")
                .font(.system(size: 15, weight: .bold, design: .serif))
                .multilineTextAlignment(.center)
                .lineSpacing(-2)
                .foregroundStyle(.white)
                .frame(width: 30, height: 48)
                .background(Theme.dawn, in: RoundedRectangle(cornerRadius: 3))
            if let wish = data.wish {
                Text("“\(wish)”")
                    .font(.system(size: 21, weight: .semibold, design: .serif))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(data.name.isEmpty ? "나의 비단" : "\(data.name)의 비단")
                .font(.system(size: 12, design: .serif))
                .foregroundStyle(ink.opacity(0.6))
        }
        .padding(.horizontal, 36)
        .padding(.top, 40)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        VStack(spacing: 12) {
            if let sunrise = data.sunrise {
                Image(uiImage: sunrise)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Self.width - 72, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Theme.gold.opacity(0.6), lineWidth: 1))
            } else {
                Circle()
                    .fill(Theme.dawn.gradient)
                    .frame(width: 64, height: 64)
                    .opacity(0.35)
            }
            Text(footerLine)
                .font(.system(size: 12, design: .serif))
                .foregroundStyle(ink.opacity(0.7))
        }
        .padding(.top, 24)
        .padding(.bottom, 40)
        .frame(maxWidth: .infinity)
    }

    private var footerLine: String {
        let date = (data.ritualAt ?? Date()).formatted(.dateTime.year().month().day().locale(Locale(identifier: "ko_KR")))
        return "호미곶 · \(date)"
    }

    // MARK: 테두리

    @ViewBuilder
    private var border: some View {
        if let sketch = data.sketch {
            SketchBorder(sketch: sketch)
        } else {
            Rectangle()
                .strokeBorder(Theme.gold.opacity(0.5), lineWidth: 1)
                .padding(10)
        }
    }

    // MARK: 띠

    @ViewBuilder
    private func band(_ node: NodeID, index: Int) -> some View {
        let color = Theme.thread(node)
        VStack(spacing: 10) {
            WeaveStripe(color: color, density: index + 2)
                .frame(height: 8)
            bandContent(node, color: color)
                .padding(.horizontal, 40)
            Text("— \(Catalog.node(node).silkName)")
                .font(.system(size: 10, design: .serif))
                .foregroundStyle(color)
        }
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private func bandContent(_ node: NodeID, color: Color) -> some View {
        switch node {
        case .jukdo:
            if let words = data.merchantWords {
                serif("“\(words)”", size: 17)
            }
        case .spacewalk:
            if let steps = data.steps {
                VStack(spacing: 0) {
                    Text("\(steps)")
                        .font(.system(size: 40, weight: .ultraLight, design: .serif).monospacedDigit())
                    Text("계단").font(.system(size: 11, design: .serif))
                }
                .foregroundStyle(ink)
            }
        case .yeongildae:
            GoldThread(points: data.lightPoints)
                .frame(height: 80)
        case .canal:
            if let handwriting = data.handwriting {
                HStack(spacing: 6) {
                    Image(uiImage: handwriting).resizable().scaledToFit()
                    Image(uiImage: handwriting).resizable().scaledToFit()
                        .scaleEffect(x: -1, y: 1)
                }
                .frame(height: 70)
                .opacity(0.85)
            }
        case .steelworks:
            VStack(spacing: 6) {
                RedThread(temperature: data.temperature ?? 1200)
                    .frame(height: 56)
                let parts = [
                    data.notebook["temperature"].map { "\($0)℃" },
                    data.notebook["year"],
                    data.notebook["steps"].map { "\($0)단계" },
                ].compactMap { $0 }
                if !parts.isEmpty {
                    serif(parts.joined(separator: "  ·  "), size: 12)
                }
            }
        case .yeonohrang:
            VStack(alignment: .leading, spacing: 5) {
                ForEach(Array(data.myth.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        case .oeosa:
            if let choice = data.choice {
                serif(choice, size: 16).italic()
            }
        case .guryongpo:
            VStack(spacing: 4) {
                if let recipient = data.letterRecipient {
                    Text("\(recipient)에게")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(ink.opacity(0.6))
                }
                if let reply = data.letterReply {
                    serif("“\(reply)”", size: 15)
                }
            }
        case .chilpo:
            if let sketch = data.sketch {
                Image(uiImage: sketch)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 64)
            }
        case .igari:
            if let sea = data.sea {
                serif(sea, size: 16)
            }
        case .bogyeongsa:
            Waveform(levels: data.waterLevels)
                .foregroundStyle(color)
                .frame(height: 36)
        case .homigot:
            EmptyView()
        }
    }

    private func serif(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size, design: .serif))
            .multilineTextAlignment(.center)
            .foregroundStyle(ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - 무늬 요소

/// 세로 날실. 흔적을 완성한 순서대로 왼쪽부터 걸린다.
private struct WarpThreads: View {
    let colors: [Color]

    var body: some View {
        Canvas { context, size in
            guard !colors.isEmpty else { return }
            let inset: CGFloat = 22
            let step = (size.width - inset * 2) / CGFloat(max(1, colors.count - 1))
            for (index, color) in colors.enumerated() {
                let x = colors.count == 1 ? size.width / 2 : inset + CGFloat(index) * step
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(path, with: .color(color.opacity(0.22)), lineWidth: 1.5)
            }
        }
    }
}

/// 띠 머리의 짜임. 순서(몇 번째로 짰는지)에 따라 촘촘함이 달라진다.
private struct WeaveStripe: View {
    let color: Color
    let density: Int

    var body: some View {
        Canvas { context, size in
            let teeth = CGFloat(density * 6)
            let step = size.width / teeth
            var path = Path()
            path.move(to: CGPoint(x: 0, y: size.height))
            for index in 0..<Int(teeth) {
                let x = CGFloat(index) * step
                path.addLine(to: CGPoint(x: x + step / 2, y: 0))
                path.addLine(to: CGPoint(x: x + step, y: size.height))
            }
            context.stroke(path, with: .color(color.opacity(0.55)), lineWidth: 1)
        }
    }
}

/// 불빛 사진의 광점을 잇는 금실.
private struct GoldThread: View {
    let points: [CGPoint]

    var body: some View {
        Canvas { context, size in
            let mapped = points.isEmpty
                ? [CGPoint(x: 0, y: size.height / 2), CGPoint(x: size.width, y: size.height / 2)]
                : points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            var path = Path()
            path.move(to: CGPoint(x: 0, y: mapped[0].y))
            for point in mapped {
                let last = path.currentPoint ?? point
                let mid = CGPoint(x: (last.x + point.x) / 2, y: (last.y + point.y) / 2)
                path.addQuadCurve(to: mid, control: last)
                path.addLine(to: point)
            }
            path.addLine(to: CGPoint(x: size.width, y: mapped.last!.y))
            context.stroke(path, with: .color(Theme.gold.opacity(0.35)), lineWidth: 7)
            context.stroke(path, with: .color(Theme.gold), lineWidth: 2)
            for point in mapped where !points.isEmpty {
                context.fill(Path(ellipseIn: CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6)),
                             with: .color(Theme.gold))
            }
        }
    }
}

/// 적은 온도만큼 출렁이는 붉은 실.
private struct RedThread: View {
    let temperature: Int

    var body: some View {
        Canvas { context, size in
            let clamped = Double(min(max(temperature, 200), 2000))
            let room = Double(size.height) / 2 - 6
            let amplitude = 4 + (clamped - 200) / 1800 * room
            let waves = 3 + clamped / 500
            var path = Path()
            for step in 0...120 {
                let t = Double(step) / 120
                let y = Double(size.height) / 2 + amplitude * sin(t * .pi * 2 * waves)
                let point = CGPoint(x: t * Double(size.width), y: y)
                if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            context.stroke(path, with: .color(Color(hex: "C8452F")), lineWidth: 2.5)
        }
    }
}

/// 아직 짜지 않은 실. 결핍이 아니라 여백이다.
private struct UnwovenFringe: View {
    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            Canvas { context, size in
                let step = size.width / CGFloat(count + 1)
                for index in 1...count {
                    let x = CGFloat(index) * step
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addCurve(to: CGPoint(x: x + CGFloat(index % 2 == 0 ? 6 : -6), y: size.height),
                                  control1: CGPoint(x: x + 8, y: size.height * 0.35),
                                  control2: CGPoint(x: x - 8, y: size.height * 0.7))
                    context.stroke(path, with: .color(Theme.ink.opacity(0.22)),
                                   style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                }
            }
            .padding(.horizontal, 40)
            Text("아직 짜지 않은 실")
                .font(.system(size: 10, design: .serif))
                .foregroundStyle(Theme.ink.opacity(0.4))
        }
    }
}

/// 칠포리 스케치를 양쪽 테두리로 반복한다.
private struct SketchBorder: View {
    let sketch: UIImage

    var body: some View {
        Canvas { context, size in
            let image = context.resolve(Image(uiImage: sketch))
            let side: CGFloat = 20
            var y: CGFloat = 24
            context.opacity = 0.3
            while y < size.height - side {
                context.draw(image, in: CGRect(x: 6, y: y, width: side, height: side))
                context.draw(image, in: CGRect(x: size.width - side - 6, y: y, width: side, height: side))
                y += side + 40
            }
        }
    }
}

/// 대화방 카드에 보이는 작은 비단 미리보기.
struct SilkThumbnail: View {
    @Environment(JourneyStore.self) private var store

    var body: some View {
        HStack(spacing: 2) {
            ForEach(store.journey.visitOrder) { node in
                Theme.thread(node)
            }
        }
        .frame(width: 120, height: 150)
        .overlay(alignment: .bottom) {
            Circle().fill(Theme.dawn).frame(width: 26).offset(y: -18)
        }
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.gold.opacity(0.6)))
    }
}
