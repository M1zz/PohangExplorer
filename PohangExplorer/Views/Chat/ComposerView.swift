import PhotosUI
import SwiftUI

/// 메신저 입력창. 이야기가 기다리는 입력(`Prompt`)에 따라 모양이 바뀐다.
struct ComposerView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            Group {
                switch store.visiblePrompt {
                case .name:
                    TextComposer(placeholder: "이름", keyboard: .default) { store.submitName($0) }
                case .wish:
                    TextComposer(placeholder: "무엇을 되찾고 싶은가요", keyboard: .default) { store.submitWish($0) }
                case let .chips(chips):
                    ChipBar(chips: chips) { router.handle($0, store: store) }
                case let .trace(node, slotID):
                    if let slot = Catalog.node(node).slots.first(where: { $0.id == slotID }) {
                        TraceComposer(node: node, slot: slot)
                            .id("\(node.rawValue)-\(slotID)")
                    }
                case nil:
                    Text(store.isCheckingLocation ? "위치를 확인하는 중…" : " ")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .animation(.snappy, value: store.visiblePrompt)
        }
        .background(.bar)
    }
}

// MARK: - 기본 입력

private struct TextComposer: View {
    let placeholder: String
    let keyboard: UIKeyboardType
    var multiline = true
    let send: (String) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField(placeholder, text: $text, axis: multiline ? .vertical : .horizontal)
                .lineLimit(1...5)
                .keyboardType(keyboard)
                .focused($focused)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
                .submitLabel(.send)
                .onSubmit(submit)
            SendButton(enabled: !trimmed.isEmpty, action: submit)
        }
        .onAppear { focused = true }
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func submit() {
        guard !trimmed.isEmpty else { return }
        send(trimmed)
        text = ""
    }
}

private struct SendButton: View {
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.up.circle.fill")
                .font(.system(size: 32))
                .foregroundStyle(enabled ? Theme.dawn : Color.secondary.opacity(0.4))
        }
        .disabled(!enabled)
        .accessibilityLabel("보내기")
    }
}

