import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                DriftBackground()
                VStack(spacing: 24) {
                    Spacer()

                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 54))
                        .foregroundStyle(Color.driftAccent)

                    VStack(spacing: 8) {
                        Text("Drift Pro")
                            .font(.title.weight(.bold))
                        Text("See exactly where your money goes.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        featureRow(icon: "chart.pie.fill", text: "Category breakdown chart")
                        featureRow(icon: "square.and.arrow.up", text: "Export your data")
                        featureRow(icon: "clock.arrow.circlepath", text: "Full unlimited history")
                    }
                    .padding(20)
                    .driftCard()

                    Spacer()

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Button {
                        Task { await purchase() }
                    } label: {
                        if store.purchaseInFlight {
                            ProgressView().tint(.white)
                        } else {
                            Text("Unlock for \(store.displayPrice)")
                        }
                    }
                    .prominentButton()
                    .disabled(store.purchaseInFlight)

                    Button("Restore Purchase") {
                        Task {
                            await store.restore()
                            if store.isPro { dismiss() }
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onChange(of: store.isPro) { _, isPro in
                if isPro { dismiss() }
            }
        }
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.driftAccent)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }

    private func purchase() async {
        errorMessage = nil
        let success = await store.purchase()
        if !success && !store.isPro {
            errorMessage = "Purchase could not be completed. Please try again."
        }
    }
}
