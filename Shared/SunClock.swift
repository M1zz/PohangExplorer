import Foundation

/// 일출·일몰 시각 계산 (Sunrise equation, 오차 ±2분 수준).
/// 앱(호미곶 제사 잠금, 낮·밤 미션 분기)과 위젯(다음 일출)이 함께 쓴다.
enum SunClock {
    static let homigotLatitude = 36.0766
    static let homigotLongitude = 129.5696

    /// 제사가 열리는 창: 일출 45분 전부터 일출 60분 후까지.
    static let openBefore: TimeInterval = 45 * 60
    static let openAfter: TimeInterval = 60 * 60

    static var korea: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul") ?? .current
        return calendar
    }

    static func sunrise(on date: Date,
                        latitude: Double = homigotLatitude,
                        longitude: Double = homigotLongitude) -> Date? {
        event(on: date, latitude: latitude, longitude: longitude, rising: true)
    }

    static func sunset(on date: Date,
                       latitude: Double = homigotLatitude,
                       longitude: Double = homigotLongitude) -> Date? {
        event(on: date, latitude: latitude, longitude: longitude, rising: false)
    }

    /// 아직 제사 창이 닫히지 않은 가장 가까운 일출.
    static func nextSunrise(after now: Date = Date()) -> Date? {
        for offset in 0...2 {
            guard let day = korea.date(byAdding: .day, value: offset, to: now),
                  let rise = sunrise(on: day) else { continue }
            if rise.addingTimeInterval(openAfter) > now { return rise }
        }
        return nil
    }

    static func isRitualOpen(at now: Date = Date()) -> Bool {
        guard let rise = nextSunrise(after: now) else { return false }
        return now >= rise.addingTimeInterval(-openBefore)
    }

    static func isNight(at now: Date = Date()) -> Bool {
        guard let rise = sunrise(on: now), let set = sunset(on: now) else { return false }
        return now < rise || now > set
    }

    // MARK: - 계산

    private static func event(on date: Date, latitude: Double, longitude: Double, rising: Bool) -> Date? {
        let calendar = korea
        var noon = calendar.dateComponents([.year, .month, .day], from: date)
        noon.hour = 12
        guard let localNoon = calendar.date(from: noon) else { return nil }

        let julianNoon = localNoon.timeIntervalSince1970 / 86400 + 2440587.5
        let n = (julianNoon - 2451545.0 + 0.0008).rounded()
        let meanSolarTime = n - longitude / 360
        let m = normalize(357.5291 + 0.98560028 * meanSolarTime)
        let c = 1.9148 * sin(rad(m)) + 0.02 * sin(rad(2 * m)) + 0.0003 * sin(rad(3 * m))
        let lambda = normalize(m + c + 180 + 102.9372)
        let transit = 2451545.0 + meanSolarTime + 0.0053 * sin(rad(m)) - 0.0069 * sin(rad(2 * lambda))
        let declination = asin(sin(rad(lambda)) * sin(rad(23.4397)))
        let cosHour = (sin(rad(-0.833)) - sin(rad(latitude)) * sin(declination))
            / (cos(rad(latitude)) * cos(declination))
        guard (-1...1).contains(cosHour) else { return nil }
        let hourAngle = acos(cosHour) * 180 / .pi
        let julian = rising ? transit - hourAngle / 360 : transit + hourAngle / 360
        return Date(timeIntervalSince1970: (julian - 2440587.5) * 86400)
    }

    private static func rad(_ degrees: Double) -> Double { degrees * .pi / 180 }

    private static func normalize(_ degrees: Double) -> Double {
        let value = degrees.truncatingRemainder(dividingBy: 360)
        return value < 0 ? value + 360 : value
    }
}
