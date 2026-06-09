import SwiftUI

extension Color {
    static let moaBackground = Color(red: 0.957, green: 0.966, blue: 0.982)
    static let moaPanel = Color(red: 0.985, green: 0.989, blue: 0.996)
    static let moaInk = Color(red: 0.075, green: 0.083, blue: 0.105)
    static let moaSecondaryInk = Color(red: 0.38, green: 0.40, blue: 0.46)
    static let moaAccent = Color(red: 0.16, green: 0.42, blue: 0.94)
    static let moaSoftBlue = Color(red: 0.72, green: 0.84, blue: 1.0)
    static let moaPositive = Color(red: 0.11, green: 0.42, blue: 0.98)
}

struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 28
    var padding: CGFloat = 20
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        LinearGradient(
                            colors: [.white.opacity(0.82), .white.opacity(0.20), .moaSoftBlue.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.78), lineWidth: 1)
            }
            .shadow(color: .blue.opacity(0.08), radius: 30, x: 0, y: 18)
            .shadow(color: .black.opacity(0.035), radius: 10, x: 0, y: 5)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = .moaAccent
    var changeText: String?
    var isWide = false

    var body: some View {
        GlassCard(cornerRadius: 25, padding: 18) {
            VStack(alignment: .leading, spacing: isWide ? 18 : 15) {
                HStack {
                    Image(systemName: systemImage)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.moaInk)
                        .frame(width: 38, height: 38)
                        .background(.black.opacity(0.055), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text(title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.moaInk)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(value)
                        .font(isWide ? .system(size: 30, weight: .semibold, design: .rounded) : .system(size: 27, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.moaInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)

                    Text("This Month")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if let changeText {
                        Text(changeText)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(tint)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: isWide ? 160 : 148)
        }
    }
}

struct SectionTitle: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.moaInk)

            Spacer()

            if let trailing {
                Text(trailing)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
