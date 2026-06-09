import Foundation

enum AssetType: String, CaseIterable, Codable, Identifiable {
    case cash
    case deposit
    case stock
    case crypto
    case pension
    case realEstate
    case car
    case loan

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cash:
            return "현금"
        case .deposit:
            return "예금"
        case .stock:
            return "주식"
        case .crypto:
            return "코인"
        case .pension:
            return "연금"
        case .realEstate:
            return "부동산"
        case .car:
            return "자동차"
        case .loan:
            return "대출"
        }
    }

    var systemImageName: String {
        switch self {
        case .cash:
            return "banknote.fill"
        case .deposit:
            return "building.columns.fill"
        case .stock:
            return "chart.line.uptrend.xyaxis"
        case .crypto:
            return "bitcoinsign.circle.fill"
        case .pension:
            return "leaf.fill"
        case .realEstate:
            return "house.fill"
        case .car:
            return "car.fill"
        case .loan:
            return "minus.circle.fill"
        }
    }

    var isInvestment: Bool {
        self == .stock || self == .crypto || self == .pension
    }
}

enum OwnerType: String, CaseIterable, Codable, Identifiable {
    case me
    case spouse
    case joint

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .me:
            return "나"
        case .spouse:
            return "아내"
        case .joint:
            return "공동"
        }
    }
}

enum CurrencyCode: String, CaseIterable, Codable, Identifiable {
    case krw = "KRW"
    case usd = "USD"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .krw:
            return "₩"
        case .usd:
            return "$"
        }
    }
}

enum TransactionType: String, CaseIterable, Codable, Identifiable {
    case income
    case expense
    case adjustment
    case recurringApplied

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .income:
            return "수입"
        case .expense:
            return "소비"
        case .adjustment:
            return "조정"
        case .recurringApplied:
            return "자동 반영"
        }
    }
}

struct Asset: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var type: AssetType
    var owner: OwnerType
    var currency: CurrencyCode
    var manualValue: Decimal
    var currentValueKRW: Decimal
    var memo: String
    var isArchived: Bool
    var createdAt: Date
    var updatedAt: Date

    var symbol: String?
    var market: String?
    var quantity: Decimal?
    var averagePrice: Decimal?
    var latestPrice: Decimal?
    var latestPriceCurrency: CurrencyCode?
    var latestQuoteAt: Date?
    var quoteProvider: String?

    var loanPrincipal: Decimal?
    var interestRate: Decimal?
    var loanMaturityDate: Date?

    init(
        id: UUID = UUID(),
        name: String,
        type: AssetType,
        owner: OwnerType,
        currency: CurrencyCode = .krw,
        manualValue: Decimal,
        currentValueKRW: Decimal? = nil,
        memo: String = "",
        isArchived: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        symbol: String? = nil,
        market: String? = nil,
        quantity: Decimal? = nil,
        averagePrice: Decimal? = nil,
        latestPrice: Decimal? = nil,
        latestPriceCurrency: CurrencyCode? = nil,
        latestQuoteAt: Date? = nil,
        quoteProvider: String? = nil,
        loanPrincipal: Decimal? = nil,
        interestRate: Decimal? = nil,
        loanMaturityDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.owner = owner
        self.currency = currency
        self.manualValue = manualValue
        self.currentValueKRW = currentValueKRW ?? manualValue
        self.memo = memo
        self.isArchived = isArchived
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.symbol = symbol
        self.market = market
        self.quantity = quantity
        self.averagePrice = averagePrice
        self.latestPrice = latestPrice
        self.latestPriceCurrency = latestPriceCurrency
        self.latestQuoteAt = latestQuoteAt
        self.quoteProvider = quoteProvider
        self.loanPrincipal = loanPrincipal
        self.interestRate = interestRate
        self.loanMaturityDate = loanMaturityDate
    }

    var isLiability: Bool {
        type == .loan
    }

    var isMarketPriced: Bool {
        type == .stock || type == .crypto
    }
}

struct Transaction: Identifiable, Codable, Equatable {
    var id: UUID
    var assetId: UUID
    var type: TransactionType
    var amount: Decimal
    var currency: CurrencyCode
    var occurredAt: Date
    var memo: String
    var recurringRuleId: UUID?
    var dedupeKey: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        assetId: UUID,
        type: TransactionType,
        amount: Decimal,
        currency: CurrencyCode = .krw,
        occurredAt: Date = .now,
        memo: String = "",
        recurringRuleId: UUID? = nil,
        dedupeKey: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.assetId = assetId
        self.type = type
        self.amount = amount
        self.currency = currency
        self.occurredAt = occurredAt
        self.memo = memo
        self.recurringRuleId = recurringRuleId
        self.dedupeKey = dedupeKey
        self.createdAt = createdAt
    }
}

struct RecurringRule: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var targetAssetId: UUID
    var dayOfMonth: Int
    var amount: Decimal
    var currency: CurrencyCode
    var type: TransactionType
    var isActive: Bool
    var lastAppliedMonth: String?
    var createdAt: Date
    var updatedAt: Date
}

struct QuoteSnapshot: Identifiable, Codable, Equatable {
    var id: UUID
    var provider: String
    var market: String
    var symbol: String
    var price: Decimal
    var currency: CurrencyCode
    var fetchedAt: Date
    var status: String
}

struct FXRateSnapshot: Identifiable, Codable, Equatable {
    var id: UUID
    var baseCurrency: CurrencyCode
    var quoteCurrency: CurrencyCode
    var rate: Decimal
    var provider: String
    var fetchedAt: Date
}

struct AppSettings: Codable, Equatable {
    var baseCurrency: CurrencyCode = .krw
    var householdName: String = "모아"
    var lastQuoteRefreshAt: Date?
    var lastRecurringRuleCheckAt: Date?
    var cloudSharingEnabled: Bool = false
}

struct TrendPoint: Identifiable, Equatable {
    let id = UUID()
    let label: String
    let value: Double
}

struct AllocationSlice: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let value: Double
}
