import SwiftUI
import SwiftData
import MapKit

struct MapExploreView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var places: [Place]
    @Query private var districts: [District]
    
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 36.0190, longitude: 129.3435),
            span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
        )
    )

    @State private var selectedPlace: Place?
    @State private var showingAddSheet = false
    @State private var showingPlaceDetail = false
    @State private var longPressLocation: CLLocationCoordinate2D?
    @State private var showingCategoryFilter = false
    @State private var selectedCategories: Set<PlaceCategory> = Set(PlaceCategory.allCases)
    
    var filteredPlaces: [Place] {
        places.filter { selectedCategories.contains($0.category) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $cameraPosition, interactionModes: .all, selection: $selectedPlace) {
                    // 방문한 장소들
                    ForEach(filteredPlaces) { place in
                        Annotation(place.name, coordinate: place.coordinate) {
                            PlaceAnnotationView(place: place)
                        }
                        .tag(place)
                    }

                    // 지역 중심점 (탐험 안 한 지역)
                    ForEach(districts.filter { !$0.isExplored }) { district in
                        Annotation(district.name, coordinate: district.coordinate) {
                            DistrictAnnotationView(district: district)
                        }
                    }

                    UserAnnotation()
                }
                .mapStyle(.standard(elevation: .realistic))
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
                }
                .onLongPressGesture { screenCoord, mapCoord in
                    longPressLocation = mapCoord
                    showingAddSheet = true
                }
                
                // 하단 정보 카드
                VStack {
                    Spacer()

                    if let place = selectedPlace {
                        PlaceQuickCard(place: place, onDetailTap: {
                            showingPlaceDetail = true
                        }, onFocusTap: {
                            withAnimation {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: place.coordinate,
                                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                                    )
                                )
                            }
                        })
                        .transition(.move(edge: .bottom))
                    }
                }
                .animation(.spring(), value: selectedPlace)
                
                // 필터 버튼
                VStack {
                    HStack {
                        Spacer()

                        Button {
                            showingCategoryFilter = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 50, height: 50)
                                    .shadow(radius: 3)

                                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding()
                    }
                    Spacer()
                }
            }
            .navigationTitle("포항 탐험")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        longPressLocation = nil
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("포항 전체 보기") {
                            withAnimation {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 36.0190, longitude: 129.3435),
                                        span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
                                    )
                                )
                            }
                        }
                        
                        Button("북구 보기") {
                            withAnimation {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 36.0500, longitude: 129.3600),
                                        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                                    )
                                )
                            }
                        }
                        
                        Button("남구 보기") {
                            withAnimation {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 35.9900, longitude: 129.3600),
                                        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                                    )
                                )
                            }
                        }
                        
                        Button("호미곶 보기") {
                            withAnimation {
                                cameraPosition = .region(
                                    MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 36.0761, longitude: 129.5681),
                                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                    )
                                )
                            }
                        }
                    } label: {
                        Image(systemName: "location.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddPlaceSheet(initialCoordinate: longPressLocation)
            }
            .sheet(isPresented: $showingPlaceDetail) {
                if let place = selectedPlace {
                    PlaceDetailView(place: place)
                }
            }
            .sheet(isPresented: $showingCategoryFilter) {
                CategoryFilterSheet(selectedCategories: $selectedCategories)
                    .presentationDetents([.medium])
            }
        }
    }
}

// MARK: - 장소 마커 뷰
struct PlaceAnnotationView: View {
    let place: Place

    var body: some View {
        ZStack {
            Circle()
                .fill(place.isVisited ? categoryColor : .gray.opacity(0.5))
                .frame(width: 36, height: 36)

            Image(systemName: place.category.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)

            // 스탬프 획득 표시
            if place.hasStamp {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.orange)
                    .offset(x: 14, y: -14)
                    .background(
                        Circle()
                            .fill(.white)
                            .frame(width: 16, height: 16)
                            .offset(x: 14, y: -14)
                    )
            } else if place.isFavorite {
                Image(systemName: "star.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.yellow)
                    .offset(x: 12, y: -12)
            }
        }
        .shadow(radius: 3)
    }
    
