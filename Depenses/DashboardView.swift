import SwiftUI
import SwiftData
import Charts

struct CategorySlice: Identifiable {
    let category: ExpenseCategory
    let total: Decimal
    let share: Double

    var id: String { category.rawValue }
    var amount: Double { Money.double(from: total) }
}

struct DashboardView: View {
    @Query private var expenses: [Expense]
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0
    @State private var month: Date = Date().startOfMonth
    @State private var isPresentingNewExpense = false

    private var monthExpenses: [Expense] {
        expenses.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var slices: [CategorySlice] {
        var totals: [ExpenseCategory: Decimal] = [:]
        for expense in monthExpenses {
            totals[expense.category, default: Decimal.zero] += expense.amount
        }
        let grandTotal = Money.double(from: monthTotal)
        return totals.map { category, total in
            let share = grandTotal > 0 ? Money.double(from: total) / grandTotal : 0
            return CategorySlice(category: category, total: total, share: share)
        }
        .sorted { $0.total > $1.total }
    }

    private var monthLabel: String {
        month.formatted(.dateTime.month(.wide).year().locale(Money.locale)).capitalized
    }

    private var countLabel: String {
        let count = monthExpenses.count
        if count == 0 { return "Aucune dépense ce mois-ci" }
        if count == 1 { return "1 dépense ce mois-ci" }
        return "\(count) dépenses ce mois-ci"
    }

    private var contentMaxWidth: CGFloat {
        #if os(visionOS)
        920
        #else
        760
        #endif
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    monthSwitcher
                    summaryCard
                    if monthlyBudget > 0 {
                        budgetCard
                    }
                    if !slices.isEmpty {
                        breakdownCard
                    }
                    if !recentExpenses.isEmpty {
                        recentCard
                    }
                }
                .padding(20)
                .frame(maxWidth: contentMaxWidth)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Aperçu")
            #if os(visionOS)
            .toolbar {
                ToolbarItem(placement: .bottomOrnament) {
                    Button {
                        isPresentingNewExpense = true
                    } label: {
                        Label("Nouvelle dépense", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingNewExpense) {
                ExpenseFormView()
            }
            #endif
        }
    }

    private var recentExpenses: [Expense] {
        Array(monthExpenses.sorted { $0.date > $1.date }.prefix(5))
    }

    private var monthSwitcher: some View {
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { month = month.addingMonths(-1) }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(Color.gray.opacity(0.12), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mois précédent")

            Spacer()

            Text(monthLabel)
                .font(.title3.weight(.semibold))
                .contentTransition(.numericText())

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { month = month.addingMonths(1) }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(Color.gray.opacity(0.12), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mois suivant")
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Total dépensé")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            Text(Money.string(from: monthTotal, code: currencyCode))
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .monospacedDigit()
            Text(countLabel)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.accentColor.opacity(0.14))
        )
    }

    private var budgetProgress: (spent: Double, ratio: Double, color: Color) {
        let spent = Money.double(from: monthTotal)
        let ratio = monthlyBudget > 0 ? spent / monthlyBudget : 0
        let color: Color
        if ratio < 0.75 {
            color = Color(red: 0.18, green: 0.68, blue: 0.42)
        } else if ratio < 1 {
            color = Color(red: 0.95, green: 0.60, blue: 0.29)
        } else {
            color = Color(red: 0.90, green: 0.28, blue: 0.30)
        }
        return (spent, ratio, color)
    }

    private var budgetCard: some View {
        let progress = budgetProgress
        let remaining = monthlyBudget - progress.spent
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Budget mensuel")
                    .font(.headline)
                Spacer()
                Text(Money.string(from: Decimal(monthlyBudget), code: currencyCode))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            ProgressView(value: min(max(progress.spent, 0), monthlyBudget), total: monthlyBudget)
                .tint(progress.color)

            if remaining >= 0 {
                Text("Il reste \(Money.string(from: Decimal(remaining), code: currencyCode))")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            } else {
                Text("Dépassement de \(Money.string(from: Decimal(-remaining), code: currencyCode))")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(red: 0.90, green: 0.28, blue: 0.30))
            }
        }
        .cardSurface()
    }

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Répartition par catégorie")
                .font(.headline)

            Chart(slices) { slice in
                SectorMark(
                    angle: .value("Montant", slice.amount),
                    innerRadius: .ratio(0.62),
                    angularInset: 1.5
                )
                .cornerRadius(5)
                .foregroundStyle(slice.category.color)
            }
            .chartLegend(.hidden)
            .frame(height: 210)

            VStack(spacing: 12) {
                ForEach(slices) { slice in
                    HStack(spacing: 12) {
                        Image(systemName: slice.category.symbol)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(slice.category.color, in: Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(slice.category.name)
                                .font(.subheadline.weight(.medium))
                            Text(slice.share.formatted(.percent.precision(.fractionLength(0)).locale(Money.locale)))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        Text(Money.string(from: slice.total, code: currencyCode))
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                    }
                }
            }
        }
        .cardSurface()
    }

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dernières dépenses")
                .font(.headline)

            VStack(spacing: 0) {
                ForEach(Array(recentExpenses.enumerated()), id: \.element.persistentModelID) { index, expense in
                    ExpenseRow(expense: expense, currencyCode: currencyCode)
                    if index < recentExpenses.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .cardSurface()
    }
}
