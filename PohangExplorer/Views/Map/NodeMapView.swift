import MapKit
import SwiftUI

/// 지도와 목록은 처음부터 전부 열려 있다. 무엇을 두고 갈지는 여행자가 고른다.
struct NodeMapView: View {
    @Environment(JourneyStore.self) private var store
    @Environment(Router.self) private var router
    @State private var mode = Mode.map
    @State private var camera: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 36.09, longitude: 129.43),
        span: MKCoordinateSpan(latitudeDelta: 0.36, longitudeDelta: 0.36)
    ))

    enum Mode: String, CaseIterable {
        case map = "지도"
        case list = "목록"
    }

    var body: some View {
        @Bindable var router = router

        NavigationStack {
            Group {
                switch mode {
                case .map: map
                case .list: list
                }
            }
            .navigationTitle("열한 자리와 호미곶")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("보기", selection: $mode) {
                        ForEach(Mode.allCases, id: \.self) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 160)
                }
            }
            .sheet(item: $router.selectedNode) { id in
                NodeDetailSheet(node: Catalog.node(id))
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var map: some View {
        Map(position: $camera) {
            UserAnnotation()
            ForEach(Catalog.all) { node in
                Annotation(node.name, coordinate: node.coordinate, anchor: .bottom) {
                    Button {
                        router.selectedNode = node.id
                    } label: {
                        NodePin(node: node, woven: store.isCompleted(node.id) || (node.id == .homigot && store.journey.ritualAt != nil))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
    }

    private var list: some View {
        List {
            ForEach(Zone.allCases, id: \.self) { zone in
                Section {
                    ForEach(Catalog.all.filter { $0.zone == zone }) { node in
                        Button {
                            router.selectedNode = node.id
                        } label: {
                            NodeRow(node: node, woven: store.isCompleted(node.id))
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text(zone.title)
                } footer: {
                    Text(zone.summary)
                }
            }
        }
    }
}

private struct NodePin: View {
    let node: Node
    let woven: Bool

    var body: some View {
        let color = Color(hex: node.threadHex)
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(woven ? color : Color(uiColor: .systemBackground))
                    .frame(width: 30, height: 30)
                    .overlay(Circle().stroke(color, lineWidth: 3))
                Image(systemName: node.id == .homigot ? "sunrise.fill" : (woven ? "checkmark" : "circle.dotted"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(woven ? .white : color)
            }
            Rectangle()
                .fill(color)
                .frame(width: 2, height: 8)
        }
        .accessibilityLabel("\(node.name)\(woven ? ", 흔적 있음" : "")")
    }
}

private struct NodeRow: View {
    let node: Node
    let woven: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: node.threadHex).opacity(woven ? 1 : 0.35))
                .frame(width: 5)
            VStack(alignment: .leading, spacing: 3) {
                Text(node.name).font(.body.weight(.semibold))
                Text("— \(node.silkName)")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if woven {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color(hex: node.threadHex))
                    .accessibilityLabel("흔적 있음")
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
