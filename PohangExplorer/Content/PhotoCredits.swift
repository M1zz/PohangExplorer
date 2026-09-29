import Foundation

/// 대화에 끼워 넣는 실사 사진과 출처.
/// 모두 위키미디어 공용에서 상업적 이용이 허용된 사진이다. 출처 표기가 라이선스 조건이다.
struct PhotoCredit: Identifiable {
    let asset: String
    let caption: String
    let author: String
    let license: String
    let source: URL

    var id: String { asset }
    var attribution: String { "\(author) · \(license) · 위키미디어 공용" }
}

enum PhotoCredits {
    static func credit(_ asset: String) -> PhotoCredit? {
        all.first { $0.asset == asset }
    }

    static let all: [PhotoCredit] = [
        PhotoCredit(asset: "photo_jukdo_grains", caption: "죽도시장 곡물 가게",
                    author: "Yagobo79", license: "퍼블릭 도메인",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:SpiceDisplay.jpg")!),
        PhotoCredit(asset: "photo_spacewalk_dusk", caption: "해 질 녘 스페이스워크",
                    author: "Fixateur", license: "CC BY-SA 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:SpaceWalk_(walkable_sculpture,_Pohang_2021)_Mutter_Genth_03.jpg")!),
        PhotoCredit(asset: "photo_yeongildae_pavilion", caption: "영일대 해상누각",
                    author: "Choi2451", license: "CC BY-SA 3.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Yeongildae_Pavilion_on_September_19th,_2016.jpg")!),
        PhotoCredit(asset: "photo_yeongildae_night", caption: "밤의 영일대 해수욕장",
                    author: "Choi2451", license: "CC BY-SA 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Yeongildae_Beach_at_night_on_March_2nd,_2019.jpg")!),
        PhotoCredit(asset: "photo_canal_cruise", caption: "포항운하 크루즈",
                    author: "Dlcl5213", license: "CC BY-SA 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Pohang_canal.jpg")!),
        PhotoCredit(asset: "photo_steelworks_beach", caption: "송도 해변에서 본 제철소",
                    author: "Narnars0", license: "CC BY-SA 3.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:POSCO.jpg")!),
        PhotoCredit(asset: "photo_oeosa", caption: "오어사",
                    author: "한국학중앙연구원", license: "공공누리 제1유형",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Encykorea-%ED%8F%AC%ED%95%AD_%EC%98%A4%EC%96%B4%EC%82%AC.jpg")!),
        PhotoCredit(asset: "photo_guryongpo_street", caption: "구룡포 근대문화역사거리",
                    author: "Altostratus", license: "CC BY-SA 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Guryongpo_japanese_street.jpg")!),
        PhotoCredit(asset: "photo_naeyeon_falls", caption: "내연산 계곡의 폭포",
                    author: "Raki_Man", license: "CC BY 3.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Naeyeonsan.jpg")!),
        PhotoCredit(asset: "photo_homigot_land", caption: "상생의 손 · 육지의 왼손",
                    author: "Mobius6", license: "CC BY 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Homigot_20240113_004.jpg")!),
        PhotoCredit(asset: "photo_homigot_sea", caption: "상생의 손 · 바다의 오른손",
                    author: "Mobius6", license: "CC BY 4.0",
                    source: URL(string: "https://commons.wikimedia.org/wiki/File:Homigot_20240113_007.jpg")!),
    ]
}
