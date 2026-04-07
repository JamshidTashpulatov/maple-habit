import SwiftUI

private struct ScrollOffsetPrefKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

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

    // Scroll offset tracking
    @State private var scrollOffset: CGFloat = 0

    // Stats text collapses as user scrolls
    private var statsCollapse: CGFloat {
        let progress = min(1, max(0, scrollOffset / 80))
        return progress
    }

    private var panelCornerRadius: CGFloat {
        let r = 24 * (1 - statsCollapse)
        return max(0, r)
    }

    var body: some View {
        ZStack(alignment: .top) {
            customization.heroBGStyle.gradient
                .ignoresSafeArea()

            mainScrollContent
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

    // MARK: - Main Scroll

    private var mainScrollContent: some View {
        GeometryReader { outerGeo in
            ZStack(alignment: .top) {
                // Dark background header area (non-scrollable)
                VStack(spacing: 0) {
                    stickyTopBar
                    collapsibleStatsView
                    calendarSectionView
                }
                .frame(maxWidth: .infinity)

                // Scrollable content below the top bar
                scrollablePanel(outerGeo: outerGeo)
            }
        }
        .onAppear { viewModel.isSubscribed = UserDefaultsStore.isSubscribed }
        .ignoresSafeArea(edges: .bottom)
    }

    // Height of always-visible top portion (topBar + calendar)
    private let topBarHeight: CGFloat = 8 + 48 + 24 // top padding + button height + bottom padding
    private let statsHeight: CGFloat = 80
    private let calendarHeight: CGFloat = 150

    private var headerCollapsedHeight: CGFloat { topBarHeight + calendarHeight }
    private var headerFullHeight: CGFloat { topBarHeight + statsHeight + calendarHeight }

    private func scrollablePanel(outerGeo: GeometryProxy) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Spacer pushes white panel down below dark header
                Color.clear
                    .frame(height: headerFullHeight)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: ScrollOffsetPrefKey.self,
                                value: -geo.frame(in: .named("mainScroll")).minY
                            )
                        }
                    )

                habitPanelContent
                    .frame(minHeight: outerGeo.size.height - headerCollapsedHeight + 34)
            }
        }
        .coordinateSpace(name: "mainScroll")
        .onPreferenceChange(ScrollOffsetPrefKey.self) { value in
            scrollOffset = max(0, value)
        }
    }

    private var stickyTopBar: some View {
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
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 24)
    }

    private var collapsibleStatsView: some View {
        let opacity = max(0, 1 - scrollOffset / 60)
        let visibleHeight = max(0, statsHeight - scrollOffset)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text("You have").foregroundStyle(Color.white.opacity(0.6))
                Image("calendar")
                Text("\(viewModel.habits.count) habits").foregroundStyle(.white)
            }
            HStack(spacing: 6) {
                Text("and").foregroundStyle(Color.white.opacity(0.6))
                Image("streak")
                Text("\(viewModel.completedCount) streaks").foregroundStyle(.white)
                Text("today").foregroundStyle(Color.white.opacity(0.6))
            }
        }
        .font(.system(size: 24, weight: .bold))
        .padding(.horizontal, 20)
        .frame(height: visibleHeight, alignment: .top)
        .clipped()
        .opacity(opacity)
    }

    private var calendarSectionView: some View {
        CalendarStripView(
            selectedDate: viewModel.selectedDate,
            onDateTap: { viewModel.selectDate($0) },
            dayStatus: { viewModel.dayStatus(for: $0) }
        )
        .frame(height: calendarHeight)
    }

    private var habitPanelContent: some View {
        let habits = viewModel.habits.filter { $0.isScheduledToday }
        let today = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: viewModel.selectedDate)
        let isPast = target < today
        let isFuture = target > today

        return VStack(spacing: 0) {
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
        .padding(.bottom, 100)
        .frame(maxWidth: .infinity)
        .background(Color(UIColor.systemBackground))
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: panelCornerRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: panelCornerRadius
            )
        )
    }

    private var habitListHeader: some View {
        Text("Your habits")
            .font(.system(size: 20, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.top, 31)
            .padding(.bottom, 26)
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

// MARK: - Preview

#Preview {
    ContentView(viewModel: .sample)
}
