import XCTest
@testable import MOA

final class WealthCalculatorTests: XCTestCase {
    func testNetWorthSubtractsLoans() {
        let assets = [
            Asset(name: "예금", type: .deposit, owner: .joint, manualValue: 100_000_000),
            Asset(name: "대출", type: .loan, owner: .joint, manualValue: 30_000_000)
        ]

        let summary = WealthCalculator().summary(for: assets)

        XCTAssertEqual(summary.totalAssetsKRW, 100_000_000)
        XCTAssertEqual(summary.totalLiabilitiesKRW, 30_000_000)
        XCTAssertEqual(summary.netWorthKRW, 70_000_000)
    }

    func testMarketPricedAssetUsesQuantityTimesLatestPrice() {
        let stock = Asset(
            name: "삼성전자",
            type: .stock,
            owner: .me,
            manualValue: 1,
            symbol: "005930",
            market: "KRX",
            quantity: 10,
            latestPrice: 70_000
        )

        let summary = WealthCalculator().summary(for: [stock])

        XCTAssertEqual(summary.netWorthKRW, 700_000)
        XCTAssertEqual(summary.investmentsKRW, 700_000)
    }

    func testOwnerBreakdownUsesSignedValues() {
        let assets = [
            Asset(name: "현금", type: .cash, owner: .me, manualValue: 10_000_000),
            Asset(name: "대출", type: .loan, owner: .me, manualValue: 4_000_000),
            Asset(name: "예금", type: .deposit, owner: .spouse, manualValue: 8_000_000)
        ]

        let summary = WealthCalculator().summary(for: assets)

        XCTAssertEqual(summary.byOwner[.me], 6_000_000)
        XCTAssertEqual(summary.byOwner[.spouse], 8_000_000)
    }
}
