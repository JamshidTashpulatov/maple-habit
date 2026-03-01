import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: HabitListViewModel

    @State private var isExpanded = false
    @State private var dragOffset: CGFloat = 0
    @State private var isShowingDatePicker = false
    @State private var isShowingAddHabit = false

    var body: some View {
        ZStack(alignment: .top) {

            // Фон на весь экран
            Image("background")
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(
                    habitCount: viewModel.habits.count,
                    streakCount: viewModel.completedCount,
                    selectedDate: viewModel.selectedDate,
                    isExpanded: isExpanded,
                    onDateTap: { viewModel.selectDate($0) },
                    onCalendarTap: { isShowingDatePicker = true },
                    dayStatus: { viewModel.dayStatus(for: $0) }
                )

                HabitListView(
                    viewModel: viewModel,
                    onDragChanged: handleDragChanged,
                    onDragEnded: handleDragEnded
                )
                .background(Color.white)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 24,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 24
                    )
                )
                .frame(maxHeight: .infinity, alignment: .top)
                .offset(y: dragOffset)
            }
            .ignoresSafeArea(edges: .bottom)
            .animation(.spring(response: 0.45, dampingFraction: 0.82), value: isExpanded)
            .animation(.interactiveSpring(response: 0.3), value: dragOffset)
        }
        // TabBar
        .overlay(alignment: .bottom) {
            TabBarView(onAddHabit: { isShowingAddHabit = true })
                .background(Color.white)
                .ignoresSafeArea(edges: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingAddHabit) {
            AddHabitView(isPresented: $isShowingAddHabit) { habit in
                viewModel.addHabit(habit)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $isShowingDatePicker) {
            DatePickerSheetView(
                isPresented: $isShowingDatePicker,
                selectedDate: Binding(
                    get: { viewModel.selectedDate },
                    set: { viewModel.selectDate($0) }
                ),
                habitCount: viewModel.habits.count,
                streakCount: viewModel.completedCount,
                dayStatus: { viewModel.dayStatus(for: $0) }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
    }

    // MARK: - Drag handlers

    private func handleDragChanged(_ translation: CGFloat) {
        if isExpanded {
            dragOffset = max(0, translation)
        } else {
            dragOffset = min(0, translation)
        }
    }

    private func handleDragEnded(_ translation: CGFloat, velocity: CGFloat) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            if !isExpanded && (translation < -60 || velocity < -150) {
                isExpanded = true
            } else if isExpanded && (translation > 60 || velocity > 150) {
                isExpanded = false
            }
            dragOffset = 0
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView(viewModel: .sample)
}
