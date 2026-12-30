import SwiftUI
import SwiftData

struct ExpenseFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"

    private let existing: Expense?

    @State private var amountText: String
    @State private var date: Date
    @State private var category: ExpenseCategory
    @State private var note: String
    @FocusState private var amountIsFocused: Bool

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 10)]

    init(expense: Expense? = nil) {
        self.existing = expense
        _amountText = State(initialValue: expense.map { Self.plainString(from: $0.amount) } ?? "")
        _date = State(initialValue: expense?.date ?? Date())
        _category = State(initialValue: expense?.category ?? .alimentation)
        _note = State(initialValue: expense?.note ?? "")
    }

    private static func plainString(from amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "\(amount)"
    }

    private var parsedAmount: Decimal? {
        guard let value = Money.parse(amountText), value > 0 else { return nil }
        return value
    }

    private var canSave: Bool {
        parsedAmount != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                amountSection
                categorySection
                detailsSection
            }
            .navigationTitle(existing == nil ? "Nouvelle dépense" : "Modifier la dépense")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        save()
                    }
                    .disabled(!canSave)
                }
            }
            #if os(macOS)
            .frame(minWidth: 460, minHeight: 560)
            #endif
            #if os(visionOS)
            .frame(minWidth: 560, minHeight: 640)
            #endif
            .onAppear {
                if existing == nil {
                    amountIsFocused = true
                }
            }
        }
    }

    private var amountSection: some View {
        Section {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField("0,00", text: $amountText)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .focused($amountIsFocused)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                    .accessibilityLabel("Montant")

                Text(currencyCode)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Montant")
        } footer: {
            if !amountText.isEmpty && parsedAmount == nil {
                Text("Saisis un montant supérieur à zéro, par exemple 12,50.")
                    .foregroundStyle(.red)
            }
        }
    }

    private var categorySection: some View {
        Section("Catégorie") {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(ExpenseCategory.allCases) { item in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            category = item
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 18, weight: .semibold))
                            Text(item.name)
                                .font(.caption.weight(.medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 4)
                        .foregroundStyle(category == item ? Color.white : item.color)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(category == item ? item.color : item.color.opacity(0.14))
                        )
                    }
                    .buttonStyle(.plain)
                    .spatialHoverEffect()
                    .accessibilityAddTraits(category == item ? .isSelected : [])
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var detailsSection: some View {
        Section("Détails") {
            DatePicker("Date", selection: $date, displayedComponents: .date)
            TextField("Note (facultatif)", text: $note)
        }
    }

    private func save() {
        guard let amount = parsedAmount else { return }
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing {
            existing.amount = amount
            existing.date = date
            existing.note = cleanNote
            existing.categoryRaw = category.rawValue
        } else {
            let expense = Expense(amount: amount, date: date, note: cleanNote, category: category)
            context.insert(expense)
        }

        try? context.save()
        dismiss()
    }
}
