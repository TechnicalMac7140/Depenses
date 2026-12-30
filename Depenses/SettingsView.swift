import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var expenses: [Expense]

    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0
    @AppStorage("currencyCode") private var currencyCode: String = "EUR"
    @State private var isConfirmingDeletion = false

    private let currencies: [(code: String, label: String)] = [
        ("EUR", "Euro (€)"),
        ("USD", "Dollar américain ($)"),
        ("GBP", "Livre sterling (£)"),
        ("CHF", "Franc suisse (CHF)"),
        ("CAD", "Dollar canadien ($)"),
        ("XOF", "Franc CFA (FCFA)")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("Aucun budget", value: $monthlyBudget, format: .number.precision(.fractionLength(0...2)))
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
                        Text(currencyCode)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Budget mensuel")
                } footer: {
                    Text("La barre de progression de l'aperçu apparaît dès que le budget est supérieur à zéro.")
                }

                Section("Devise") {
                    Picker("Devise affichée", selection: $currencyCode) {
                        ForEach(currencies, id: \.code) { item in
                            Text(item.label).tag(item.code)
                        }
                    }
                }

                Section("Données") {
                    LabeledContent("Dépenses enregistrées", value: "\(expenses.count)")
                    Button("Tout supprimer", role: .destructive) {
                        isConfirmingDeletion = true
                    }
                    .disabled(expenses.isEmpty)
                }

                Section("À propos") {
                    LabeledContent("Application", value: "Dépenses")
                    LabeledContent("Version", value: "2.0")
                    Text("Toutes tes dépenses restent stockées localement sur cet appareil.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Réglages")
            .confirmationDialog(
                "Supprimer toutes les dépenses ?",
                isPresented: $isConfirmingDeletion,
                titleVisibility: .visible
            ) {
                Button("Tout supprimer", role: .destructive) {
                    deleteAll()
                }
                Button("Annuler", role: .cancel) { }
            } message: {
                Text("Cette action est définitive et ne peut pas être annulée.")
            }
            #if os(iOS)
            .onChange(of: monthlyBudget) { _, _ in
                PhoneWatchSync.shared.pushSnapshot()
            }
            .onChange(of: currencyCode) { _, _ in
                PhoneWatchSync.shared.pushSnapshot()
            }
            #endif
        }
    }

    private func deleteAll() {
        withAnimation {
            for expense in expenses {
                context.delete(expense)
            }
        }
        try? context.save()
    }
}
