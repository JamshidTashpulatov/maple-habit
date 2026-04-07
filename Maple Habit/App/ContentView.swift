import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: HabitListViewModel
    @ObservedObject private var customization = CustomizationStore.shared

    @AppStorage("hasSeenAILanding") private var hasSeenAILanding = false
    @State private var isShowingDatePicker = false
    @State private var isShowingSettings = false
    @State private var isShowingAddHabit = false
    @State private var habitToEdit: HabitModel? = nil
    @State private var selectedHabitForDetail: HabitModel? = nil
    @State private var isShowingAILanding = false
    @State private var isShowingAIChat = false
    @State private var isShowingStatistics = false
    @State private var habitToTrack: HabitModel? = nil
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var isShowingOnboarding = false

    // Scroll offset from the habits list
    @State private var listScrollOffset: CGFloat = 0

    // Corner radius: when user scrolls up (overscroll), panel stretches fully to edges
    private var panelCornerRadius: CGFloat {
        let pull = max(0, -listScrollOffset)
        return max(0, 24 - pull * 1.2)
    }

    var body: some View {
        ZStack(alignment: .top) {
            customization.heroBGStyle.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header always visible (top bar + stats text + calendar strip)
                HeaderView(
                    habitCount: viewModel.habits.count,
                    streakCount: viewModel.completedCount,
                    selectedDate: viewModel.selectedDate,
                    isExpanded: false,
                    isSubscribed: viewModel.isSubscribed,
                    onDateTap: { viewModel.selectDate($0) },
                    onCalendarTap: { isShowingDatePicker = true },
                    dayStatus: { viewModel.dayStatus(for: $0) },
                    onTapPaywall: viewModel.openPaywall
                )
                .equatable()
                .onAppear { viewModel.isSubscribed = UserDefaultsStore.isSubscribed }

                // Habits panel — stretches up on scroll
                habitPanel
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .bottom) { tabBar }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.showPaywall) { PaywallView() }
        .fullScreenCover(isPresented: $isShowingOnboarding) {
            OnboardingView(isPresented: $isShowingOnboarding)
        }
        .onAppear {
            if !hasCompletedOnboarding { isShowingOnboarding = true }
        }
        .onChange(of: isShowingOnboarding) { newValue in
            if !newValue { viewModel.refresh() }
        }
        .sheet(isPresented: $isShowingAddHabit) { addHabitSheet }
        .sheet(isPresented: $isShowingDatePicker) { datePickerSheet }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(isPresented: $isShowingSettings, isSubscribed: viewModel.isSubscribed, onReset: {
                viewModel.resetAllProgress()
            }, onExport: {
                viewModel.exportData()
            }, onImport: { data in
                viewModel.importData(from: data)
            })
        }
        .sheet(isPresented: $isShowingAIChat) {
            AIChatView(isPresented: $isShowingAIChat)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $isShowingStatistics) {
            StatisticsView(viewModel: viewModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
        .overlay { overlayContent }
        .fullScreenCover(item: $habitToTrack) { habit in
            let progress = viewModel.partialProgress(for: habit, on: viewModel.selectedDate)
            HabitTrackerView(
                habit: habit,
                initialProgress: progress,
                onProgressUpdate: { viewModel.savePartialProgress(habit, progress: $0) },
                onComplete: {
                    viewModel.toggle(habit)
                    viewModel.savePartialProgress(habit, progress: habit.goalValue)
                }
            )
        }
    }

    // MARK: - Habit Panel

    private var habitPanel: some View {
        HabitListView(
            viewModel: viewModel,
            onDragChanged: nil,
            onDragEnded: nil,
            onSelect: { habit in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    selectedHabitForDetail = habit
                }
            },
            onTrack: { habitToTrack = $0 },
            onEdit: { habit in
                habitToEdit = habit
                isShowingAddHabit = true
            },
            onAddHabit: {
                viewModel.canUse {
                    habitToEdit = nil
                    isShowingAddHabit = true
                }
            },
            onScrollOffsetChanged: { offset in
                listScrollOffset = offset
            }
        )
        .background(Color(UIColor.systemBackground))
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: panelCornerRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: panelCornerRadius
            )
        )
        .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.75), value: panelCornerRadius)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        TabBarView(
            onAddHabit: {
                viewModel.canUse {
                    habitToEdit = nil
                    isShowingAddHabit = true
                }
            },
            onStatsTap: { isShowingStatistics = true },
            onSettingsTap: { isShowingSettings = true },
            onAITap: {
                if hasSeenAILanding {
                    isShowingAIChat = true
                } else {
                    withAnimation { isShowingAILanding = true }
                }
            }
        )
        .background(Color(UIColor.systemBackground))
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Sheets

    private var addHabitSheet: some View {
        AddHabitView(isPresented: $isShowingAddHabit, editingHabit: habitToEdit) { habit in
            UserDefaultsStore.usedCount += 1
            if habitToEdit != nil {
                viewModel.updateHabit(habit)
            } else {
                viewModel.addHabit(habit)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    private var datePickerSheet: some View {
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

    // MARK: - Overlays

    @ViewBuilder
    private var overlayContent: some View {
        if let selectedHabit = selectedHabitForDetail {
            OverlaySheet(
                isPresented: Binding(
                    get: { selectedHabitForDetail != nil },
                    set: { if !$0 { withAnimation { selectedHabitForDetail = nil } } }
                )
            ) {
                let streaks = viewModel.calculateStreaks(for: selectedHabit)
                HabitDetailView(
                    habit: selectedHabit,
                    isPresented: Binding(
                        get: { selectedHabitForDetail != nil },
                        set: { if !$0 { withAnimation { selectedHabitForDetail = nil } } }
                    ),
                    onEdit: {
                        habitToEdit = selectedHabit
                        isShowingAddHabit = true
                        withAnimation { selectedHabitForDetail = nil }
                    },
                    onFail: { viewModel.failHabit(selectedHabit, on: viewModel.selectedDate) },
                    dayStatus: { viewModel.dayStatus(for: $0) },
                    isHabitCompleted: { viewModel.isHabitCompleted(selectedHabit, on: $0) },
                    onToggle: { viewModel.toggle(selectedHabit) },
                    onTrack: { habitToTrack = selectedHabit },
                    currentStreak: streaks.current,
                    bestStreak: streaks.best,
                    totalLogs: viewModel.totalCompletedDays(for: selectedHabit)
                )
                .padding(.bottom, (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.safeAreaInsets.bottom ?? 0)
            }
            .zIndex(100)
        }

        if isShowingAILanding {
            AILandingView(isPresented: $isShowingAILanding) {
                hasSeenAILanding = true
                isShowingAIChat = true
            }
            .zIndex(200)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView(viewModel: .sample)
}
