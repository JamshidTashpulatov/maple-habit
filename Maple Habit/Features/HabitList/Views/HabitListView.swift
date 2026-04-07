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
        VStack(alignment: .leading, spacing: 0) {
            if viewModel.habits.isEmpty {
                Color.clear
                    .frame(height: 30)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 8)
                            .onChanged { value in
                                onDragChanged?(value.translation.height)
                            }
                            .onEnded { value in
                                onDragEnded?(
                                    value.translation.height,
                                    value.predictedEndTranslation.height
                                )
                            }
                    )
            }

            ScrollView(showsIndicators: false) {
                // Offset tracker anchor
                GeometryReader { geo in
                    Color.clear
                        .preference(
                            key: ScrollOffsetKey.self,
                            value: geo.frame(in: .named("habitScroll")).minY
                        )
                }
                .frame(height: 0)

                if viewModel.habitsLoading {
                    ProgressView()
                        .scaleEffect(2)
                }
                if viewModel.habits.isEmpty, !viewModel.habitsLoading {
                    EmptyStateView(onAddHabit: { onAddHabit?() })
                } else if !scheduledHabits.isEmpty {
                    header
                    dashedDivider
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
                } else {
                    header
                    dashedDivider
                    Color.clear
                        .frame(height: 1)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 8)
                                .onChanged { value in
                                    onDragChanged?(value.translation.height)
                                }
                                .onEnded { value in
                                    onDragEnded?(
                                        value.translation.height,
                                        value.predictedEndTranslation.height
                                    )
                                }
                        )
                }
            }
            .coordinateSpace(name: "habitScroll")
            .onPreferenceChange(ScrollOffsetKey.self) { offset in
                onScrollOffsetChanged?(offset)
            }
        }
    }

    // MARK: - Header (drag handle)

    private var header: some View {
        Text("Your habits")
            .font(.system(size: 20, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.top, 31)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        onDragChanged?(value.translation.height)
                    }
                    .onEnded { value in
                        onDragEnded?(
                            value.translation.height,
                            value.predictedEndTranslation.height
                        )
                    }
            )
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
