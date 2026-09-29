import PencilKit
import SwiftUI

// MARK: - 카메라

struct CameraPicker: UIViewControllerRepresentable {
    let completion: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(completion: completion) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let completion: (UIImage?) -> Void

        init(completion: @escaping (UIImage?) -> Void) {
            self.completion = completion
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            completion(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            completion(nil)
        }
    }
}

// MARK: - 손글씨 · 손그림

struct DrawingSheet: View {
    let title: String
    let guide: String
    let done: (UIImage) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var canvas = PKCanvasView()
    @State private var isEmpty = true

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text(guide)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                DrawingCanvas(canvas: canvas) { isEmpty = $0.bounds.isEmpty }
                    .background(Theme.silk)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.silkDeep, lineWidth: 1))
                    .padding(.horizontal)
                Text("손가락으로 그려요. 삐뚤어도 그대로 남아요.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("지우기", systemImage: "eraser") {
                        canvas.drawing = PKDrawing()
                        isEmpty = true
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("남기기") { done(render()) }
                        .disabled(isEmpty)
                }
            }
        }
        .interactiveDismissDisabled(!isEmpty)
    }

    /// 잉크는 항상 먹색으로, 배경은 투명하게 내보낸다.
    private func render() -> UIImage {
        let drawing = canvas.drawing
        let bounds = drawing.bounds.insetBy(dx: -16, dy: -16)
        var image = UIImage()
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            image = drawing.image(from: bounds, scale: 2)
        }
        return image
    }
}

private struct DrawingCanvas: UIViewRepresentable {
    let canvas: PKCanvasView
    let changed: (PKDrawing) -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: UIColor(Theme.ink), width: 7)
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.overrideUserInterfaceStyle = .light
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ view: PKCanvasView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(changed: changed) }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let changed: (PKDrawing) -> Void

        init(changed: @escaping (PKDrawing) -> Void) {
            self.changed = changed
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            changed(canvasView.drawing)
        }
    }
}

// MARK: - 설화 조각 배열

/// 정답 여부를 알려주지 않는다. 놓은 순서를 그대로 저장한다.
struct OrderingSheet: View {
    let cards: [String]
    let done: ([Int]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var order = Catalog.shuffledCardOrder

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(order, id: \.self) { index in
                        Text(cards[index])
                            .font(.system(.body, design: .serif))
                            .padding(.vertical, 6)
                    }
                    .onMove { order.move(fromOffsets: $0, toOffset: $1) }
                } footer: {
                    Text("오른쪽 손잡이를 끌어 순서를 바꿔요. 맞았는지는 알려주지 않아요.")
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("여섯 조각")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("이 순서로") { done(order) }
                }
            }
        }
    }
}

// MARK: - 노트 · 편지

struct FormSheet: View {
    let title: String
    let fields: [FieldSpec]
    let done: ([String: String]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var values: [String: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                ForEach(fields, id: \.id) { field in
                    Section(field.label) {
                        TextField(field.placeholder, text: binding(field.id))
                            .keyboardType(field.numeric ? .numberPad : .default)
                            .font(.system(.body, design: .serif))
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("남기기") { done(cleaned) }
                        .disabled(cleaned.isEmpty)
                }
            }
        }
    }

    private var cleaned: [String: String] {
        values
            .mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.value.isEmpty }
    }

    private func binding(_ id: String) -> Binding<String> {
        Binding(get: { values[id, default: ""] }, set: { values[id] = $0 })
    }
}
