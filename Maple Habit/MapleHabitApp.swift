import SwiftUI

@main
struct MapleHabitApp: App {

    @StateObject private var viewModel = HabitListViewModel.sample

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
