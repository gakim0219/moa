import Foundation

struct WealthSummary: Equatable {
    var netWorthKRW: Decimal
    var totalAssetsKRW: Decimal
    var totalLiabilitiesKRW: Decimal
    var investmentsKRW: Decimal
    var byType: [AssetType: Decimal]
    var byOwner: [OwnerType: Decimal]

    static let empty = WealthSummary(
        netWorthKRW: 0,
        totalAssetsKRW: 0,
        totalLiabilitiesKRW: 0,
        investmentsKRW: 0,
        byType: [:],
        byOwner: [:]
    )
}

struct WealthCalculator {
    func summary(for assets: [Asset]) -> WealthSummary {
        let activeAssets = assets.filter { !$0.isArchived }

        var totalAssets: Decimal = 0
        var totalLiabilities: Decimal = 0
        var investments: Decimal = 0
        var byType: [AssetType: Decimal] = [:]
        var byOwner: [OwnerType: Decimal] = [:]

        for asset in activeAssets {
            let signedValue = signedValueKRW(for: asset)
            let absoluteValue = absDecimal(signedValue)

            if asset.isLiability {
                totalLiabilities += absoluteValue
            } else {
                totalAssets += absoluteValue
            }

            if asset.type.isInvestment {
                investments += absoluteValue
            }

            byType[asset.type, default: 0] += signedValue
            byOwner[asset.owner, default: 0] += signedValue
        }

        return WealthSummary(
            netWorthKRW: totalAssets - totalLiabilities,
            totalAssetsKRW: totalAssets,
            totalLiabilitiesKRW: totalLiabilities,
            investmentsKRW: investments,
            byType: byType,
            byOwner: byOwner
        )
    }

    func signedValueKRW(for asset: Asset) -> Decimal {
        let rawValue = marketValueKRW(for: asset) ?? asset.currentValueKRW
        let absoluteValue = absDecimal(rawValue)
        return asset.isLiability ? -absoluteValue : absoluteValue
    }

    private func marketValueKRW(for asset: Asset) -> Decimal? {
        guard asset.isMarketPriced,
              let quantity = asset.quantity,
              let latestPrice = asset.latestPrice
        else {
            return nil
        }

        return quantity * latestPrice
    }

    private func absDecimal(_ value: Decimal) -> Decimal {
        value < 0 ? -value : value
    }
}
