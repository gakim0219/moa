import Foundation

struct MockQuoteProvider: QuoteProvider {
    func fetchQuotes(for assets: [Asset]) async throws -> [QuoteResult] {
        try await Task.sleep(nanoseconds: 450_000_000)

        return assets.compactMap { asset in
            guard asset.isMarketPriced,
                  let symbol = asset.symbol,
                  let market = asset.market
            else {
                return nil
            }

            return QuoteResult(
                provider: "Mock",
                market: market,
                symbol: symbol,
                price: price(for: symbol, fallback: asset.latestPrice ?? asset.manualValue),
                currency: .krw,
                fetchedAt: .now
            )
        }
    }

    private func price(for symbol: String, fallback: Decimal) -> Decimal {
        switch symbol.uppercased() {
        case "005930":
            return 73_400
        case "AAPL":
            return 319_500
        case "BTC":
            return 134_900_000
        case "ETH":
            return 4_850_000
        default:
            return fallback
        }
    }
}
