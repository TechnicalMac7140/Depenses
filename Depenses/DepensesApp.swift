import SwiftUI
import SwiftData

@main
struct DepensesApp: App {
    private let container: ModelContainer = {
        let schema = Schema([Expense.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Impossible de créer le stockage des dépenses : \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            content
        }
        .modelContainer(container)
    }

    @ViewBuilder
    private var content: some View {
        #if os(macOS)
        RootView()
            .frame(minWidth: 820, minHeight: 620)
        #else
        RootView()
        #endif
    }
}
