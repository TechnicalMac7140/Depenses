import SwiftUI
import SwiftData

struct ExpenseSection: Identifiable {
    let month: Date
    let expenses: [Expense]

    var id: Date { month }

    var total: Decimal {
        expenses.reduce(Decimal.zero) { $0 + $1.amount }
    }
}

struct ExpenseListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"

    @State private var searchText = ""
    @State private var isPresentingNewExpense = false
    @State private var editingExpense: Expense?

    private var filteredExpenses: [Expense] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return expenses }
        return expenses.filter { expense in
            expense.title.lowercased().contains(query) || expense.category.name.lowercased().contains(query)
        }
    }

    private var sections: [ExpenseSection] {
        let grouped = Dictionary(grouping: filteredExpenses) { $0.date.startOfMonth }
        return grouped.keys.sorted(by: >).map { key in
            let items = (grouped[key] ?? []).sorted { $0.date > $1.date }
            return ExpenseSection(month: key, expenses: items)
        }
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Dépenses")
                .searchable(text: $searchText, prompt: "Rechercher une dépense")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            isPresentingNewExpense = true
                        } label: {
                            Label("Ajouter une dépense", systemImage: "plus")
                        }
                    }
                }
                .sheet(isPresented: $isPresentingNewExpense) {
                    ExpenseFormView()
                }
                .sheet(item: $editingExpense) { expense in
                    ExpenseFormView(expense: expense)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if expenses.isEmpty {
            ContentUnavailableView {
                Label("Aucune dépense", systemImage: "eurosign.circle")
            } description: {
                Text("Ajoute ta première dépense pour commencer à suivre ton budget.")
            } actions: {
                Button("Ajouter une dépense") {
                    isPresentingNewExpense = true
                }
                .buttonStyle(.borderedProminent)
            }
        } else if filteredExpenses.isEmpty {
            ContentUnavailableView {
                Label("Aucun résultat", systemImage: "magnifyingglass")
            } description: {
                Text("Aucune dépense ne correspond à « \(searchText) ».")
            }
        } else {
            expenseList
        }
    }

    private var expenseList: some View {
        List {
            ForEach(sections) { section in
                Section {
                    ForEach(section.expenses) { expense in
                        Button {
                            editingExpense = expense
                        } label: {
                            ExpenseRow(expense: expense, currencyCode: currencyCode)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                delete(expense)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            delete(section.expenses[index])
                        }
                    }
                } header: {
                    HStack {
                        Text(section.month.formatted(.dateTime.month(.wide).year().locale(Money.locale)).capitalized)
                        Spacer()
                        Text(Money.string(from: section.total, code: currencyCode))
                            .monospacedDigit()
                    }
                }
            }
        }
    }

    private func delete(_ expense: Expense) {
        withAnimation {
            context.delete(expense)
        }
        try? context.save()
    }
}
