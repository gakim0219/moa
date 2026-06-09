import Foundation

struct RecurringRuleProcessor {
    func dueRules(
        from rules: [RecurringRule],
        existingTransactions: [Transaction],
        date: Date = .now,
        calendar: Calendar = .current
    ) -> [RecurringRule] {
        let monthKey = Self.monthKey(for: date, calendar: calendar)
        let existingKeys = Set(existingTransactions.compactMap(\.dedupeKey))

        return rules.filter { rule in
            guard rule.isActive else {
                return false
            }

            let dedupeKey = "\(rule.id.uuidString)-\(monthKey)"
            guard !existingKeys.contains(dedupeKey) else {
                return false
            }

            let dueDate = dueDate(for: rule, in: date, calendar: calendar)
            return date >= dueDate
        }
    }

    func dueDate(for rule: RecurringRule, in date: Date, calendar: Calendar = .current) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        let monthStart = calendar.date(from: components) ?? date
        let range = calendar.range(of: .day, in: .month, for: monthStart)
        let lastDay = range?.count ?? rule.dayOfMonth
        let safeDay = min(max(1, rule.dayOfMonth), lastDay)

        var dueComponents = components
        dueComponents.day = safeDay
        return calendar.date(from: dueComponents) ?? date
    }

    static func monthKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        return String(format: "%04d%02d", year, month)
    }
}
