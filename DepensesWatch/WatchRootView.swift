import SwiftUI
import SwiftData

struct WatchRootView: View {
    @Environment(\.modelContext) private var context
    @State private var didStartSync = false

    var body: some View {
        TabView {
            WatchSummaryView()
            WatchExpenseListView()
        }
        .tabViewStyle(.verticalPage)
        .task {
            guard !didStartSync else { return }
            didStartSync = true
            WatchSync.shared.start(context: context)
        }
    }
}