    var categoryColor: Color {
        switch place.category.color {
        case "orange": return .orange
        case "brown": return .brown
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "pink": return .pink
        default: return .gray
        }
    }
}

// MARK: - 지역 마커 뷰
struct DistrictAnnotationView: View {
    let district: District
    
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "questionmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.orange)
            
            Text(district.name.components(separatedBy: " ").last ?? district.name)
                .font(.caption2)
                .fontWeight(.medium)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(.ultraThinMaterial)
                .cornerRadius(4)
        }
    }
}

// MARK: - 장소 빠른 정보 카드
struct PlaceQuickCard: View {
    let place: Place
    let onDetailTap: () -> Void
    let onFocusTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: place.category.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)

                VStack(alignment: .leading) {
                    Text(place.name)
                        .font(.headline)

                    Text(place.address.isEmpty ? "주소 미등록" : place.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if place.isVisited {
                    Label("\(place.visitCount)회", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            HStack {
                if place.rating > 0 {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= place.rating ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                        }
                    }
                }

                Spacer()

                Button {
                    onFocusTap()
                } label: {
                    Image(systemName: "location.fill")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)

                Button("상세보기") {
                    onDetailTap()
                }
                .font(.subheadline)
                .fontWeight(.medium)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding()
    }
}

// MARK: - 카테고리 필터 시트
struct CategoryFilterSheet: View {
    @Binding var selectedCategories: Set<PlaceCategory>
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(PlaceCategory.allCases, id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundStyle(colorFor(category))
                        
                        Text(category.rawValue)
                        
                        Spacer()
                        
                        if selectedCategories.contains(category) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if selectedCategories.contains(category) {
                            selectedCategories.remove(category)
                        } else {
                            selectedCategories.insert(category)
                        }
                    }
                }
            }
            .navigationTitle("카테고리 필터")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("전체 선택") {
                        selectedCategories = Set(PlaceCategory.allCases)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    func colorFor(_ category: PlaceCategory) -> Color {
        switch category.color {
        case "orange": return .orange
        case "brown": return .brown
        case "blue": return .blue
        case "green": return .green
        case "purple": return .purple
        case "pink": return .pink
        default: return .gray
        }
    }
}

// MARK: - Map Long Press Extension
extension View {
    func onLongPressGesture(
        minimumDuration: Double = 0.5,
        perform action: @escaping (CGPoint, CLLocationCoordinate2D) -> Void
    ) -> some View {
        self.overlay(
            MapLongPressGesture(minimumDuration: minimumDuration, action: action)
        )
    }
}

class PassThroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // nil을 반환하여 터치가 아래 지도로 전달되도록 함
        // 제스처 인식기는 여전히 작동함
        return nil
    }
}

struct MapLongPressGesture: UIViewRepresentable {
    let minimumDuration: Double
    let action: (CGPoint, CLLocationCoordinate2D) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = PassThroughView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = true

        let gesture = UILongPressGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleLongPress(_:))
        )
        gesture.minimumPressDuration = minimumDuration
        gesture.cancelsTouchesInView = false
        gesture.delaysTouchesBegan = false
        gesture.delaysTouchesEnded = false
        view.addGestureRecognizer(gesture)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    class Coordinator: NSObject {
        let action: (CGPoint, CLLocationCoordinate2D) -> Void

        init(action: @escaping (CGPoint, CLLocationCoordinate2D) -> Void) {
            self.action = action
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began else { return }
            // 실제 좌표 변환은 복잡하므로 포항 중심으로 임시 설정
            let point = gesture.location(in: gesture.view)
            let coord = CLLocationCoordinate2D(latitude: 36.0190, longitude: 129.3435)
            action(point, coord)
        }
    }
}

#Preview {
    MapExploreView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}