private struct ChipBar: View {
    let chips: [Chip]
    let tap: (ChipAction) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(chips) { chip in
                Button(chip.title) {
                    Haptics.tap()
                    tap(chip.action)
                }
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .foregroundStyle(Theme.dawn)
                    .background(Theme.dawn.opacity(0.12), in: Capsule())
                    .overlay(Capsule().stroke(Theme.dawn.opacity(0.35)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

// MARK: - 흔적 입력

private struct TraceComposer: View {
    @Environment(JourneyStore.self) private var store
    let node: NodeID
    let slot: TraceSlot

    @State private var sheet: SheetKind?
    @State private var photoItem: PhotosPickerItem?
    @State private var errorMessage: String?

    enum SheetKind: Identifiable {
        case camera, drawing, ordering, form
        var id: Self { self }
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(slot.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.thread(node))
                Spacer()
                if slot.optional {
                    Button("건너뛰기") { store.skip(node: node, slot: slot.id) }
                        .font(.caption)
                }
            }
            input
            if let errorMessage {
                Text(errorMessage).font(.caption).foregroundStyle(.red)
            }
        }
        .sheet(item: $sheet) { kind in
            switch kind {
            case .camera:
                CameraPicker { image in
                    sheet = nil
                    if let image { savePhoto(image) }
                }
                .ignoresSafeArea()
            case .drawing:
                if case let .drawing(guide) = slot.kind {
                    DrawingSheet(title: slot.title, guide: guide) { image in
                        sheet = nil
                        do {
                            submit(.image(try MediaStore.saveDrawing(image)))
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            case .ordering:
                if case let .ordering(cards) = slot.kind {
                    OrderingSheet(cards: cards) { order in
                        sheet = nil
                        submit(.ordering(order))
                    }
                }
            case .form:
                if case let .form(fields) = slot.kind {
                    FormSheet(title: slot.title, fields: fields) { values in
                        sheet = nil
                        submit(.form(values))
                    }
                }
            }
        }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    savePhoto(image)
                } else {
                    errorMessage = "사진을 불러오지 못했어요."
                }
                photoItem = nil
            }
        }
    }

    @ViewBuilder
    private var input: some View {
        switch slot.kind {
        case let .text(placeholder):
            TextComposer(placeholder: placeholder, keyboard: .default) { submit(.text($0)) }
        case let .number(unit):
            TextComposer(placeholder: "숫자 (\(unit))", keyboard: .numberPad, multiline: false) { text in
                if let value = Int(text.filter(\.isNumber)) {
                    submit(.number(value))
                } else {
                    errorMessage = "숫자로 적어주세요."
                }
            }
        case .photo:
            HStack(spacing: 10) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    ActionButton(title: "촬영", systemImage: "camera.fill", prominent: true) { sheet = .camera }
                }
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("앨범에서", systemImage: "photo.on.rectangle")
                        .modifier(ActionButtonStyle(prominent: !UIImagePickerController.isSourceTypeAvailable(.camera)))
                }
            }
        case .drawing:
            ActionButton(title: "손으로 남기기", systemImage: "hand.draw.fill", prominent: true) { sheet = .drawing }
        case let .audio(maxSeconds):
            RecorderPanel(maxSeconds: maxSeconds) { file, duration, levels in
                submit(.audio(file: file, duration: duration, levels: levels))
            }
        case .ordering:
            ActionButton(title: "조각 놓기", systemImage: "square.stack.3d.up.fill", prominent: true) { sheet = .ordering }
        case let .choice(options, customPlaceholder):
            VStack(spacing: 8) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    Button {
                        submit(.choice(index: index, text: option))
                    } label: {
                        Text(option)
                            .frame(maxWidth: .infinity)
                            .modifier(ActionButtonStyle(prominent: false))
                    }
                }
                TextComposer(placeholder: customPlaceholder, keyboard: .default) {
                    submit(.choice(index: nil, text: $0))
                }
            }
        case .form:
            ActionButton(title: "적기", systemImage: "square.and.pencil", prominent: true) { sheet = .form }
        }
    }

    private func savePhoto(_ image: UIImage) {
        do {
            submit(.image(try MediaStore.savePhoto(image)))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func submit(_ value: TraceValue) {
        errorMessage = nil
        store.submit(value, node: node, slot: slot.id)
    }
}

struct ActionButton: View {
    let title: String
    let systemImage: String
    var prominent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .modifier(ActionButtonStyle(prominent: prominent))
        }
    }
}

struct ActionButtonStyle: ViewModifier {
    let prominent: Bool

    func body(content: Content) -> some View {
        content
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(prominent ? .white : Theme.dawn)
            .background(prominent ? Theme.dawn : Theme.dawn.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - 녹음

private struct RecorderPanel: View {
    let maxSeconds: Double
    let done: (String, Double, [Float]) -> Void

    @State private var recorder = AudioRecorder()

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 12) {
                Button {
                    if recorder.isRecording {
                        _ = recorder.stop()
                    } else {
                        Task { await recorder.start(maxSeconds: maxSeconds) }
                    }
                } label: {
                    Image(systemName: recorder.isRecording ? "stop.circle.fill" : "record.circle")
                        .font(.system(size: 40))
                        .foregroundStyle(Theme.dawn)
                        .symbolEffect(.pulse, isActive: recorder.isRecording)
                }
                .accessibilityLabel(recorder.isRecording ? "녹음 멈추고 보내기" : "녹음 시작")

                Waveform(levels: Array(recorder.levels.suffix(60)))
                    .foregroundStyle(Theme.dawn)
                    .frame(height: 30)

                Text(String(format: "%.0f / %.0f초", recorder.elapsed, maxSeconds))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            if let message = recorder.errorMessage {
                Text(message).font(.caption).foregroundStyle(.red)
            }
        }
        .onChange(of: recorder.isRecording) { wasRecording, isRecording in
            // 직접 멈췄든 최대 길이에 닿았든 한 번만 보낸다.
            if wasRecording, !isRecording, let result = recorder.lastResult {
                done(result.file, result.duration, result.levels)
            }
        }
        .onDisappear { if recorder.isRecording { recorder.cancel() } }
    }
}
