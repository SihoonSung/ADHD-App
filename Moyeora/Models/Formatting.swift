import Foundation

enum DateHelper {
    static let calendar = Calendar(identifier: .gregorian)

    // "M/d (E)" 한국어 라벨, 예: "4/20 (토)"
    static func label(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = "M/d (E)"
        return f.string(from: date)
    }

    /// 오늘 자정 기준 남은 일수. 오늘=0, 내일=1, 어제=-1
    static func daysUntil(_ date: Date) -> Int {
        let start = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: date)
        return calendar.dateComponents([.day], from: start, to: target).day ?? 0
    }

    /// "D-3", "D-DAY", "D+2" 형태
    static func dDayText(_ date: Date) -> String {
        let d = daysUntil(date)
        if d == 0 { return "D-DAY" }
        return d > 0 ? "D-\(d)" : "D+\(-d)"
    }
}

extension Meeting {
    var confirmedDate: Date? {
        dateOptions.first(where: { $0.id == confirmedDateId })?.date
    }
    var confirmedPlace: PlaceOption? {
        placeOptions.first(where: { $0.id == confirmedPlaceId })
    }
}
