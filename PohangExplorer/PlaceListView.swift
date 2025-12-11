import SwiftUI
import SwiftData

struct PlaceListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Place.createdAt, order: .reverse) private var places: [Place]
    
    @State private var searchText = ""
    @State private var selectedCategory: PlaceCategory?
    @State private var sortOption: SortOption = .recent
    @State private var showVisitedOnly = false
    @State private var showFavoritesOnly = false
    
    enum SortOption: String, CaseIterable {
        case recent = "최신순"
        case name = "이름순"
        case rating = "평점순"
        case visitCount = "방문순"
    }
    
    var filteredPlaces: [Place] {
        var result = places
        
        // 검색 필터
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // 카테고리 필터
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        // 방문 필터
        if showVisitedOnly {
            result = result.filter { $0.isVisited }
        }
        
        // 즐겨찾기 필터
        if showFavoritesOnly {
            result = result.filter { $0.isFavorite }
        }
        
        // 정렬
        switch sortOption {
        case .recent:
            result.sort { $0.createdAt > $1.createdAt }
        case .name:
            result.sort { $0.name < $1.name }
        case .rating:
            result.sort { $0.rating > $1.rating }
        case .visitCount:
            result.sort { $0.visitCount > $1.visitCount }
        }
        
        return result
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 필터 바
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        // 카테고리 필터
                        Menu {
                            Button("전체") {
                                selectedCategory = nil
                            }
                            
                            ForEach(PlaceCategory.allCases, id: \.self) { category in
                                Button {
                                    selectedCategory = category
                                } label: {
                                    Label(category.rawValue, systemImage: category.icon)
                                }
                            }
                        } label: {
                            FilterChip(
                                title: selectedCategory?.rawValue ?? "카테고리",
                                isActive: selectedCategory != nil
                            )
                        }
                        
                        // 정렬
                        Menu {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button {
                                    sortOption = option
                                } label: {
                                    if sortOption == option {
                                        Label(option.rawValue, systemImage: "checkmark")
                                    } else {
                                        Text(option.rawValue)
                                    }
                                }
                            }
                        } label: {
                            FilterChip(title: sortOption.rawValue, isActive: true)
                        }
                        
                        // 방문 필터
                        Button {
                            showVisitedOnly.toggle()
                        } label: {
                            FilterChip(title: "방문함", isActive: showVisitedOnly)
                        }
                        
                        // 즐겨찾기 필터
                        Button {
                            showFavoritesOnly.toggle()
                        } label: {
                            FilterChip(
                                title: "즐겨찾기",
                                icon: "star.fill",
                                isActive: showFavoritesOnly
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(.gray.opacity(0.1))
                
                // 장소 목록
                if filteredPlaces.isEmpty {
                    ContentUnavailableView {
                        Label("장소 없음", systemImage: "mappin.slash")
                    } description: {
                        Text("조건에 맞는 장소가 없습니다.\n새로운 장소를 추가해보세요!")
                    }
                } else {
                    List {
                        ForEach(filteredPlaces) { place in
                            NavigationLink {
                                PlaceDetailView(place: place)
                            } label: {
                                PlaceRow(place: place)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deletePlace(place)
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                                
                                Button {
                                    place.isFavorite.toggle()
                                    try? modelContext.save()
                                } label: {
                                    Label(
                                        place.isFavorite ? "해제" : "즐겨찾기",
                                        systemImage: place.isFavorite ? "star.slash" : "star.fill"
                                    )
                                }
                                .tint(.yellow)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("장소 목록")
            .searchable(text: $searchText, prompt: "장소 검색")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(filteredPlaces.count)개")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private func deletePlace(_ place: Place) {
        modelContext.delete(place)
        try? modelContext.save()
    }
}

// MARK: - 필터 칩
struct FilterChip: View {
    let title: String
    var icon: String? = nil
    let isActive: Bool
    
    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.caption)
            }
            
            Text(title)
                .font(.caption)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isActive ? .blue : .gray.opacity(0.2))
        .foregroundStyle(isActive ? .white : .primary)
        .cornerRadius(16)
    }
}

// MARK: - 장소 행
struct PlaceRow: View {
    let place: Place
    
    var body: some View {
        HStack(spacing: 12) {
            // 카테고리 아이콘
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(systemName: place.category.icon)
                    .font(.title3)
                    .foregroundStyle(categoryColor)
            }
            
            // 정보
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(place.name)
                        .font(.headline)

                    if place.hasStamp {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }

                    if place.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                    }
                }

                if !place.address.isEmpty {
                    Text(place.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    if place.isVisited {
                        Label("\(place.visitCount)회", systemImage: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    } else {
                        Label("미방문", systemImage: "circle.dashed")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }

                    if place.rating > 0 {
                        HStack(spacing: 1) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                            Text("\(place.rating)")
                        }
                        .font(.caption2)
                    }

                    if place.hasStamp, let date = place.stampCollectedAt {
                        HStack(spacing: 2) {
                            Image(systemName: "checkmark.seal.fill")
                            Text(date, style: .date)
                        }
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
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

#Preview {
    PlaceListView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}
