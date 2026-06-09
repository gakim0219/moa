import Foundation

struct QuoteResult: Equatable {
    var provider: String
    var market: String
    var symbol: String
    var price: Decimal
    var currency: CurrencyCode
    var fetchedAt: Date
}

protocol QuoteProvider {
    func fetchQuotes(for assets: [Asset]) async throws -> [QuoteResult]
}
