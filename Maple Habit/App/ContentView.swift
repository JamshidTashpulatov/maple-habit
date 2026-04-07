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

    // Tracks how far the habit list has been scrolled up
    @State private var habitScrollOffset: CGFloat = 0

    // Stats fade out as user scrolls up (threshold = 60pt)
    private let statsCollapseThreshold: CGFloat = 60

    private var statsOpacity: Double {
        let progress = min(1.0, max(0, habitScrollOffset / statsCollapseThreshold))
        return Double(1.0 - progress)
    }

    // Dark header: topBar(~80) + stats(~80) + calendar(~150)
    private let topBarHeight: CGFloat = 80
    private let statsHeight: CGFloat = 80
    private let calendarHeight: CGFloat = 150

    private var darkHeaderHeight: CGFloat {
        topBarHeight + statsHeight + calendarHeight
    }

    var body: some View {
        ZStack(alignment: .top) {
            // 1. Full screen dark background
            customization.heroBGStyle.gradient
                .ignoresSafeArea()

            // 2. Fixed dark header (never moves)
            VStack(alignment: .leading, spacing: 0) {
                topBarView
                statsView
                calendarView
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // 3. Habit panel slides up over the dark header
            habitPanel
        }
        .overlay(alignment: .bottom) { tabBar }
        .overlay { overlayContent }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.showPaywall) { PaywallView() }
        .fullScreenCover(isPresented: $isShowingOnboarding) {
            OnboardingView(isPresented: $isShowingOnboarding)
        }
        .onAppear {
            viewModel.isSubscribed = UserDefaultsStore.isSubscribed
            if !hasCompletedOnboarding { isShowingOnboarding = true }
        }
        .onChange(of: isShowingOnboarding) { newValue in
            if !newValue { viewModel.refresh() }
        }
        .sheet(isPresented: $isShowingAddHabit) { addHabitSheet }
        .sheet(isPresented: $isShowingDatePicker) { datePickerSheet }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(
                isPresented: $isShowingSettings,
                isSubscribed: viewModel.isSubscribed,
                onReset: { viewModel.resetAllProgress() },
                onExport: { viewModel.exportData() },
                onImport: { data in viewModel.importData(from: data) }
            )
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

    // MARK: - Top Bar (fixed)

    private var topBarView: some View {
        HStack {
            if !viewModel.isSubscribed {
                Button { viewModel.openPaywall() } label: {
                    Image("greenstreak")
                }
            }
            Spacer()
            Button { isShowingDatePicker = true } label: {
                HStack(spacing: 6) {
                    Text(viewModel.selectedDate.formatted(.dateTime.day().month(.wide)))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
        .frame(height: topBarHeight)
    }

    // MARK: - Stats (fades when habit list scrolls up)

    private var statsView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text("You have")
                    .foregroundStyle(Color.white.opacity(0.6))
                Image("calendar")
                Text("\(viewModel.habits.count) habits")
                    .foregroundStyle(.white)
            }
            HStack(spacing: 6) {
                Text("and")
                    .foregroundStyle(Color.white.opacity(0.6))
                Image("streak")
                Text("\(viewModel.completedCount) streaks")
                    .foregroundStyle(.white)
                Text("today")
                    .foregroundStyle(Color.white.opacity(0.6))
            }
        }
        .font(.system(size: 24, weight: .bold))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .frame(height: statsHeight)
        .opacity(statsOpacity)
        .animation(.easeInOut(duration: 0.2), value: statsOpacity)
    }

    // MARK: - Calendar (always visible, fixed)

    private var calendarView: some View {
        CalendarStripView(
            selectedDate: viewModel.selectedDate,
            onDateTap: { viewModel.selectDate($0) },
            dayStatus: { viewModel.dayStatus(for: $0) }
        )
        .frame(height: calendarHeight)
    }

    // MARK: - Habit Panel (scrollable, slides over dark header)

    private var habitPanel: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let totalHeight = geo.size.height

            // Panel resting Y = below dark header
            let panelRestY = darkHeaderHeight + safeTop
            // Max scroll = stats height (calendar stays pinned)
            let maxScrollUp = statsHeight
            let clampedOffset = min(habitScrollOffset, maxScrollUp)
            let panelY = panelRestY - clampedOffset

            let minContentHeight = totalHeight - panelRestY + maxScrollUp + 120

            // Outer container with fixed corner radius — never changes
            ZStack(alignment: .top) {
                // White rounded background always visible at top
                Color(UIColor.systemBackground)
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 28,
                            bottomLeadingRadius: 0,
                            bottomTrailingRadius: 0,
                            topTrailingRadius: 28
                        )
                    )

                ScrollViewWithOffset(offset: $habitScrollOffset) {
                    habitPanelContent
                        .frame(minHeight: minContentHeight)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(y: panelY)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Habit Panel Content

    @ViewBuilder
    private var habitPanelContent: some View {
        let habits = viewModel.habits.filter { $0.isScheduledToday }
        let today = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: viewModel.selectedDate)
        let isPast = target < today
        let isFuture = target > today

        VStack(spacing: 0) {
            if viewModel.habitsLoading {
                ProgressView().scaleEffect(2).padding(.top, 80)
            } else if viewModel.habits.isEmpty {
                EmptyStateView(onAddHabit: {
                    viewModel.canUse { habitToEdit = nil; isShowingAddHabit = true }
                })
            } else {
                habitListHeader
                habitDashedDivider
                if habits.isEmpty {
                    Spacer(minLength: 200)
                } else {
                    ForEach(habits) { habit in
                        HabitRowView(
                            habit: habit,
                            partialProgress: viewModel.partialProgress(for: habit, on: viewModel.selectedDate),
                            onToggle: {
                                if habit.type != .boolean && !habit.isCompleted {
                                    habitToTrack = habit
                                } else { viewModel.toggle(habit) }
                            },
                            onSelect: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    selectedHabitForDetail = habit
                                }
                            },
                            onEdit: { habitToEdit = habit; isShowingAddHabit = true },
                            isPastDate: isPast,
                            isFutureDate: isFuture,
                            isFailed: viewModel.isHabitFailed(habit, on: viewModel.selectedDate)
                        )
                        habitDashedDivider
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 120)
        .background(Color(UIColor.systemBackground))
    }

    private var habitListHeader: some View {
        Text("Your habits")
            .font(.system(size: 20, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.top, 28)
            .padding(.bottom, 22)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var habitDashedDivider: some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: CGPoint(x: 20, y: 0.5))
                path.addLine(to: CGPoint(x: geo.size.width - 20, y: 0.5))
            }
            .stroke(Color(UIColor.systemGray4), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
        }
        .frame(height: 1)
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

// MARK: - ScrollView with offset tracking

private struct ScrollOffsetPrefKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct ScrollViewWithOffset<Content: View>: View {
    @Binding var offset: CGFloat
    let content: () -> Content

    var body: some View {
        ScrollView(showsIndicators: false) {
            ZStack(alignment: .top) {
                GeometryReader { geo in
                    Color.clear.preference(
                        key: ScrollOffsetPrefKey.self,
                        value: -geo.frame(in: .named("habitScrollSpace")).minY
                    )
                }
                .frame(height: 0)
                content()
            }
        }
        .coordinateSpace(name: "habitScrollSpace")
        .onPreferenceChange(ScrollOffsetPrefKey.self) { val in
            offset = max(0, val)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView(viewModel: .sample)
}
