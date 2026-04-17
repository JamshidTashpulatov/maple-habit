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
    
    // Bottom sheet style slide (0 = collapsed, maxSlide = expanded)
    @State private var panelSlide: CGFloat = 0
    @GestureState private var panelDragDelta: CGFloat = 0
    @GestureState private var isPanelDragging: Bool = false

    // Dark header component heights
    private let topBarHeight: CGFloat = 80
    private let statsHeight: CGFloat = 80
    // CalendarDayView height is 121; keep it tight to avoid phantom space.
    private let calendarHeight: CGFloat = 121
    // Gap between Days timeline and habit panel
    private let panelTopGap: CGFloat = 32
    // Panel can slide up by at most: statsHeight (keep gap constant)
    private var maxPanelSlide: CGFloat { statsHeight }

    // Stats fade: fade faster than collapse to avoid visible clipping.
    private var statsOpacity: Double {
        pow(1.0 - headerCollapseProgress, 2.2)
    }

    // Stats slide up slightly as it fades
    private var statsOffsetY: CGFloat {
        -CGFloat(headerCollapseProgress) * 18
    }
    
    private var headerCollapse: CGFloat {
        if isPanelDragging {
            return min(max(panelSlide + panelDragDelta, 0), maxPanelSlide)
        }
        let scrollDriven = min(max(habitScrollOffset, 0), maxPanelSlide)
        let snapDriven = min(max(panelSlide, 0), maxPanelSlide)
        return max(scrollDriven, snapDriven)
    }
    
    private var headerCollapseProgress: Double {
        let maxSlide = maxPanelSlide
        guard maxSlide > 0 else { return 0 }
        return min(1.0, max(0.0, Double(headerCollapse / maxSlide)))
    }

    var body: some View {
        ZStack(alignment: .top) {
            // 1. Full screen dark background
            Color(hex: "0C0A09")
                .ignoresSafeArea()

            // 2. Fixed dark header sections
            VStack(alignment: .leading, spacing: 0) {
                topBarView
                statsView
                calendarView
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Only animate snap changes (drag release); scroll-driven changes are immediate.
            .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.9, blendDuration: 0.15), value: panelSlide)

            // 3. Habit panel positioned & scrollable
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
        .onChange(of: habitScrollOffset) { newOffset in
            // When scroll returns to top, reset manual panelSlide so header can re-expand
            if newOffset <= 0 && panelSlide > 0 {
                panelSlide = 0
            }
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

    // MARK: - Stats (fades + slides up when habit list scrolls up)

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
        .frame(
            height: max(0, statsHeight * CGFloat(1.0 - headerCollapseProgress)),
            alignment: .top
        )
        .clipped()
        .opacity(statsOpacity)
        .blur(radius: 10 * CGFloat(headerCollapseProgress))
        .offset(y: statsOffsetY)
    }

    // MARK: - Calendar (always visible, fixed)

    private var calendarView: some View {
        CalendarStripView(
            selectedDate: viewModel.selectedDate,
            onDateTap: { viewModel.selectDate($0) },
            dayStatus: { viewModel.dayStatus(for: $0) }
        )
        .frame(height: calendarHeight, alignment: .bottom)
    }

    // MARK: - Habit Panel (slides up over hero as user scrolls)

    private var habitPanel: some View {
        GeometryReader { geo in
            let screenHeight = geo.size.height

            // Note: header already accounts for top safe-area; do not add safe-area again here.
            let restingTop = topBarHeight + statsHeight + calendarHeight + panelTopGap

            let maxSlide = maxPanelSlide
            let clampedScroll = headerCollapse

            // Panel height fills from its top position to bottom of screen
            let panelHeight = screenHeight - restingTop + maxSlide

            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    // Grab zone — always draggable
                    Color.clear
                        .frame(height: 20)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .gesture(panelDragGesture(maxSlide: maxSlide))

                    scrollableContent(panelHeight: panelHeight)
                }

                // Progressive blur at top — covers grab zone + scroll top
                ProgressiveBlurView(direction: .top, blurStyle: .systemMaterial)
                    .frame(height: 44)
                    .allowsHitTesting(false)
            }
            .background(Color.white)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 28,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 28
                )
            )
            .frame(width: geo.size.width, height: panelHeight)
            .offset(y: restingTop - clampedScroll)
            .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.9, blendDuration: 0.15), value: panelSlide)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    @ViewBuilder
    private func scrollableContent(panelHeight: CGFloat) -> some View {
        if #available(iOS 18.0, *) {
            ScrollView(showsIndicators: false) {
                habitPanelContent
                    .frame(minHeight: panelHeight, alignment: .top)
                    .padding(.top, 4)
            }
            .onScrollGeometryChange(for: CGFloat.self) { geo in
                geo.contentOffset.y
            } action: { _, newValue in
                if !isPanelDragging {
                    habitScrollOffset = newValue
                }
            }
        } else {
            ScrollView(showsIndicators: false) {
                habitPanelContent
                    .frame(minHeight: panelHeight, alignment: .top)
                    .padding(.top, 4)
                    .background(
                        GeometryReader { geo -> Color in
                            let val = -geo.frame(in: .named("panelScrollFallback")).minY
                            DispatchQueue.main.async {
                                if !self.isPanelDragging {
                                    self.habitScrollOffset = val
                                }
                            }
                            return Color.clear
                        }
                    )
            }
            .coordinateSpace(name: "panelScrollFallback")
        }
    }

    private func panelDragGesture(maxSlide: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .local)
            .updating($isPanelDragging) { _, state, _ in
                state = true
            }
            .updating($panelDragDelta) { value, state, _ in
                state = -value.translation.height
            }
            .onEnded { value in
                let delta = -value.translation.height
                let proposed = panelSlide + delta
                let clamped = min(max(proposed, 0), maxSlide)

                let velocityHint = -value.predictedEndTranslation.height
                let shouldExpand: Bool = {
                    if velocityHint > 160 { return true }
                    if velocityHint < -160 { return false }
                    return clamped > (maxSlide * 0.46)
                }()

                withAnimation(.interactiveSpring(response: 0.34, dampingFraction: 0.92, blendDuration: 0.15)) {
                    panelSlide = shouldExpand ? maxSlide : 0
                }
            }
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
                ProgressView().scaleEffect(2).padding(.top, 60)
            } else if viewModel.habits.isEmpty {
                EmptyStateView(onAddHabit: {
                    viewModel.canUse { habitToEdit = nil; isShowingAddHabit = true }
                })
            } else if habits.isEmpty {
                Spacer(minLength: 200)
            } else {
                ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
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
                    if index < habits.count - 1 {
                        habitBlurDivider
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 0)
        .padding(.bottom, 120)
    }

    private var habitBlurDivider: some View {
        ProgressiveBlurView(direction: .top, blurStyle: .light)
            .frame(height: 8)
            .opacity(0.25)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        ZStack(alignment: .bottom) {
            // Progressive blur background for tab bar
            VStack(spacing: 0) {
                Spacer()
                ZStack {
                    ProgressiveBlurView(direction: .bottom, blurStyle: .systemMaterial)
                    Color.white.opacity(0.6)
                        .allowsHitTesting(false)
                }
                .frame(height: 110)
            }
            .ignoresSafeArea(edges: .bottom)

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
            .padding(.bottom, 4)
        }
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
                    onDelete: {
                        viewModel.deleteHabit(selectedHabit)
                        withAnimation { selectedHabitForDetail = nil }
                    },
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
    var isOffsetEnabled: Bool = true
    var isScrollEnabled: Bool = true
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
        .scrollDisabled(!isScrollEnabled)
        .coordinateSpace(name: "habitScrollSpace")
        .onPreferenceChange(ScrollOffsetPrefKey.self) { val in
            guard isOffsetEnabled else { return }
            offset = val
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView(viewModel: .sample)
}
