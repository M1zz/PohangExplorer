import SwiftUI
import SwiftData
import MapKit
import CoreLocation

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var districts: [District]
    @Query private var places: [Place]
    @Query private var profiles: [PlayerProfile]
    @EnvironmentObject var locationManager: StampTourLocationManager

    @AppStorage("hasCompletedIntro") private var hasCompletedIntro = false

    var body: some View {
        Group {
            if hasCompletedIntro {
                GameRootView()
                    .onAppear {
                        print("📱 [ContentView] GameRootView 표시")
                    }
            } else {
                GameIntroView(hasCompletedIntro: $hasCompletedIntro)
                    .onAppear {
                        print("📱 [ContentView] GameIntroView 표시")
                    }
            }
        }
        .onAppear {
            initializeDistrictsIfNeeded()
            setupLocationMonitoring()
            checkExistingProfile()
        }
        .onChange(of: places) { oldValue, newValue in
            // 장소가 변경되면 지오펜스 재설정
            locationManager.setupGeofences(for: newValue)
        }
    }

    private func checkExistingProfile() {
        // 프로필이 있는데 hasCompletedIntro가 false면 true로 설정
        if !profiles.isEmpty && !hasCompletedIntro {
            print("✅ [ContentView] 기존 프로필 발견: \(profiles.first?.nickname ?? "") - 인트로 건너뛰기")
            hasCompletedIntro = true
        } else if profiles.isEmpty && hasCompletedIntro {
            // 프로필이 없는데 hasCompletedIntro가 true면 리셋 (데이터 삭제된 경우)
            print("⚠️ [ContentView] 프로필 없음 - 인트로로 리셋")
            hasCompletedIntro = false
        }
    }
    
    private func initializeDistrictsIfNeeded() {
        guard districts.isEmpty else { return }

        for districtData in PohangDistricts.districts {
            let district = District(
                name: districtData.name,
                centerLatitude: districtData.lat,
                centerLongitude: districtData.lng
            )
            modelContext.insert(district)
        }

        try? modelContext.save()
    }

    private func initializeLandmarkPlaces() {
        // 이미 장소가 있으면 중복 추가 방지
        guard places.isEmpty else { return }

        print("🏛️ 포항 랜드마크 장소 초기화 중...")

        for landmark in PohangLandmarks.landmarks {
            // 해당 지역 찾기
            let nearestDistrict = findNearestDistrict(
                latitude: landmark.lat,
                longitude: landmark.lng
            )

            let place = Place(
                name: landmark.name,
                address: landmark.address,
                latitude: landmark.lat,
                longitude: landmark.lng,
                category: landmark.category,
                district: nearestDistrict
            )

            modelContext.insert(place)
        }

        try? modelContext.save()
        print("✅ \(PohangLandmarks.landmarks.count)개 랜드마크 장소 추가 완료!")
    }

    private func findNearestDistrict(latitude: Double, longitude: Double) -> District? {
        var minDistance = Double.infinity
        var nearestDistrict: District?

        for district in districts {
            let distance = sqrt(
                pow(district.centerLatitude - latitude, 2) +
                pow(district.centerLongitude - longitude, 2)
            )

            if distance < minDistance {
                minDistance = distance
                nearestDistrict = district
            }
        }

        return nearestDistrict
    }

    private func setupLocationMonitoring() {
        // LocationManager에 ModelContext 설정
        locationManager.setModelContext(modelContext)

        // 랜드마크 장소 초기화
        initializeLandmarkPlaces()

        // 모든 장소에 대한 지오펜스 설정
        locationManager.setupGeofences(for: places)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}

