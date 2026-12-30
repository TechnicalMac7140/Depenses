import SwiftUI
import SwiftData

struct WatchAddExpenseView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"

    @State private var amountText = ""
    @State private var category: ExpenseCategory = .alimentation
    @State private var note = ""
    @State private var isSaving = false
    @FocusState private var amountIsFocused: Bool

    private let columns = [GridItem(.adaptive(minimum: 68), spacing: 6)]
    private let quickAmounts: [Decimal] = [1, 5, 10]

    private var parsedAmount: Decimal? {
        guard let value = Money.parse(amountText), value > 0 else { return nil }
        return value
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                VStack(spacing: 2) {
                    TextField("0,00", text: $amountText)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .monospacedDigit()
                        .focused($amountIsFocused)
                        .accessibilityLabel("Montant")
                    Text(currencyCode)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)

                HStack(spacing: 6) {
                    ForEach(quickAmounts, id: \.self) { value in
                        Button {
                            addQuickAmount(value)
                        } label: {
                            Text("+\(Money.plainString(from: value))")
                                .font(.caption.weight(.semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }

                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(ExpenseCategory.allCases) { item in
                        Button {
                            category = item
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: item.symbol)
                                    .font(.system(size: 14, weight: .semibold))
                                Text(item.name)
                                    .font(.system(size: 11, weight: .medium))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .padding(.horizontal, 2)
                            .foregroundStyle(category == item ? Color.white : item.color)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(category == item ? item.color : item.color.opacity(0.2))
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(category == item ? .isSelected : [])
                    }
                }

                TextField("Note (facultatif)", text: $note)
                    .font(.footnote)

                Button {
                    save()
                } label: {
                    Label("Enregistrer", systemImage: "checkmark.circle.fill")
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(parsedAmount == nil)
            }
            .padding(.horizontal, 2)
        }
        .navigationTitle("Nouvelle dépense")
        .onAppear {
            amountIsFocused = true
        }
    }

    private func addQuickAmount(_ value: Decimal) {
        let current = Money.parse(amountText) ?? .zero
        amountText = Money.plainString(from: current + value)
    }

    private func save() {
        guard let amount = parsedAmount, !isSaving else { return }
        isSaving = true
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let expense = Expense(amount: amount, date: .now, note: cleanNote, category: category)
        context.insert(expense)
        try? context.save()
        WatchSync.shared.sendAdd(expense)
        dismiss()
    }
}
