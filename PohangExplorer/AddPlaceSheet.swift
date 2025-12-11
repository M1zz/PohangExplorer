import SwiftUI
import SwiftData
import MapKit
import PhotosUI

struct AddPlaceSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var districts: [District]
    
    var initialCoordinate: CLLocationCoordinate2D?
    
    @State private var name = ""
    @State private var address = ""
    @State private var memo = ""
    @State private var category: PlaceCategory = .etc
    @State private var rating = 0
    @State private var selectedDistrict: District?
    @State private var markAsVisited = true
    
    @State private var latitude: Double = 36.0190
    @State private var longitude: Double = 129.3435
    
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    
    @State private var searchText = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching = false
    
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
                
                Section("장소 검색") {
                    HStack {
                        TextField("장소 검색...", text: $searchText)
                        
                        if isSearching {
                            ProgressView()
                        } else {
                            Button("검색") {
                                searchPlace()
                            }
                        }
                    }
                    
                    if !searchResults.isEmpty {
                        ForEach(searchResults, id: \.self) { item in
                            Button {
                                selectSearchResult(item)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(item.name ?? "이름 없음")
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                    
                                    if let address = item.placemark.title {
                                        Text(address)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                
                Section("위치 좌표") {
                    HStack {
                        Text("위도")
                        Spacer()
                        TextField("위도", value: $latitude, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                    
                    HStack {
                        Text("경도")
                        Spacer()
                        TextField("경도", value: $longitude, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                    
                    // 미니 지도
                    Map {
                        Marker(name.isEmpty ? "새 장소" : name, coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
                    }
                    .frame(height: 150)
                    .cornerRadius(8)
                }
                
                Section("방문 기록") {
                    Toggle("방문 완료로 표시", isOn: $markAsVisited)
                    
                    if markAsVisited {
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
                }
                
                Section("메모") {
                    TextEditor(text: $memo)
                        .frame(minHeight: 80)
                }
                
                Section("사진") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if let photoData, let uiImage = UIImage(data: photoData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 150)
                                .clipped()
                                .cornerRadius(8)
                        } else {
                            Label("사진 추가", systemImage: "photo.badge.plus")
                        }
                    }
                    .onChange(of: selectedPhoto) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                photoData = data
                            }
                        }
                    }
                }
            }
            .navigationTitle("새 장소 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        savePlace()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear {
                if let coord = initialCoordinate {
                    latitude = coord.latitude
                    longitude = coord.longitude
                }
            }
        }
    }
    
    private func searchPlace() {
        guard !searchText.isEmpty else { return }
        
        isSearching = true
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        request.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 36.0190, longitude: 129.3435),
            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            isSearching = false
            
            if let response {
                searchResults = Array(response.mapItems.prefix(5))
            }
        }
    }
    
    private func selectSearchResult(_ item: MKMapItem) {
        name = item.name ?? ""
        address = item.placemark.title ?? ""
        latitude = item.placemark.coordinate.latitude
        longitude = item.placemark.coordinate.longitude
        searchResults = []
        searchText = ""
        
        // 카테고리 자동 추정
        if let category = item.pointOfInterestCategory {
            switch category {
            case .restaurant, .foodMarket:
                self.category = .restaurant
            case .cafe:
                self.category = .cafe
            case .museum, .theater, .library:
                self.category = .culture
            case .park, .beach, .nationalPark:
                self.category = .nature
            case .store:
                self.category = .shopping
            default:
                self.category = .tourist
            }
        }
        
        // 지역 자동 매칭
        findNearestDistrict()
    }
    
    private func findNearestDistrict() {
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
        
        selectedDistrict = nearestDistrict
    }
    
    private func savePlace() {
        let place = Place(
            name: name,
            address: address,
            latitude: latitude,
            longitude: longitude,
            category: category,
            memo: memo,
            rating: rating,
            district: selectedDistrict
        )
        
        place.isVisited = markAsVisited
        place.photoData = photoData
        
        if markAsVisited {
            let visit = Visit(place: place, memo: memo, rating: rating)
            modelContext.insert(visit)
        }
        
        modelContext.insert(place)
        
        // 지역 탐험 상태 업데이트
        if let district = selectedDistrict {
            district.isExplored = true
        }
        
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddPlaceSheet()
        .modelContainer(for: [Place.self, Visit.self, District.self], inMemory: true)
}
