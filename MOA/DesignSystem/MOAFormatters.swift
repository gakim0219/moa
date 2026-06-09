import Foundation

enum MOAFormatters {
    static func krw(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "KRW"
        formatter.currencySymbol = "₩"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: value as NSDecimalNumber) ?? "₩0"
    }

    static func compactKRW(_ value: Decimal) -> String {
        let doubleValue = Double(truncating: value as NSDecimalNumber)
        let billion = doubleValue / 100_000_000
        return String(format: "₩%.1f억", billion)
    }

    static func dateTime(_ date: Date?) -> String {
        guard let date else {
            return "아직 없음"
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일 HH:mm"
        return formatter.string(from: date)
    }
}
