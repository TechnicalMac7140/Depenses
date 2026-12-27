import SwiftUI

struct RootView: View {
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
    }
}
