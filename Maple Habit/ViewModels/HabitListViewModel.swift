import SwiftUI
import Combine

/// Статус выполнения привычек за день
enum DayStatus {
    case completed  // Все выполнены → зелёный кружок
    case partial    // Часть выполнена → жёлтый пунктир
    case missed     // Ни одна не выполнена → пустой кружок
    case none       // Нет данных (будущее)
}

final class HabitListViewModel: ObservableObject {

    // MARK: - State

    @Published var habits: [HabitModel]
    @Published var selectedDate: Date = Date()

    /// [dateKey: Set<HabitID>] — какие habits выполнены в каждый день
    private var completedHabitsByDate: [String: Set<UUID>] = [:]

    // MARK: - Init

    init(habits: [HabitModel] = []) {
        self.habits = habits
    }

    // MARK: - Actions

    func toggle(_ habit: HabitModel) {
        let key = dateKey(selectedDate)

        if completedHabitsByDate[key] == nil {
            completedHabitsByDate[key] = []
        }

        if completedHabitsByDate[key]!.contains(habit.id) {
            completedHabitsByDate[key]!.remove(habit.id)
        } else {
            completedHabitsByDate[key]!.insert(habit.id)
        }

        // Обновляем isCompleted для текущего отображения
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index].isCompleted = completedHabitsByDate[key]!.contains(habit.id)
        }
    }

    func addHabit(_ habit: HabitModel) {
        habits.append(habit)
    }

    func selectDate(_ date: Date) {
        selectedDate = date

        // Загружаем состояние habits для выбранной даты
        let key = dateKey(date)
        let completed = completedHabitsByDate[key] ?? []
        for i in habits.indices {
            habits[i].isCompleted = completed.contains(habits[i].id)
        }
    }

    // MARK: - Computed

    var completedCount: Int {
        habits.filter(\.isCompleted).count
    }

    /// Статус дня для отображения в календаре
    func dayStatus(for date: Date) -> DayStatus {
        let key = dateKey(date)
        let scheduled = habits.filter { $0.isScheduledToday }
        guard !scheduled.isEmpty else { return .none }

        let doneCount = scheduled.filter {
            completedHabitsByDate[key]?.contains($0.id) ?? false
        }.count

        if doneCount == scheduled.count { return .completed }
        if doneCount > 0 { return .partial }

        // Для будущих дат — .none, для прошлых — .missed
        let today = Calendar.current.startOfDay(for: Date())
        let day = Calendar.current.startOfDay(for: date)
        return day > today ? .none : .missed
    }

    // MARK: - Private

    private func dateKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

// MARK: - Sample data

extension HabitListViewModel {
    static let sample = HabitListViewModel(habits: [
        HabitModel(
            title: "Go to bed",
            subtitle: "Get 8hrs of sleep",
            iconName: "moon.fill",
            iconColor: .orange
        ),
        HabitModel(
            title: "Wish Jamik happy birthday",
            subtitle: "5 Mins",
            iconName: "gift.fill",
            iconColor: .blue
        ),
        HabitModel(
            title: "Water Plants",
            subtitle: "35 Mins",
            iconName: "leaf.fill",
            iconColor: .green
        ),
    ])
}
