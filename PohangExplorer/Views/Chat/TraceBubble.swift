import SwiftUI

/// 플레이어가 남긴 흔적을 말풍선으로 보여준다.
struct TraceBubble: View {
    let trace: Trace

    private var slot: TraceSlot? {
        Catalog.node(trace.node).slots.first { $0.id == trace.slot }
    }

    var body: some View {
        switch trace.value {
        case let .text(text):
            PlayerText(text: text)
        case let .number(value):
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(value)")
                    .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
                if case let .number(unit)? = slot?.kind {
                    Text(unit).font(.caption)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.dawn, in: BubbleShape(incoming: false))
        case let .image(file):
            StoredImage(file: file)
                .frame(maxWidth: 240, maxHeight: 300)
                .background(isDrawing ? Theme.silk : .clear)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(.quaternary))
                .accessibilityLabel(slot?.title ?? "사진")
        case let .audio(file, duration, levels):
            AudioBubble(file: file, duration: duration, levels: levels, tint: .white, incoming: false)
        case let .ordering(order):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(order.enumerated()), id: \.offset) { position, card in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(position + 1)").font(.caption.bold().monospacedDigit())
                        Text(Catalog.storyCards[safe: card] ?? "").font(.footnote)
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(12)
            .background(Theme.dawn, in: BubbleShape(incoming: false))
        case let .choice(_, text):
            PlayerText(text: text)
        case let .form(values):
            VStack(alignment: .leading, spacing: 6) {
                if case let .form(fields)? = slot?.kind {
                    ForEach(fields, id: \.id) { field in
                        VStack(alignment: .leading, spacing: 1) {
                            Text(field.label).font(.caption2).opacity(0.8)
                            Text(values[field.id].flatMap { $0.isEmpty ? nil : $0 } ?? "—")
                                .font(.system(.body, design: .serif))
                        }
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(12)
            .background(Theme.dawn, in: BubbleShape(incoming: false))
        }
    }

    private var isDrawing: Bool {
        if case .drawing? = slot?.kind { return true }
        return false
    }
}

struct StoredImage: View {
    let file: String

    var body: some View {
        if let image = MediaStore.image(file) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .frame(width: 120, height: 90)
        }
    }
}

struct AudioBubble: View {
    let file: String
    let duration: Double
    let levels: [Float]
    let tint: Color
    let incoming: Bool

    private var player: AudioPlayer { AudioPlayer.shared }

    var body: some View {
        let playing = player.playingFile == file
        Button {
            player.toggle(file)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: playing ? "stop.fill" : "play.fill")
                    .font(.body)
                Waveform(levels: levels)
                    .frame(width: 110, height: 26)
                Text(String(format: "%.0f초", duration.rounded(.up)))
                    .font(.caption.monospacedDigit())
            }
            .foregroundStyle(incoming ? tint : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(incoming ? Theme.guideBubble : Theme.dawn, in: BubbleShape(incoming: incoming))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(playing ? "재생 멈추기" : "녹음 재생")
    }
}

struct Waveform: View {
    let levels: [Float]

    var body: some View {
        Canvas { context, size in
            guard !levels.isEmpty else { return }
            let step = size.width / CGFloat(levels.count)
            for (index, level) in levels.enumerated() {
                let height = max(2, CGFloat(level) * size.height)
                let rect = CGRect(x: CGFloat(index) * step,
                                  y: (size.height - height) / 2,
                                  width: max(1, step * 0.6),
                                  height: height)
                context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .foreground)
            }
        }
    }
}
