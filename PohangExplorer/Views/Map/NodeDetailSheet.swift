import MapKit
import SwiftUI

struct NodeDetailSheet: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router
    let node: Node

    private var color: Color { Color(hex: node.threadHex) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("— \(node.silkName)")
                        .font(.system(.subheadline, design: .serif))
                        .foregroundStyle(color)
                    Text(node.name).font(.title2.bold())
                    FlowLayout(spacing: 6) {
                        TagChip(text: node.zone.title, color: color)
                        ForEach(node.tags, id: \.self) { TagChip(text: $0) }
                    }
                }

                Text(node.summary)
                    .font(.body)

                if node.id == .homigot {
                    sunriseBox
                }

                if node.id != .homigot {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("여기서 남기는 흔적").font(.subheadline.weight(.semibold))
                        ForEach(node.slots, id: \.id) { slot in
                            Label {
                                Text(slot.title + (slot.optional ? " (선택)" : ""))
                            } icon: {
                                Image(systemName: icon(for: slot.kind))
                                    .foregroundStyle(color)
                            }
                            .font(.subheadline)
                        }
                    }
                }

                if !node.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(node.notes, id: \.self) { note in
                            Label(note, systemImage: "info.circle")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if store.isCompleted(node.id) {
                    Label("흔적을 남긴 곳이에요. 다시 오면 그 위에 덧짤 수 있어요.", systemImage: "checkmark.circle")
                        .font(.footnote)
                        .foregroundStyle(color)
                }

                VStack(spacing: 10) {
                    Button {
                        router.begin(node.id, store: store)
                    } label: {
                        Text(node.id == .homigot ? "제사 올리러 가기" : "여기서 흔적 남기기")
                            .modifier(ActionButtonStyle(prominent: true))
                    }
                    Button {
                        let item = MKMapItem(placemark: MKPlacemark(coordinate: node.coordinate))
                        item.name = node.name
                        item.openInMaps()
                    } label: {
                        Label("길 찾기", systemImage: "arrow.triangle.turn.up.right.diamond")
                            .modifier(ActionButtonStyle(prominent: false))
                    }
                }
            }
            .padding(20)
        }
    }

    private var sunriseBox: some View {
        HStack(spacing: 12) {
            Image(systemName: "sunrise.fill")
                .font(.title)
                .foregroundStyle(Theme.dawn)
            VStack(alignment: .leading, spacing: 2) {
                if let sunrise = SunClock.nextSunrise() {
                    Text("다음 일출 \(sunrise.koreanDayTime)").font(.headline)
                }
                Text(store.canHoldRitual
                     ? "흔적이 충분히 모였어요. 해 뜰 무렵에 오세요."
                     : "세 곳쯤 걸어오면 제사를 올릴 수 있어요.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.dawn.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private func icon(for kind: SlotKind) -> String {
        switch kind {
        case .text: "text.quote"
        case .number: "number"
        case .photo: "camera"
        case .drawing: "hand.draw"
        case .audio: "waveform"
        case .ordering: "square.stack.3d.up"
        case .choice: "arrow.triangle.branch"
        case .form: "note.text"
        }
    }
}
