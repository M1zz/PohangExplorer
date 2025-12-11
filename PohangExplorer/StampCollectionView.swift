import SwiftUI
import SwiftData
import CoreLocation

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

#Preview {
    StampCollectionView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
        .environmentObject(StampTourLocationManager.shared)
}
