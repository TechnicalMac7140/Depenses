import SwiftUI
import SwiftData

struct WatchCategoryTotal: Identifiable {
    let category: ExpenseCategory
    let total: Decimal

    var id: String { category.rawValue }
}

struct WatchSummaryView: View {
    @Query private var expenses: [Expense]
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0

    private var monthExpenses: [Expense] {
        let calendar = Calendar.current
        return expenses.filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var spent: Double { Money.double(from: monthTotal) }

    private var monthLabel: String {
        Date.now.formatted(.dateTime.month(.wide).locale(Money.locale)).capitalized
    }

    private var countLabel: String {
        let count = monthExpenses.count
        if count == 0 { return "Aucune dépense ce mois-ci" }
        if count == 1 { return "1 dépense ce mois-ci" }
        return "\(count) dépenses ce mois-ci"
    }

    private var categoryTotals: [WatchCategoryTotal] {
        var totals: [ExpenseCategory: Decimal] = [:]
        for expense in monthExpenses {
            totals[expense.category, default: .zero] += expense.amount
        }
        return totals
            .map { WatchCategoryTotal(category: $0.key, total: $0.value) }
            .sorted { $0.total > $1.total }
    }

    private var budgetRatio: Double {
        monthlyBudget > 0 ? spent / monthlyBudget : 0
    }

    private var budgetColor: Color {
        if budgetRatio < 0.75 { return Color(red: 0.18, green: 0.68, blue: 0.42) }
        if budgetRatio < 1 { return Color(red: 0.95, green: 0.60, blue: 0.29) }
        return Color(red: 0.90, green: 0.28, blue: 0.30)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(monthLabel)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(Money.string(from: monthTotal, code: currencyCode))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .monospacedDigit()
                        Text(countLabel)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if monthlyBudget > 0 {
                        budgetSection
                    }

                    if !categoryTotals.isEmpty {
                        categoriesSection
                    }

                    NavigationLink {
                        WatchAddExpenseView()
                    } label: {
                        Label("Ajouter une dépense", systemImage: "plus.circle.fill")
                            .font(.footnote.weight(.semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
    }

    private var budgetSection: some View {
        let remaining = monthlyBudget - spent
        return VStack(alignment: .leading, spacing: 4) {
            Gauge(value: min(max(spent, 0), monthlyBudget), in: 0...monthlyBudget) {
                Text("Budget")
            } currentValueLabel: {
                Text(budgetRatio.formatted(.percent.precision(.fractionLength(0)).locale(Money.locale)))
            }
            .gaugeStyle(.accessoryLinearCapacity)
            .tint(budgetColor)

            if remaining >= 0 {
                Text("Reste \(Money.string(from: Decimal(remaining), code: currencyCode))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("Dépassement de \(Money.string(from: Decimal(-remaining), code: currencyCode))")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color(red: 0.90, green: 0.28, blue: 0.30))
            }
        }
    }

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Répartition")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)

            ForEach(Array(categoryTotals.prefix(3))) { item in
                HStack(spacing: 6) {
                    Image(systemName: item.category.symbol)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(item.category.color, in: Circle())
                    Text(item.category.name)
                        .font(.caption2.weight(.medium))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text(Money.string(from: item.total, code: currencyCode))
                        .font(.caption2.weight(.semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }
}
