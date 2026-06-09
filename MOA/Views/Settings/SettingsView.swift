import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: MOAStore

    var body: some View {
        NavigationStack {
            List {
                Section("공유") {
                    SettingRow(
                        title: "iCloud 공유",
                        subtitle: store.settings.cloudSharingEnabled ? "활성화됨" : "다음 단계에서 연결",
                        systemImage: "icloud"
                    )
                }

                Section("시세") {
                    Button {
                        Task {
                            await store.refreshQuotes()
                        }
                    } label: {
                        SettingRow(
                            title: "수동 시세 새로고침",
                            subtitle: store.isRefreshingQuotes ? "갱신 중" : MOAFormatters.dateTime(store.latestQuoteDate),
                            systemImage: "arrow.clockwise"
                        )
                    }

                    SettingRow(
                        title: "KIS API",
                        subtitle: "Keychain 연동 예정",
                        systemImage: "key.fill"
                    )

                    SettingRow(
                        title: "CoinGecko API",
                        subtitle: "선택 입력 예정",
                        systemImage: "bitcoinsign.circle.fill"
                    )
                }

                Section("반복 규칙") {
                    ForEach(store.recurringRules) { rule in
                        SettingRow(
                            title: rule.title,
                            subtitle: "매월 \(rule.dayOfMonth)일 · \(MOAFormatters.krw(rule.amount))",
                            systemImage: "calendar.badge.clock"
                        )
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

private struct SettingRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.moaAccent)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SettingsView()
        .environmentObject(MOAStore())
}
