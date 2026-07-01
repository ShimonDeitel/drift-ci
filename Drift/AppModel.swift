import Foundation
import SwiftUI

/// Observable expense store. Persists expenses to disk as JSON (simple, reliable,
/// no external dependencies) and exposes computed totals for the UI.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var expenses: [Expense] = []

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("drift_expenses.json")
    }()

    init() {
        load()
    }

    // MARK: - Mutations

    func addExpense(amount: Double, category: ExpenseCategory, note: String?, date: Date = Date()) {
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let expense = Expense(
            date: date,
            amount: amount,
            category: category,
            note: (trimmedNote?.isEmpty ?? true) ? nil : trimmedNote
        )
        expenses.append(expense)
        save()
    }

    func delete(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        save()
    }

    func delete(at offsets: IndexSet, in group: ExpenseDayGroup) {
        let idsToRemove = offsets.map { group.expenses[$0].id }
        expenses.removeAll { idsToRemove.contains($0.id) }
        save()
    }

    // MARK: - Totals

    var todayTotal: Double { total(for: expenses.filter { Calendar.current.isDateInToday($0.date) }) }

    var weekTotal: Double {
        let cal = Calendar.current
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else { return 0 }
        return total(for: expenses.filter { $0.date >= weekStart })
    }

    var monthTotal: Double {
        let cal = Calendar.current
        guard let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: Date())) else { return 0 }
        return total(for: expenses.filter { $0.date >= monthStart })
    }

    private func total(for list: [Expense]) -> Double {
        list.reduce(0) { $0 + $1.amount }
    }

    // MARK: - Grouping

    /// Expenses grouped by calendar day, most recent day first, expenses within a day most recent first.
    var groupedByDay: [ExpenseDayGroup] {
        let cal = Calendar.current
        let groups = Dictionary(grouping: expenses) { cal.startOfDay(for: $0.date) }
        return groups
            .map { key, value in
                ExpenseDayGroup(date: key, expenses: value.sorted { $0.date > $1.date })
            }
            .sorted { $0.date > $1.date }
    }

    /// Category totals across all time, sorted highest first. Used by StatsView.
    var categoryTotals: [CategoryTotal] {
        var sums: [ExpenseCategory: Double] = [:]
        for e in expenses { sums[e.category, default: 0] += e.amount }
        return sums
            .map { CategoryTotal(category: $0.key, total: $0.value) }
            .sorted { $0.total > $1.total }
    }

    var hasAnyExpenses: Bool { !expenses.isEmpty }

    // MARK: - Persistence

    private func save() {
        do {
            let data = try JSONEncoder().encode(expenses)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // Best-effort persistence; failure should not crash the app.
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = decoded
        }
    }
}
