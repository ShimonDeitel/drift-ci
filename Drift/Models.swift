import Foundation

/// A single logged expense.
struct Expense: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var amount: Double
    var category: ExpenseCategory
    var note: String?

    init(id: UUID = UUID(), date: Date = Date(), amount: Double, category: ExpenseCategory, note: String? = nil) {
        self.id = id
        self.date = date
        self.amount = amount
        self.category = category
        self.note = note
    }
}

/// Fixed, simple category set. SF Symbols only, no emojis.
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case shopping = "Shopping"
    case bills = "Bills"
    case entertainment = "Entertainment"
    case health = "Health"
    case other = "Other"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .shopping: return "bag.fill"
        case .bills: return "doc.text.fill"
        case .entertainment: return "film.fill"
        case .health: return "heart.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

/// A day's worth of expenses, used for the grouped history list.
struct ExpenseDayGroup: Identifiable {
    let date: Date
    let expenses: [Expense]
    var id: Date { date }
    var total: Double { expenses.reduce(0) { $0 + $1.amount } }
}

/// A category total used by StatsView (list rows and chart).
struct CategoryTotal: Identifiable {
    let category: ExpenseCategory
    let total: Double
    var id: String { category.id }
}
