import Foundation
import SwiftData

@Model
final class Expense {
    var amount: Decimal
    var date: Date
    var note: String
    var categoryRaw: String
    var createdAt: Date

    init(amount: Decimal, date: Date = .now, note: String = "", category: ExpenseCategory = .autre, createdAt: Date = .now) {
        self.amount = amount
        self.date = date
        self.note = note
        self.categoryRaw = category.rawValue
        self.createdAt = createdAt
    }

    var category: ExpenseCategory {
        ExpenseCategory(rawValue: categoryRaw) ?? .autre
    }

    var title: String {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? category.name : trimmed
    }

    func setCategory(_ newCategory: ExpenseCategory) {
        categoryRaw = newCategory.rawValue
    }
}
