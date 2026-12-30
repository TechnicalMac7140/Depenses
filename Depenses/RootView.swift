import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("Aperçu", systemImage: "chart.pie.fill") }
                .tag(0)

            ExpenseListView()
                .tabItem { Label("Dépenses", systemImage: "list.bullet.rectangle") }
                .tag(1)

            SettingsView()
                .tabItem { Label("Réglages", systemImage: "gearshape.fill") }
                .tag(2)
        }
        #if os(iOS)
        .task {
            PhoneWatchSync.shared.start(context: context)
        }
        .onReceive(NotificationCenter.default.publisher(for: ModelContext.didSave)) { _ in
            PhoneWatchSync.shared.pushSnapshot()
        }
        #endif
    }
}
