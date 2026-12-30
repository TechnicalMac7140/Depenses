import SwiftUI
import SwiftData

struct WatchExpenseListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"

    private var recentExpenses: [Expense] {
        Array(expenses.prefix(25))
    }

    var body: some View {
        NavigationStack {
            if expenses.isEmpty {
                ContentUnavailableView {
                    Label("Aucune dépense", systemImage: "eurosign.circle")
                } description: {
                    Text("Ajoute ta première dépense depuis la montre.")
                }
            } else {
                List {
                    Section {
                        NavigationLink {
                            WatchAddExpenseView()
                        } label: {
                            Label("Ajouter une dépense", systemImage: "plus.circle.fill")
                                .foregroundStyle(Color.accentColor)
                        }
                    }

                    Section("Dernières dépenses") {
                        ForEach(recentExpenses) { expense in
                            WatchExpenseRow(expense: expense, currencyCode: currencyCode)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
        }
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets {
            let expense = recentExpenses[index]
            let id = expense.syncID
            context.delete(expense)
            WatchSync.shared.sendDelete(syncID: id)
        }
        try? context.save()
    }
}
