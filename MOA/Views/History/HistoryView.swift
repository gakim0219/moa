import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: MOAStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(store.transactions) { transaction in
                        HistoryRow(transaction: transaction, assetName: assetName(for: transaction.assetId))
                    }
                }
                .padding(18)
            }
            .background(Color.moaBackground.ignoresSafeArea())
            .navigationTitle("History")
        }
    }

    private func assetName(for id: UUID) -> String {
        store.assets.first(where: { $0.id == id })?.name ?? "알 수 없음"
    }
}

private struct HistoryRow: View {
    let transaction: Transaction
    let assetName: String

    var body: some View {
        GlassCard(cornerRadius: 20) {
            HStack(spacing: 14) {
                Image(systemName: iconName)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 38, height: 38)
                    .background(tint.opacity(0.10), in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text(transaction.memo.isEmpty ? transaction.type.displayName : transaction.memo)
                        .font(.headline.weight(.semibold))

                    Text(assetName)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(MOAFormatters.krw(transaction.amount))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(tint)
            }
        }
    }

    private var iconName: String {
        switch transaction.type {
        case .income: "arrow.down.circle.fill"
        case .expense: "arrow.up.circle.fill"
        case .adjustment: "slider.horizontal.3"
        case .recurringApplied: "calendar.badge.clock"
        }
    }

    private var tint: Color {
        transaction.amount < 0 ? .red : .moaPositive
    }
}

#Preview {
    HistoryView()
        .environmentObject(MOAStore())
}
