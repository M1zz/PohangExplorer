import SwiftUI
import SwiftData
import MapKit
import PhotosUI

struct PlaceDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var place: Place
    
    @State private var showingVisitSheet = false
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 사진 영역
                    if let photoData = place.photoData,
                       let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 200)
                            .clipped()
                    } else {
                        ZStack {
                            Rectangle()
                                .fill(.gray.opacity(0.2))
                            
                            Image(systemName: place.category.icon)
                                .font(.system(size: 60))
                                .foregroundStyle(.gray)
                        }
                        .frame(height: 200)
                    }
                    
                    VStack(spacing: 16) {
                        // 기본 정보
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label(place.category.rawValue, systemImage: place.category.icon)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.blue.opacity(0.1))
                                    .cornerRadius(8)
                                
                                Spacer()
                                
                                Button {
                                    place.isFavorite.toggle()
                                    try? modelContext.save()
                                } label: {
                                    Image(systemName: place.isFavorite ? "star.fill" : "star")
                                        .font(.title2)
                                        .foregroundStyle(place.isFavorite ? .yellow : .gray)
                                }
                            }
                            
                            Text(place.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if !place.address.isEmpty {
                                Label(place.address, systemImage: "mappin.circle")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            if place.rating > 0 {
                                HStack(spacing: 2) {
                                    ForEach(1...5, id: \.self) { star in
                                        Image(systemName: star <= place.rating ? "star.fill" : "star")
                                            .foregroundStyle(.yellow)
                                    }
                                    
                                    Text("(\(place.rating)점)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        Divider()
                        
                        // 방문 통계
                        HStack(spacing: 30) {
                            StatItem(
                                icon: "checkmark.circle.fill",
                                value: "\(place.visitCount)",
                                label: "방문 횟수",
                                color: .green
                            )
                            
                            StatItem(
                                icon: "calendar",
                                value: place.lastVisitDate?.formatted(date: .abbreviated, time: .omitted) ?? "-",
                                label: "마지막 방문",
                                color: .blue
                            )
                            
                            StatItem(
                                icon: "clock",
                                value: place.createdAt.formatted(date: .abbreviated, time: .omitted),
                                label: "등록일",
                                color: .orange
                            )
                        }
                        .padding()
                        .background(.gray.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        // 메모
                        if !place.memo.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("메모")
                                    .font(.headline)
                                
                                Text(place.memo)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(.gray.opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        
                        // 지도
                        VStack(alignment: .leading, spacing: 8) {
                            Text("위치")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            Map {
                                Marker(place.name, coordinate: place.coordinate)
                            }
                            .frame(height: 200)
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        
                        // 방문 기록 목록
                        if let visits = place.visits, !visits.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("방문 기록")
                                    .font(.headline)
                                
                                ForEach(visits.sorted { $0.visitedAt > $1.visitedAt }) { visit in
                                    VisitRow(visit: visit)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // 액션 버튼들
                        VStack(spacing: 12) {
                            Button {
                                showingVisitSheet = true
                            } label: {
                                Label("방문 기록 추가", systemImage: "plus.circle.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.blue)
                                    .foregroundStyle(.white)
                                    .cornerRadius(12)
                            }
                            
                            HStack(spacing: 12) {
                                Button {
                                    openInMaps()
                                } label: {
                                    Label("지도 앱", systemImage: "map")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(.green)
                                        .foregroundStyle(.white)
                                        .cornerRadius(12)
                                }
                                
                                Button {
                                    showingDeleteAlert = true
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(.red)
                                        .foregroundStyle(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("장소 상세")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("편집") {
                        showingEditSheet = true
                    }
                }
            }
            .sheet(isPresented: $showingVisitSheet) {
                AddVisitSheet(place: place)
            }
            .sheet(isPresented: $showingEditSheet) {
                EditPlaceSheet(place: place)
            }
            .alert("장소 삭제", isPresented: $showingDeleteAlert) {
                Button("취소", role: .cancel) {}
                Button("삭제", role: .destructive) {
                    deletePlace()
                }
            } message: {
                Text("'\(place.name)'을(를) 삭제하시겠습니까? 모든 방문 기록도 함께 삭제됩니다.")
            }
        }
    }
    
    private func openInMaps() {
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: place.coordinate))
        mapItem.name = place.name
        mapItem.openInMaps()
    }
    
    private func deletePlace() {
        modelContext.delete(place)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - 통계 아이템
struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 방문 기록 행
struct VisitRow: View {
    let visit: Visit
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(visit.visitedAt.formatted(date: .long, time: .shortened))
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if !visit.memo.isEmpty {
                    Text(visit.memo)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            if visit.rating > 0 {
                HStack(spacing: 1) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= visit.rating ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }
            }
        }
        .padding()
        .background(.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - 방문 기록 추가 시트
struct AddVisitSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let place: Place
    
    @State private var memo = ""
    @State private var rating = 0
    @State private var visitDate = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("방문 정보") {
                    DatePicker("방문 일시", selection: $visitDate)
                    
                    VStack(alignment: .leading) {
                        Text("평점")
                        HStack {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundStyle(.yellow)
                                    .onTapGesture {
                                        rating = star
                                    }
                            }
                        }
                    }
                }
                
                Section("메모") {
                    TextEditor(text: $memo)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("방문 기록 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveVisit()
                    }
                }
            }
        }
    }
    
    private func saveVisit() {
        let visit = Visit(place: place, memo: memo, rating: rating)
        visit.visitedAt = visitDate
        
        place.isVisited = true
        if rating > 0 {
            place.rating = rating
        }
        
        modelContext.insert(visit)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - 장소 편집 시트
struct EditPlaceSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var districts: [District]
    
    @Bindable var place: Place
    
    @State private var name: String = ""
    @State private var address: String = ""
    @State private var memo: String = ""
    @State private var category: PlaceCategory = .etc
    @State private var rating: Int = 0
    @State private var selectedDistrict: District?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("기본 정보") {
                    TextField("장소 이름", text: $name)
                    TextField("주소", text: $address)
                    
                    Picker("카테고리", selection: $category) {
                        ForEach(PlaceCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon)
                                .tag(cat)
                        }
                    }
                    
                    Picker("지역", selection: $selectedDistrict) {
                        Text("선택 안 함").tag(nil as District?)
                        ForEach(districts) { district in
                            Text(district.name).tag(district as District?)
                        }
                    }
                }
                
                Section("평점") {
                    HStack {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= rating ? "star.fill" : "star")
                                .font(.title2)
                                .foregroundStyle(.yellow)
                                .onTapGesture {
                                    rating = star
                                }
                        }
                    }
                }
                
                Section("메모") {
                    TextEditor(text: $memo)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("장소 편집")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveChanges()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                name = place.name
                address = place.address
                memo = place.memo
                category = place.category
                rating = place.rating
                selectedDistrict = place.district
            }
        }
    }
    
    private func saveChanges() {
        place.name = name
        place.address = address
        place.memo = memo
        place.category = category
        place.rating = rating
        place.district = selectedDistrict
        
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Place.self, Visit.self, District.self, configurations: config)
    
    let place = Place(
        name: "호미곶 해맞이 광장",
        address: "경북 포항시 남구 호미곶면",
        latitude: 36.0761,
        longitude: 129.5681,
        category: .tourist
    )
    place.isVisited = true
    place.rating = 5
    place.memo = "일출이 정말 아름다운 곳"
    
    container.mainContext.insert(place)
    
    return PlaceDetailView(place: place)
        .modelContainer(container)
}
