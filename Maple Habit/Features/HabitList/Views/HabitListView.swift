import SwiftUI

private struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct HabitListView: View {
    @ObservedObject var viewModel: HabitListViewModel

    var onDragChanged: ((CGFloat) -> Void)?
    var onDragEnded: ((CGFloat, CGFloat) -> Void)?
    var onSelect: ((HabitModel) -> Void)?
    var onTrack: ((HabitModel) -> Void)?
    var onEdit: ((HabitModel) -> Void)?
    var onAddHabit: (() -> Void)?
    var onScrollOffsetChanged: ((CGFloat) -> Void)?

    private var scheduledHabits: [HabitModel] {
        viewModel.habits.filter { $0.isScheduledToday }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            // Invisible anchor at top to measure overscroll
            GeometryReader { geo in
                Color.clear
                    .preference(
                        key: ScrollOffsetKey.self,
                        value: geo.frame(in: .named("habitScroll")).minY
                    )
            }
            .frame(height: 0)

            listContent
        }
        .coordinateSpace(name: "habitScroll")
        .onPreferenceChange(ScrollOffsetKey.self) { offset in
            onScrollOffsetChanged?(offset)
        }
    }

    // MARK: - List Content

    @ViewBuilder
    private var listContent: some View {
        if viewModel.habitsLoading {
            ProgressView()
                .scaleEffect(2)
                .padding(.top, 80)
        } else if viewModel.habits.isEmpty {
            EmptyStateView(onAddHabit: { onAddHabit?() })
        } else if scheduledHabits.isEmpty {
            header
            dashedDivider
            Spacer(minLength: 200)
        } else {
            header
            dashedDivider
            habitsRows
        }
    }

    // MARK: - Rows

    private var habitsRows: some View {
        VStack(spacing: 0) {
            let today = Calendar.current.startOfDay(for: Date())
            let target = Calendar.current.startOfDay(for: viewModel.selectedDate)
            let isPast = target < today
            let isFuture = target > today

            ForEach(scheduledHabits) { habit in
                HabitRowView(
                    habit: habit,
                    partialProgress: viewModel.partialProgress(for: habit, on: viewModel.selectedDate),
                    onToggle: {
                        if habit.type != .boolean && !habit.isCompleted {
                            onTrack?(habit)
                        } else {
                            viewModel.toggle(habit)
                        }
                    },
                    onSelect: { onSelect?(habit) },
                    onEdit: { onEdit?(habit) },
                    isPastDate: isPast,
                    isFutureDate: isFuture,
                    isFailed: viewModel.isHabitFailed(habit, on: viewModel.selectedDate)
                )
                dashedDivider
            }
        }
        .padding(.bottom, 100)
    }

    // MARK: - Header

    private var header: some View {
        Text("Your habits")
            .font(.system(size: 20, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.top, 31)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Dashed Divider

    private var dashedDivider: some View {
        GeometryReader { geo in
            Path { path in
                path.move(to: CGPoint(x: 20, y: 0.5))
                path.addLine(to: CGPoint(x: geo.size.width - 20, y: 0.5))
            }
            .stroke(
                Color(UIColor.systemGray4),
                style: StrokeStyle(lineWidth: 1, dash: [6, 4])
            )
        }
        .frame(height: 1)
    }
}

// MARK: - Preview

#Preview {
    HabitListView(viewModel: .sample)
        .background(Color.white)
}