// MARK: - 스탬프 컬렉션 뷰
struct StampCollectionView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var locationManager: StampTourLocationManager
    @Query private var places: [Place]

    @State private var showingStampSheet = false
    @State private var selectedPlace: Place?

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var stampedPlaces: [Place] {
        places.filter { $0.hasStamp }
    }

    var unstampedPlaces: [Place] {
        places.filter { !$0.hasStamp }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 진행 상황 카드
                    StampProgressCard(
                        collected: stampedPlaces.count,
                        total: places.count
                    )

                    // 스탬프 그리드
                    VStack(alignment: .leading, spacing: 12) {
                        Text("스탬프 컬렉션")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(places) { place in
                                StampGridItem(place: place)
                                    .onTapGesture {
                                        handlePlaceTap(place)
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // 근처 스탬프 가능 장소
                    if !nearbyStampablePlaces.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("근처에서 수집 가능한 스탬프")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(nearbyStampablePlaces) { place in
                                NearbyStampCard(place: place) {
                                    selectedPlace = place
                                    showingStampSheet = true
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("스탬프 투어")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingStampSheet) {
                if let place = selectedPlace {
                    StampCollectionSheet(place: place)
                }
            }
        }
    }

    var nearbyStampablePlaces: [Place] {
        locationManager.checkNearbyPlaces(places: places)
    }

    private func handlePlaceTap(_ place: Place) {
        if place.hasStamp {
            // 이미 획득한 스탬프는 상세보기
            selectedPlace = place
            showingStampSheet = true
        } else {
            // 미획득 스탬프는 획득 가능 여부 확인
            let nearby = nearbyStampablePlaces.contains { $0.id == place.id }
            if nearby {
                selectedPlace = place
                showingStampSheet = true
            }
        }
    }
}

// MARK: - 진행 상황 카드
struct StampProgressCard: View {
    let collected: Int
    let total: Int

    var progress: Double {
        guard total > 0 else { return 0 }
        return Double(collected) / Double(total)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "rosette")
                    .font(.title)
                    .foregroundStyle(.orange)

                VStack(alignment: .leading) {
                    Text("스탬프 수집 현황")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text("\(collected) / \(total)")
                        .font(.title2)
                        .fontWeight(.bold)
                }

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)
            }

            ProgressView(value: progress)
                .tint(.blue)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding(.horizontal)
    }
}

// MARK: - 스탬프 그리드 아이템
struct StampGridItem: View {
    let place: Place

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(place.hasStamp ? categoryColor : Color.gray.opacity(0.3))
                    .frame(width: 80, height: 80)

                if place.hasStamp {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "questionmark")
                        .font(.system(size: 30))
                        .foregroundStyle(.gray)
                }
            }

            Text(place.name)
                .font(.caption)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(height: 32)

            if let date = place.stampCollectedAt {
                Text(date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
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

// MARK: - 근처 스탬프 카드
struct NearbyStampCard: View {
    let place: Place
    let onCollect: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: place.category.icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 44, height: 44)
                .background(Circle().fill(.blue.opacity(0.1)))

            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.headline)

                Text(place.address.isEmpty ? "주소 미등록" : place.address)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button(action: onCollect) {
                Image(systemName: "hand.tap.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(.orange))
            }
        }
        .padding()
        .background(.orange.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.orange, lineWidth: 2)
        )
    }
}

// MARK: - 스탬프 수집 시트
struct StampCollectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let place: Place

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                // 스탬프 이미지
                ZStack {
                    Circle()
                        .fill(categoryColor)
                        .frame(width: 200, height: 200)
                        .shadow(radius: 10)

                    if place.hasStamp {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 100))
                            .foregroundStyle(.white)
                    } else {
                        Image(systemName: place.category.icon)
                            .font(.system(size: 80))
                            .foregroundStyle(.white)
                    }
                }

                VStack(spacing: 12) {
                    Text(place.name)
                        .font(.title)
                        .fontWeight(.bold)

                    Text(place.category.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if let date = place.stampCollectedAt {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                            Text(date, style: .date)
                            Text(date, style: .time)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                    }
                }

                if !place.hasStamp {
                    Button {
                        collectStamp()
                    } label: {
                        Text("스탬프 받기")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.orange)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 32)
                }

                Spacer()
            }
            .navigationTitle("스탬프")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
        }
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

    private func collectStamp() {
        place.hasStamp = true
        place.stampCollectedAt = Date()

        try? modelContext.save()

        // 햅틱 피드백
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        dismiss()
    }
}

// MARK: - 추천 코스 뷰
struct TourCourseView: View {
    @State private var selectedTransportation: TourCourse.TransportationType = .train

