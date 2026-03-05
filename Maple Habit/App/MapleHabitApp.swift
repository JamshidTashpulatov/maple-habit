import SwiftUI

@main
struct MapleHabitApp: App {
    @StateObject private var viewModel = HabitListViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
