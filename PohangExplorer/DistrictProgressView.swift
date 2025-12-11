import SwiftUI
import SwiftData

struct DistrictProgressView: View {
    @Query(sort: \District.name) private var districts: [District]
    @Query private var places: [Place]
    
    @State private var selectedTab = 0
    
    var bukguDistricts: [District] {
        districts.filter { $0.name.hasPrefix("북구") }
    }
    
    var namguDistricts: [District] {
        districts.filter { $0.name.hasPrefix("남구") }
    }
    
    var overallProgress: Double {
        guard !districts.isEmpty else { return 0 }
        let explored = districts.filter { $0.isExplored }.count
        return Double(explored) / Double(districts.count)
    }
    
    var bukguProgress: Double {
        guard !bukguDistricts.isEmpty else { return 0 }
        let explored = bukguDistricts.filter { $0.isExplored }.count
        return Double(explored) / Double(bukguDistricts.count)
    }
    
    var namguProgress: Double {
        guard !namguDistricts.isEmpty else { return 0 }
        let explored = namguDistricts.filter { $0.isExplored }.count
        return Double(explored) / Double(namguDistricts.count)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 전체 진행률
                    OverallProgressCard(
                        progress: overallProgress,
                        exploredCount: districts.filter { $0.isExplored }.count,
                        totalCount: districts.count
                    )
                    .padding(.horizontal)
                    
                    // 구별 진행률
                    HStack(spacing: 16) {
                        DistrictProgressCard(
                            title: "북구",
                            progress: bukguProgress,
                            exploredCount: bukguDistricts.filter { $0.isExplored }.count,
                            totalCount: bukguDistricts.count,
                            color: .blue
                        )
                        
                        DistrictProgressCard(
                            title: "남구",
                            progress: namguProgress,
                            exploredCount: namguDistricts.filter { $0.isExplored }.count,
                            totalCount: namguDistricts.count,
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    // 탭 선택
                    Picker("지역", selection: $selectedTab) {
                        Text("북구").tag(0)
                        Text("남구").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // 지역 목록
                    LazyVStack(spacing: 8) {
                        ForEach(selectedTab == 0 ? bukguDistricts : namguDistricts) { district in
                            DistrictRow(district: district)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("탐험 진행률")
            .background(Color(.systemGroupedBackground))
        }
    }
}

// MARK: - 전체 진행률 카드
struct OverallProgressCard: View {
    let progress: Double
    let exploredCount: Int
    let totalCount: Int
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("포항 탐험 진행률")
                        .font(.headline)
                    
                    Text("\(exploredCount)/\(totalCount) 지역 탐험")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.blue)
            }
            
            // 프로그레스 바
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.gray.opacity(0.2))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress, height: 12)
                }
            }
            .frame(height: 12)
            
            // 동기부여 메시지
            Text(motivationalMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
    
    var motivationalMessage: String {
        switch progress {
        case 0..<0.1:
            return "🚀 포항 탐험을 시작해보세요!"
        case 0.1..<0.3:
            return "👍 좋은 시작이에요! 계속 탐험해보세요."
        case 0.3..<0.5:
            return "🔥 절반에 가까워지고 있어요!"
        case 0.5..<0.7:
            return "⭐️ 절반을 넘었어요! 대단해요!"
        case 0.7..<0.9:
            return "🎯 거의 다 왔어요! 조금만 더!"
        case 0.9..<1:
            return "🏆 완주까지 얼마 안 남았어요!"
        default:
            return "🎉 축하합니다! 포항 정복 완료!"
        }
    }
}

// MARK: - 구별 진행률 카드
struct DistrictProgressCard: View {
    let title: String
    let progress: Double
    let exploredCount: Int
    let totalCount: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.headline)
            
            ZStack {
                Circle()
                    .stroke(.gray.opacity(0.2), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack {
                    Text("\(Int(progress * 100))%")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("\(exploredCount)/\(totalCount)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 100, height: 100)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
}

// MARK: - 지역 행
struct DistrictRow: View {
    @Bindable var district: District
    
    var body: some View {
        HStack {
            // 탐험 상태 아이콘
            ZStack {
                Circle()
                    .fill(district.isExplored ? .green.opacity(0.2) : .gray.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: district.isExplored ? "checkmark.circle.fill" : "circle.dashed")
                    .foregroundStyle(district.isExplored ? .green : .gray)
            }
            
            // 지역 정보
            VStack(alignment: .leading, spacing: 2) {
                Text(district.name.components(separatedBy: " ").last ?? district.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if district.totalPlacesCount > 0 {
                    Text("\(district.visitedPlacesCount)/\(district.totalPlacesCount) 장소")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // 상태 라벨
            if district.isExplored {
                Text("탐험 완료")
                    .font(.caption)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.green.opacity(0.1))
                    .cornerRadius(8)
            } else {
                Text("미탐험")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.orange.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(.white)
        .cornerRadius(12)
    }
}

#Preview {
    DistrictProgressView()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}