    var courses: [TourCourse] {
        switch selectedTransportation {
        case .train:
            return RecommendedCourses.trainCourses
        case .bus:
            return RecommendedCourses.busCourses
        case .car:
            return RecommendedCourses.carCourses
        case .other:
            return RecommendedCourses.trainCourses + RecommendedCourses.busCourses + RecommendedCourses.carCourses
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 교통수단 선택
                Picker("교통수단", selection: $selectedTransportation) {
                    ForEach(TourCourse.TransportationType.allCases, id: \.self) { type in
                        Label(type.rawValue, systemImage: type.icon)
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // 출발지 정보
                HStack {
                    Image(systemName: "location.circle.fill")
                        .foregroundStyle(.blue)
                    Text("출발: \(selectedTransportation.startingPoint)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.bottom, 8)

                // 코스 리스트
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(courses) { course in
                            NavigationLink {
                                TourCourseDetailView(course: course)
                            } label: {
                                TourCourseCard(course: course)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("추천 코스")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - 코스 카드
struct TourCourseCard: View {
    let course: TourCourse

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 헤더
            HStack {
                Image(systemName: course.transportation.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(.blue.opacity(0.1)))

                VStack(alignment: .leading, spacing: 4) {
                    Text(course.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(course.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }

            Divider()

            // 정보
            HStack(spacing: 16) {
                Label(course.duration, systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label(course.totalDistance, systemImage: "arrow.left.and.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Label(course.difficulty.rawValue, systemImage: "gauge.with.dots.needle.50percent")
                    .font(.caption)
                    .foregroundStyle(difficultyColor)

                Spacer()

                Text("\(course.places.count)곳")
                    .font(.caption)
                    .foregroundStyle(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.gray.opacity(0.2), lineWidth: 1)
        )
    }

    var difficultyColor: Color {
        switch course.difficulty.color {
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        default: return .gray
        }
    }
}

// MARK: - 코스 상세 뷰
struct TourCourseDetailView: View {
    let course: TourCourse
    @State private var selectedPlaceIndex: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 코스 헤더
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: course.transportation.icon)
                            .font(.title)
                            .foregroundStyle(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(.blue))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(course.name)
                                .font(.title2)
                                .fontWeight(.bold)

                            Text(course.description)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }

                    HStack(spacing: 20) {
                        InfoBadge(icon: "clock.fill", text: course.duration)
                        InfoBadge(icon: "arrow.left.and.right", text: course.totalDistance)
                        InfoBadge(icon: "gauge.with.dots.needle.50percent", text: course.difficulty.rawValue)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)

                // 경로 지도 (간단한 표현)
                CourseMapView(places: course.places)

                // 장소 리스트
                VStack(alignment: .leading, spacing: 12) {
                    Text("방문 장소")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(Array(course.places.enumerated()), id: \.offset) { index, place in
                        CoursePlaceRow(place: place, index: index, isLast: index == course.places.count - 1)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("코스 상세")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 정보 뱃지
struct InfoBadge: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.caption)
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - 코스 지도 (간단한 표현)
struct CourseMapView: View {
    let places: [CoursePlace]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("경로 미리보기")
                .font(.headline)
                .padding(.horizontal)

            Map {
                ForEach(Array(places.enumerated()), id: \.offset) { index, place in
                    Marker("\(index + 1). \(place.name)",
                           coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude))
                }
            }
            .frame(height: 200)
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

// MARK: - 장소 행
struct CoursePlaceRow: View {
    let place: CoursePlace
    let index: Int
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // 번호와 연결선
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(index == 0 ? .green : .blue)
                        .frame(width: 32, height: 32)

                    Text("\(index + 1)")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                }

                if !isLast {
                    Rectangle()
                        .fill(.gray.opacity(0.3))
                        .frame(width: 2, height: 60)
                }
            }

            // 장소 정보
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(place.name)
                        .font(.headline)

                    Text(place.category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .cornerRadius(6)

                    Spacer()
                }

                Text(place.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    if !place.transportInfo.isEmpty {
                        Label(place.transportInfo, systemImage: "arrow.right.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    }

                    Label(place.visitDuration, systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .padding(.vertical, 4)
        }
        .padding(.horizontal)
    }
}
