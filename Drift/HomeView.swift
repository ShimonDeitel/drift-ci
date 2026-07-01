import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appModel: AppModel
    @State private var showAddExpense = false

    var body: some View {
        NavigationStack {
            ZStack {
                DriftBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        totalsSection
                        recentSection
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Drift")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Haptics.tap()
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.driftAccent)
                    }
                    .accessibilityLabel("Add expense")
                }
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView()
            }
        }
    }

    private var totalsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Overview")
                    .font(.headline)
                Spacer()
            }
            HStack(spacing: 12) {
                totalCard(title: "Today", amount: appModel.todayTotal)
                totalCard(title: "This Week", amount: appModel.weekTotal)
            }
            totalCard(title: "This Month", amount: appModel.monthTotal, fullWidth: true)
        }
    }

    private func totalCard(title: String, amount: Double, fullWidth: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(CurrencyFormat.string(amount))
                .font(.title2.weight(.semibold))
                .monospacedDigit()
        }
        .frame(maxWidth: fullWidth ? .infinity : nil, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .driftCard()
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent")
                    .font(.headline)
                Spacer()
            }

            if appModel.expenses.isEmpty {
                emptyState
            } else {
                let recent = Array(appModel.expenses.sorted { $0.date > $1.date }.prefix(8))
                VStack(spacing: 10) {
                    ForEach(recent) { expense in
                        ExpenseRow(expense: expense)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray")
                .font(.system(size: 34))
                .foregroundStyle(.secondary)
            Text("No expenses yet")
                .font(.subheadline.weight(.medium))
            Text("Tap the plus button to log your first expense.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .driftCard()
    }
}

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category.symbolName)
                .font(.body)
                .foregroundStyle(Color.driftAccent)
                .frame(width: 34, height: 34)
                .background(Color.driftField, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.category.rawValue)
                    .font(.subheadline.weight(.medium))
                if let note = expense.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(CurrencyFormat.string(expense.amount))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                Text(expense.date, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(Color.driftCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
