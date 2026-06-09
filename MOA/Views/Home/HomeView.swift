import Charts
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: MOAStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                header
                heroCard
                chartGrid
                metricGrid
                investmentCard
                quoteStatusCard
            }
            .padding(.horizontal, 22)
            .padding(.top, 52)
            .padding(.bottom, 34)
        }
        .background(background)
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("MOA")
                .font(.system(size: 44, weight: .light, design: .default))
                .tracking(1.2)
                .foregroundStyle(Color.moaInk)

            Spacer()

            HStack(spacing: 14) {
                Button {
                    Task {
                        await store.refreshQuotes()
                    }
                } label: {
                    Image(systemName: store.isRefreshingQuotes ? "clock.arrow.circlepath" : "bell")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(Color.moaInk)
                        .frame(width: 56, height: 56)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay {
                            Circle().stroke(.white.opacity(0.75), lineWidth: 1)
                        }
                }
                .disabled(store.isRefreshingQuotes)

                ZStack {
                    Circle()
                        .fill(.linearGradient(
                            colors: [.moaSoftBlue, .white, .black.opacity(0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                    Image(systemName: "person.2.fill")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.moaInk.opacity(0.72))
                }
                .frame(width: 56, height: 56)
                .overlay {
                    Circle().stroke(.white.opacity(0.8), lineWidth: 1)
                }
            }
        }
    }

    private var heroCard: some View {
        GlassCard(cornerRadius: 34, padding: 26) {
            ZStack(alignment: .trailing) {
                liquidPieBackground
                    .frame(width: 190, height: 174)
                    .offset(x: 34, y: 8)

                VStack(alignment: .leading, spacing: 26) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(.linearGradient(
                            colors: [.moaAccent.opacity(0.78), .moaSoftBlue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color.moaAccent.opacity(0.25), radius: 18, x: 0, y: 10)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Net Worth")
                            .font(.title3.weight(.regular))
                            .foregroundStyle(Color.moaSecondaryInk)

                        Text(MOAFormatters.krw(store.summary.netWorthKRW))
                            .font(.system(size: 45, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.moaInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.50)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("This Month")
                            .font(.headline.weight(.regular))
                            .foregroundStyle(.secondary)

                        Text("+₩12,400,000 (+2.6%)")
                            .font(.title3.weight(.medium))
                            .foregroundStyle(Color.moaAccent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(minHeight: 250)
    }

    private var chartGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
            trendCard
            allocationCard
        }
    }

    private var trendCard: some View {
        GlassCard(cornerRadius: 27, padding: 18) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Text("Net Worth Trend")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.moaInk)
                        .lineLimit(2)

                    Spacer()

                    Text("1M⌄")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.moaInk)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                Chart(store.trendPoints) { point in
                    AreaMark(
                        x: .value("Month", point.label),
                        y: .value("Net Worth", point.value)
                    )
                    .foregroundStyle(.linearGradient(
                        colors: [.moaAccent.opacity(0.28), .moaAccent.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))

                    LineMark(
                        x: .value("Month", point.label),
                        y: .value("Net Worth", point.value)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color.moaAccent)
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 3)) { _ in
                        AxisValueLabel()
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine()
                            .foregroundStyle(.black.opacity(0.055))
                        AxisValueLabel()
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 172)
            }
        }
    }

    private var allocationCard: some View {
        GlassCard(cornerRadius: 27, padding: 18) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Asset Allocation")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.moaInk)
                    .lineLimit(2)

                Chart(store.allocationSlices) { slice in
                    SectorMark(
                        angle: .value("Amount", slice.value),
                        innerRadius: .ratio(0.64),
                        angularInset: 2.4
                    )
                    .foregroundStyle(by: .value("Asset", slice.name))
                    .cornerRadius(4)
                }
                .chartLegend(.hidden)
                .frame(height: 130)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(store.allocationSlices.prefix(4).enumerated()), id: \.element.id) { index, slice in
                        HStack(spacing: 7) {
                            Circle()
                                .fill(allocationColor(index))
                                .frame(width: 8, height: 8)

                            Text(slice.name)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.moaSecondaryInk)
                                .lineLimit(1)

                            Spacer(minLength: 4)

                            Text("\(allocationPercent(slice))%")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.moaInk)
                        }
                    }
                }
            }
        }
    }

    private var metricGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
            MetricCard(
                title: "Assets",
                value: MOAFormatters.krw(store.summary.totalAssetsKRW),
                systemImage: "wallet.pass.fill",
                tint: .moaAccent,
                changeText: "+₩10,800,000 (+2.1%)"
            )

            MetricCard(
                title: "Liabilities",
                value: MOAFormatters.krw(store.summary.totalLiabilitiesKRW),
                systemImage: "creditcard.fill",
                tint: .moaSecondaryInk,
                changeText: "-₩1,600,000 (-3.4%)"
            )
        }
    }

    private var investmentCard: some View {
        MetricCard(
            title: "Investments",
            value: MOAFormatters.krw(store.summary.investmentsKRW),
            systemImage: "briefcase.fill",
            tint: .moaAccent,
            changeText: "+₩7,200,000 (+2.9%)",
            isWide: true
        )
        .overlay(alignment: .trailing) {
            translucentBars
                .padding(.trailing, 20)
                .padding(.top, 44)
        }
    }

    private var quoteStatusCard: some View {
        GlassCard(cornerRadius: 22, padding: 18) {
            HStack(spacing: 14) {
                Image(systemName: store.isRefreshingQuotes ? "clock.arrow.circlepath" : "checkmark.seal.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.moaAccent)

                VStack(alignment: .leading, spacing: 4) {
                    Text(store.isRefreshingQuotes ? "시세 갱신 중" : "마지막 시세 갱신")
                        .font(.subheadline.weight(.semibold))

                    Text(store.quoteRefreshMessage ?? MOAFormatters.dateTime(store.latestQuoteDate))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
        }
    }

    private var liquidPieBackground: some View {
        ZStack {
            Circle()
                .trim(from: 0.04, to: 0.75)
                .stroke(
                    .linearGradient(
                        colors: [.white.opacity(0.82), .moaSoftBlue.opacity(0.72), .moaAccent.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 38, lineCap: .butt)
                )
                .rotationEffect(.degrees(-34))
                .blur(radius: 0.4)

            Circle()
                .trim(from: 0.78, to: 0.98)
                .stroke(.white.opacity(0.58), style: StrokeStyle(lineWidth: 38, lineCap: .butt))
                .rotationEffect(.degrees(-34))

            Circle()
                .trim(from: 0.58, to: 0.72)
                .stroke(Color.moaAccent.opacity(0.55), style: StrokeStyle(lineWidth: 38, lineCap: .butt))
                .rotationEffect(.degrees(-34))
        }
        .opacity(0.80)
        .blur(radius: 1)
    }

    private var translucentBars: some View {
        HStack(alignment: .bottom, spacing: 9) {
            ForEach([42.0, 66.0, 92.0, 120.0], id: \.self) { height in
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.linearGradient(
                        colors: [.white.opacity(0.82), .moaSoftBlue.opacity(0.62), .moaAccent.opacity(0.16)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .frame(width: 34, height: height)
                    .shadow(color: Color.moaAccent.opacity(0.16), radius: 16, x: 0, y: 10)
            }
        }
        .opacity(0.58)
    }

    private func allocationColor(_ index: Int) -> Color {
        let colors: [Color] = [.moaAccent.opacity(0.56), .moaAccent.opacity(0.38), .gray.opacity(0.54), .moaSoftBlue.opacity(0.52)]
        return colors[index % colors.count]
    }

    private func allocationPercent(_ slice: AllocationSlice) -> Int {
        let total = store.allocationSlices.reduce(0) { $0 + $1.value }
        guard total > 0 else {
            return 0
        }
        return Int((slice.value / total * 100).rounded())
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [.white, .moaBackground, .white, .moaBackground.opacity(0.92)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.moaSoftBlue.opacity(0.25))
                .frame(width: 260, height: 260)
                .blur(radius: 72)
                .offset(x: 170, y: -220)

            Circle()
                .fill(.white.opacity(0.72))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: -180, y: 160)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    HomeView()
        .environmentObject(MOAStore())
}
