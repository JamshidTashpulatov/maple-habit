import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: HabitListViewModel
    @ObservedObject private var customization = CustomizationStore.shared

    @AppStorage("hasSeenAILanding") private var hasSeenAILanding = false
    @State private var isExpanded = false
    @State private var dragOffset: CGFloat = 0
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
    @State private var habitListScrollOffset: CGFloat = 0

    private var topCornerRadius: CGFloat {
        // When pulled down (negative scroll = overscroll up), reduce corner radius
        let pull = max(0, -habitListScrollOffset)
        return max(0, 24 - pull * 0.8)
    }

    var body: some View {
        ZStack(alignment: .top) {

            customization.heroBGStyle.gradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(
                    habitCount: viewModel.habits.count,
                    streakCount: viewModel.completedCount,
                    selectedDate: viewModel.selectedDate,
                    isExpanded: isExpanded,
                    isSubscribed: viewModel.isSubscribed,
                    onDateTap: { viewModel.selectDate($0) },
                    onCalendarTap: { isShowingDatePicker = true },
                    dayStatus: { viewModel.dayStatus(for: $0) },
                    onTapPaywall: viewModel.openPaywall
                )
                .equatable()
                .onAppear(perform: {
                    viewModel.isSubscribed = UserDefaultsStore.isSubscribed
                })

                HabitListView(
                    viewModel: viewModel,
                    onDragChanged: handleDragChanged,
                    onDragEnded: handleDragEnded,
                    onSelect: { habit in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedHabitForDetail = habit
                        }
                    },
                    onTrack: { habit in
                        habitToTrack = habit
                    },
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
                        habitListScrollOffset = offset
                    }
                )
                .background(Color.white)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: topCornerRadius,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: topCornerRadius
                    )
                )
                .frame(maxHeight: .infinity, alignment: .top)
                .offset(y: dragOffset)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .sheet(isPresented: $viewModel.showPaywall, content: {
            PaywallView()
        })

        .overlay(alignment: .bottom) {
            TabBarView(
                onAddHabit: {
                    viewModel.canUse {
                        habitToEdit = nil
                        isShowingAddHabit = true
                    }
                },
                onStatsTap: {
                    isShowingStatistics = true
                },
                onSettingsTap: {
                    isShowingSettings = true
                },
                onAITap: {
                    if hasSeenAILanding {
                        isShowingAIChat = true
                    } else {
                        withAnimation {
                            isShowingAILanding = true
                        }
                    }
                }
            )
            .background(Color.white)
            .ignoresSafeArea(edges: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $isShowingOnboarding) {
            OnboardingView(isPresented: $isShowingOnboarding)
        }
        .onAppear {
            if !hasCompletedOnboarding {
                isShowingOnboarding = true
            }
        }
        .onChange(of: isShowingOnboarding) { newValue in
            if newValue == false {
                // Refresh data when onboarding is dismissed
                viewModel.refresh()
            }
        }
        .sheet(isPresented: $isShowingAddHabit) {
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
        .overlay {
            if let selectedHabit = selectedHabitForDetail {
                OverlaySheet(
                    isPresented: Binding(
                        get: { selectedHabitForDetail != nil },
                        set: { newValue in
                            if !newValue {
                                withAnimation { selectedHabitForDetail = nil }
                            }
                        }
                    )
                ) {
                    let streaks = viewModel.calculateStreaks(for: selectedHabit)
                    HabitDetailView(
                        habit: selectedHabit,
                        isPresented: Binding(
                            get: { selectedHabitForDetail != nil },
                            set: { newValue in
                                if !newValue {
                                    withAnimation { selectedHabitForDetail = nil }
                                }
                            }
                        ),
                        onEdit: {
                            habitToEdit = selectedHabit
                            isShowingAddHabit = true
                            withAnimation { selectedHabitForDetail = nil }
                        },
                        onFail: {
                            viewModel.failHabit(selectedHabit, on: viewModel.selectedDate)
                        },
                        dayStatus: { viewModel.dayStatus(for: $0) },
                        isHabitCompleted: { date in viewModel.isHabitCompleted(selectedHabit, on: date) },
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
        .fullScreenCover(item: $habitToTrack) { habit in
            let progress = viewModel.partialProgress(for: habit, on: viewModel.selectedDate)
            HabitTrackerView(
                habit: habit,
                initialProgress: progress,
                onProgressUpdate: { newProgress in
                    viewModel.savePartialProgress(habit, progress: newProgress)
                },
                onComplete: {
                    viewModel.toggle(habit)
                    viewModel.savePartialProgress(habit, progress: habit.goalValue)
                }
            )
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
