import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query private var places: [Place]
    @Query private var visits: [Visit]
    @Query private var districts: [District]
    
    var totalPlaces: Int { places.count }
    var visitedPlaces: Int { places.filter { $0.isVisited }.count }
    var totalVisits: Int { visits.count }
    var favoriteCount: Int { places.filter { $0.isFavorite }.count }
    
    var categoryStats: [(category: PlaceCategory, count: Int)] {
        PlaceCategory.allCases.map { category in
            (category, places.filter { $0.category == category }.count)
        }
        .filter { $0.count > 0 }
        .sorted { $0.count > $1.count }
    }
    
    var recentVisits: [Visit] {
        visits.sorted { $0.visitedAt > $1.visitedAt }.prefix(5).map { $0 }
    }
    
    var visitsByMonth: [(month: String, count: Int)] {
        let calendar = Calendar.current
        var monthCounts: [String: Int] = [:]
        
        for visit in visits {
            let month = calendar.component(.month, from: visit.visitedAt)
            let year = calendar.component(.year, from: visit.visitedAt)
            let key = "\(year).\(month)월"
            monthCounts[key, default: 0] += 1
        }
        
        return monthCounts.map { ($0.key, $0.value) }
            .sorted { $0.0 < $1.0 }
            .suffix(6)
            .map { $0 }
    }
    
    var topRatedPlaces: [Place] {
        places.filter { $0.rating > 0 }
            .sorted { $0.rating > $1.rating }
            .prefix(5)
            .map { $0 }
    }
    
    var mostVisitedPlaces: [Place] {
        places.filter { $0.visitCount > 0 }
            .sorted { $0.visitCount > $1.visitCount }
            .prefix(5)
            .map { $0 }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 주요 통계
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(
                            title: "등록 장소",
                            value: "\(totalPlaces)",
                            icon: "mappin.circle.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "방문 장소",
                            value: "\(visitedPlaces)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        
                        StatCard(
                            title: "총 방문",
                            value: "\(totalVisits)",
                            icon: "figure.walk",
                            color: .orange
                        )
                        
                        StatCard(
                            title: "즐겨찾기",
                            value: "\(favoriteCount)",
                            icon: "star.fill",
                            color: .yellow
                        )
                    }
                    .padding(.horizontal)
                    
                    // 카테고리별 통계
                    if !categoryStats.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("카테고리별 장소")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart(categoryStats, id: \.category) { stat in
                                BarMark(
                                    x: .value("개수", stat.count),
                                    y: .value("카테고리", stat.category.rawValue)
                                )
                                .foregroundStyle(colorFor(stat.category))
                                .annotation(position: .trailing) {
                                    Text("\(stat.count)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(height: CGFloat(categoryStats.count * 40))
                            .padding()
                            .background(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 월별 방문 추이
                    if !visitsByMonth.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("월별 방문 추이")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Chart(visitsByMonth, id: \.month) { data in
                                LineMark(
                                    x: .value("월", data.month),
                                    y: .value("방문", data.count)
                                )
                                .foregroundStyle(.blue)
                                .symbol(Circle())
                                
                                AreaMark(
                                    x: .value("월", data.month),
                                    y: .value("방문", data.count)
                                )
                                .foregroundStyle(.blue.opacity(0.1))
                            }
                            .frame(height: 200)
                            .padding()
                            .background(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 최근 방문
                    if !recentVisits.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("최근 방문")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            VStack(spacing: 8) {
                                ForEach(recentVisits) { visit in
                                    RecentVisitRow(visit: visit)
                                }
                            }
                            .padding()
                            .background(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 인기 장소 (가장 많이 방문)
                    if !mostVisitedPlaces.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("🔥 자주 가는 장소")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            VStack(spacing: 8) {
                                ForEach(Array(mostVisitedPlaces.enumerated()), id: \.element.id) { index, place in
                                    RankingRow(rank: index + 1, place: place, valueLabel: "\(place.visitCount)회")
                                }
                            }
                            .padding()
                            .background(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 최고 평점 장소
                    if !topRatedPlaces.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("⭐️ 최고 평점 장소")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            VStack(spacing: 8) {
                                ForEach(Array(topRatedPlaces.enumerated()), id: \.element.id) { index, place in
                                    RankingRow(rank: index + 1, place: place, valueLabel: "\(place.rating)점", showStars: true)
                                }
                            }
                            .padding()
                            .background(.white)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    // 탐험 추천
                    UnexploredRecommendation(districts: districts)
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("통계")
            .background(Color(.systemGroupedBackground))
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

// MARK: - 통계 카드
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text(value)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                    
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }
}

// MARK: - 최근 방문 행
struct RecentVisitRow: View {
    let visit: Visit
    
    var body: some View {
        HStack {
            Image(systemName: visit.place?.category.icon ?? "mappin")
                .foregroundStyle(.blue)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(visit.place?.name ?? "알 수 없음")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(visit.visitedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if visit.rating > 0 {
                HStack(spacing: 1) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(.yellow)
                    Text("\(visit.rating)")
                        .font(.caption)
                }
            }
        }
    }
}

// MARK: - 랭킹 행
struct RankingRow: View {
    let rank: Int
    let place: Place
    let valueLabel: String
    var showStars: Bool = false
    
    var body: some View {
        HStack {
            Text("\(rank)")
                .font(.headline)
                .foregroundStyle(rank <= 3 ? .orange : .secondary)
                .frame(width: 24)
            
            Image(systemName: place.category.icon)
                .foregroundStyle(.blue)
            
            Text(place.name)
                .font(.subheadline)
                .lineLimit(1)
            
            Spacer()
            
            if showStars {
                HStack(spacing: 1) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= place.rating ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }
            } else {
                Text(valueLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - 탐험 추천
struct UnexploredRecommendation: View {
    let districts: [District]
    
    var unexploredDistricts: [District] {
        districts.filter { !$0.isExplored }.shuffled().prefix(3).map { $0 }
    }
    
    var body: some View {
        if !unexploredDistricts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("🗺️ 탐험 추천")
                        .font(.headline)
                    
                    Spacer()
                    
                    Text("미탐험 \(districts.filter { !$0.isExplored }.count)곳")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 8) {
                    ForEach(unexploredDistricts) { district in
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundStyle(.orange)
                            
                            Text(district.name)
                                .font(.subheadline)
                            
                            Spacer()
                            
                            Text("탐험하러 가기")
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                        .padding()
                        .background(.orange.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
            .padding()
            .background(.white)
            .cornerRadius(12)
        }
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}
