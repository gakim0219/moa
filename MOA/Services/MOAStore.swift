import Combine
import Foundation

@MainActor
final class MOAStore: ObservableObject {
    @Published var assets: [Asset]
    @Published var transactions: [Transaction]
    @Published var recurringRules: [RecurringRule]
    @Published var settings = AppSettings()
    @Published var isRefreshingQuotes = false
    @Published var quoteRefreshMessage: String?

    private let calculator = WealthCalculator()
    private let quoteProvider: QuoteProvider

    init(quoteProvider: QuoteProvider = MockQuoteProvider()) {
        let sample = SamplePortfolio.makeAssets()
        self.assets = sample.assets
        self.transactions = sample.transactions
        self.recurringRules = sample.recurringRules
        self.quoteProvider = quoteProvider
    }

    var summary: WealthSummary {
        calculator.summary(for: assets)
    }

    var trendPoints: [TrendPoint] {
        [
            TrendPoint(label: "1월", value: 398_000_000),
            TrendPoint(label: "2월", value: 412_000_000),
            TrendPoint(label: "3월", value: 431_000_000),
            TrendPoint(label: "4월", value: 455_000_000),
            TrendPoint(label: "5월", value: 474_900_000),
            TrendPoint(label: "6월", value: Double(truncating: summary.netWorthKRW as NSDecimalNumber))
        ]
    }

    var allocationSlices: [AllocationSlice] {
        summary.byType
            .filter { $0.key != .loan }
            .map { AllocationSlice(name: $0.key.displayName, value: max(0, Double(truncating: $0.value as NSDecimalNumber))) }
            .sorted { $0.value > $1.value }
    }

    var latestQuoteDate: Date? {
        assets.compactMap(\.latestQuoteAt).max()
    }

    func addAsset(_ asset: Asset) {
        assets.insert(asset, at: 0)
    }

    func archive(_ asset: Asset) {
        guard let index = assets.firstIndex(where: { $0.id == asset.id }) else {
            return
        }

        assets[index].isArchived = true
        assets[index].updatedAt = .now
    }

    func refreshQuotes() async {
        guard !isRefreshingQuotes else {
            return
        }

        isRefreshingQuotes = true
        quoteRefreshMessage = nil
        defer { isRefreshingQuotes = false }

        do {
            let results = try await quoteProvider.fetchQuotes(for: assets)
            applyQuoteResults(results)
            settings.lastQuoteRefreshAt = .now
            quoteRefreshMessage = "시세를 갱신했습니다."
        } catch {
            quoteRefreshMessage = "시세 갱신에 실패했습니다. 기존 값을 유지합니다."
        }
    }

    private func applyQuoteResults(_ results: [QuoteResult]) {
        for result in results {
            guard let index = assets.firstIndex(where: { $0.symbol == result.symbol && $0.market == result.market }) else {
                continue
            }

            assets[index].latestPrice = result.price
            assets[index].latestPriceCurrency = result.currency
            assets[index].latestQuoteAt = result.fetchedAt
            assets[index].quoteProvider = result.provider

            if let quantity = assets[index].quantity {
                let value = quantity * result.price
                assets[index].manualValue = value
                assets[index].currentValueKRW = value
            }

            assets[index].updatedAt = .now
        }
    }
}

enum SamplePortfolio {
    static func makeAssets() -> (assets: [Asset], transactions: [Transaction], recurringRules: [RecurringRule]) {
        let cash = Asset(
            name: "생활비 현금",
            type: .cash,
            owner: .joint,
            manualValue: 12_300_000
        )

        let deposit = Asset(
            name: "정기예금",
            type: .deposit,
            owner: .joint,
            manualValue: 84_000_000
        )

        let samsung = Asset(
            name: "삼성전자",
            type: .stock,
            owner: .me,
            manualValue: 43_200_000,
            symbol: "005930",
            market: "KRX",
            quantity: 600,
            averagePrice: 66_000,
            latestPrice: 72_000,
            latestPriceCurrency: .krw,
            latestQuoteAt: Calendar.current.date(byAdding: .hour, value: -3, to: .now),
            quoteProvider: "Mock"
        )

        let apple = Asset(
            name: "Apple",
            type: .stock,
            owner: .spouse,
            manualValue: 38_000_000,
            symbol: "AAPL",
            market: "NASDAQ",
            quantity: 120,
            averagePrice: 245_000,
            latestPrice: 316_667,
            latestPriceCurrency: .krw,
            latestQuoteAt: Calendar.current.date(byAdding: .hour, value: -3, to: .now),
            quoteProvider: "Mock"
        )

        let bitcoin = Asset(
            name: "Bitcoin",
            type: .crypto,
            owner: .joint,
            manualValue: 24_000_000,
            symbol: "BTC",
            market: "UPBIT",
            quantity: Decimal(string: "0.18") ?? 0.18,
            averagePrice: 110_000_000,
            latestPrice: 133_333_333,
            latestPriceCurrency: .krw,
            latestQuoteAt: Calendar.current.date(byAdding: .hour, value: -2, to: .now),
            quoteProvider: "Mock"
        )

        let pension = Asset(
            name: "개인연금",
            type: .pension,
            owner: .me,
            manualValue: 56_800_000
        )

        let realEstate = Asset(
            name: "아파트",
            type: .realEstate,
            owner: .joint,
            manualValue: 410_000_000
        )

        let car = Asset(
            name: "패밀리카",
            type: .car,
            owner: .joint,
            manualValue: 32_000_000
        )

        let loan = Asset(
            name: "주택담보대출",
            type: .loan,
            owner: .joint,
            manualValue: 215_000_000,
            loanPrincipal: 215_000_000,
            interestRate: Decimal(string: "3.8"),
            loanMaturityDate: Calendar.current.date(byAdding: .year, value: 22, to: .now)
        )

        let transactions = [
            Transaction(assetId: cash.id, type: .income, amount: 8_500_000, memo: "급여"),
            Transaction(assetId: cash.id, type: .expense, amount: -1_200_000, memo: "관리비"),
            Transaction(assetId: deposit.id, type: .adjustment, amount: 2_000_000, memo: "예금 추가")
        ]

        let recurringRules = [
            RecurringRule(
                id: UUID(),
                title: "급여",
                targetAssetId: cash.id,
                dayOfMonth: 25,
                amount: 8_500_000,
                currency: .krw,
                type: .income,
                isActive: true,
                lastAppliedMonth: nil,
                createdAt: .now,
                updatedAt: .now
            )
        ]

        return (
            assets: [cash, deposit, samsung, apple, bitcoin, pension, realEstate, car, loan],
            transactions: transactions,
            recurringRules: recurringRules
        )
    }
}
