import XCTest
@testable import Drift

final class DriftTests: XCTestCase {
    @MainActor
    func testAddExpenseUpdatesTotals() {
        let model = AppModel()
        let before = model.expenses.count
        model.addExpense(amount: 12.50, category: .food, note: "Lunch")
        XCTAssertEqual(model.expenses.count, before + 1)
    }

    func testCategoryHasSymbol() {
        for category in ExpenseCategory.allCases {
            XCTAssertFalse(category.symbolName.isEmpty)
        }
    }
}
