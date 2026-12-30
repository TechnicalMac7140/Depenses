import Foundation

/// Représentation légère d'une dépense, transportable par WatchConnectivity.
struct WatchExpenseRecord: Equatable {
    let syncID: UUID
    let amount: Decimal
    let date: Date
    let note: String
    let categoryRaw: String
    let createdAt: Date

    init(expense: Expense) {
        self.syncID = expense.syncID
        self.amount = expense.amount
        self.date = expense.date
        self.note = expense.note
        self.categoryRaw = expense.categoryRaw
        self.createdAt = expense.createdAt
    }

    init(syncID: UUID, amount: Decimal, date: Date, note: String, categoryRaw: String, createdAt: Date) {
        self.syncID = syncID
        self.amount = amount
        self.date = date
        self.note = note
        self.categoryRaw = categoryRaw
        self.createdAt = createdAt
    }

    var category: ExpenseCategory {
        ExpenseCategory(rawValue: categoryRaw) ?? .autre
    }
}

/// Encodage et décodage des messages échangés entre l'iPhone et l'Apple Watch.
enum WatchPayload {
    static func dictionary(from record: WatchExpenseRecord) -> [String: Any] {
        [
            "syncID": record.syncID.uuidString,
            "amount": NSDecimalNumber(decimal: record.amount).stringValue,
            "date": record.date.timeIntervalSince1970,
            "note": record.note,
            "categoryRaw": record.categoryRaw,
            "createdAt": record.createdAt.timeIntervalSince1970
        ]
    }

    static func record(from dictionary: [String: Any]) -> WatchExpenseRecord? {
        guard let rawID = dictionary["syncID"] as? String,
              let syncID = UUID(uuidString: rawID),
              let amountText = dictionary["amount"] as? String,
              let amount = Decimal(string: amountText, locale: Locale(identifier: "en_US_POSIX")),
              let dateInterval = dictionary["date"] as? Double,
              let createdAtInterval = dictionary["createdAt"] as? Double
        else { return nil }

        let note = dictionary["note"] as? String ?? ""
        let categoryRaw = dictionary["categoryRaw"] as? String ?? ExpenseCategory.autre.rawValue
        return WatchExpenseRecord(
            syncID: syncID,
            amount: amount,
            date: Date(timeIntervalSince1970: dateInterval),
            note: note,
            categoryRaw: categoryRaw,
            createdAt: Date(timeIntervalSince1970: createdAtInterval)
        )
    }

    static func addMessage(for expense: Expense) -> [String: Any] {
        let record = WatchExpenseRecord(expense: expense)
        return ["type": "addExpense", "expense": dictionary(from: record)]
    }

    static func snapshot(expenses: [Expense], currencyCode: String, monthlyBudget: Double) -> [String: Any] {
        [
            "type": "snapshot",
            "currencyCode": currencyCode,
            "monthlyBudget": monthlyBudget,
            "expenses": expenses.map { dictionary(from: WatchExpenseRecord(expense: $0)) }
        ]
    }
}
