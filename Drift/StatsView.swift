import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @State private var showPaywall = false

    private var totals: [CategoryTotal] { appModel.categoryTotals }
    private var grandTotal: Double { totals.reduce(0) { $0 + $1.total } }

    var body: some View {
        NavigationStack {
            ZStack {
                DriftBackground()
                if totals.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "chart.pie")
                            .font(.system(size: 34))
                            .foregroundStyle(.secondary)
                        Text("No spending yet")
                            .font(.subheadline.weight(.medium))
                        Text("Add expenses to see your breakdown by category.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            chartSection
                            listSection
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Stats")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Category")
                .font(.headline)

            if store.isPro {
                Chart(totals) { item in
                    SectorMark(
                        angle: .value("Total", item.total),
                        innerRadius: .ratio(0.6),
                        angularInset: 1.5
                    )
                    .foregroundStyle(by: .value("Category", item.category.rawValue))
                    .cornerRadius(3)
                }
                .chartLegend(position: .bottom, spacing: 12)
                .frame(height: 240)
                .driftCard()
            } else {
                lockedChartPreview
            }
        }
    }

    private var lockedChartPreview: some View {
        ZStack {
            Chart(totals) { item in
                SectorMark(
                    angle: .value("Total", item.total),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(by: .value("Category", item.category.rawValue))
                .cornerRadius(3)
            }
            .frame(height: 240)
            .blur(radius: 12)
            .allowsHitTesting(false)

            VStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundStyle(Color.driftAccent)
                Text("Unlock the chart with Drift Pro")
                    .font(.subheadline.weight(.medium))
                    .multilineTextAlignment(.center)
                Button("Unlock Pro") {
                    Haptics.tap()
                    showPaywall = true
                }
                .softButton()
            }
            .padding(20)
        }
        .frame(height: 240)
        .driftCard()
    }

    private var listSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Totals")
                .font(.headline)

            ForEach(totals) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.category.symbolName)
                        .foregroundStyle(Color.driftAccent)
                        .frame(width: 28)

                    Text(item.category.rawValue)
                        .font(.subheadline)

                    Spacer()

                    Text(percentString(item.total))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(CurrencyFormat.string(item.total))
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                }
                .padding(12)
                .background(Color.driftCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private func percentString(_ value: Double) -> String {
        guard grandTotal > 0 else { return "0%" }
        let pct = Int((value / grandTotal) * 100)
        return "\(pct)%"
    }
}
