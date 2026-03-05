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

    private let storage: HabitStorageProtocol
    
    // MARK: - Init

    init(habits: [HabitModel] = [], storage: HabitStorageProtocol = HabitStorage()) {
        self.storage = storage
        if !habits.isEmpty {
            self.habits = habits
        } else {
            self.habits = []
            loadData()
        }
    }

    // MARK: - Actions

    func toggle(_ habit: HabitModel) {
        let today = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: selectedDate)
        
        // Нельзя менять статус в прошедшие и будущие дни
        if target != today {
            return
        }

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
        
        saveData()
    }

    func addHabit(_ habit: HabitModel) {
        habits.append(habit)
        saveData()
    }

    func updateHabit(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
            saveData()
        }
    }

    func selectDate(_ date: Date) {
        selectedDate = date

        // Загружаем состояние habits для выбранной даты
        let key = dateKey(date)
        let completed = completedHabitsByDate[key] ?? []
        for i in habits.indices {
            habits[i].isScheduledToday = isHabitScheduled(habits[i], on: date)
            habits[i].isCompleted = completed.contains(habits[i].id)
        }
    }

    // MARK: - Statistics
    
    func totalCompletedDays(for habit: HabitModel) -> Int {
        return HabitStatsService.totalCompletedDays(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    /// Calculate current and best streak for a habit
    func calculateStreaks(for habit: HabitModel) -> (current: Int, best: Int) {
        return HabitStatsService.calculateStreaks(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    /// Calculate percentage based on days scheduled since creation until today
    func completionPercentage(for habit: HabitModel) -> Int {
        return HabitStatsService.completionPercentage(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    // MARK: - Computed

    var completedCount: Int {
        habits.filter(\.isCompleted).count
    }

    /// Статус дня для отображения в календаре
    func dayStatus(for date: Date) -> DayStatus {
        return HabitStatsService.dayStatus(for: date, habits: habits, completedHabitsByDate: completedHabitsByDate)
    }

    /// Проверка, выполнена ли конкретная привычка в заданный день
    func isHabitCompleted(_ habit: HabitModel, on date: Date) -> Bool {
        return HabitStatsService.isHabitCompleted(habit, on: date, completedHabitsByDate: completedHabitsByDate)
    }

    /// Проверка, запланирована ли привычка на конкретный день
    func isHabitScheduled(_ habit: HabitModel, on date: Date) -> Bool {
        return HabitStatsService.isHabitScheduled(habit, on: date)
    }

    // MARK: - App Progress Management
    
    func exportData() -> Data? {
        let export = HabitProgressData(habits: habits, completedHabitsByDate: completedHabitsByDate)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode(export)
    }
    
    func importData(from data: Data) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let imported = try? decoder.decode(HabitProgressData.self, from: data) {
            DispatchQueue.main.async {
                self.habits = imported.habits
                self.completedHabitsByDate = imported.completedHabitsByDate
                self.selectDate(self.selectedDate)
            }
        }
    }
    
    func resetAllProgress() {
        habits.removeAll()
        completedHabitsByDate.removeAll()
        selectDate(selectedDate)
        saveData()
    }
    
    // MARK: - Persistence (via Storage)
    
    private func saveData() {
        let progress = HabitProgressData(habits: habits, completedHabitsByDate: completedHabitsByDate)
        storage.saveData(progress)
    }
    
    private func loadData() {
        if let data = storage.loadData() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.habits = data.habits
                self.completedHabitsByDate = data.completedHabitsByDate
                self.selectDate(self.selectedDate)
            }
        }
    }

    // MARK: - Select Date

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
            title: "Read Book",
            subtitle: "30 Mins",
            iconName: "book",
            iconColor: .blue,
            type: .timer,
            goalValue: 30
        ),
        HabitModel(
            title: "Drink Water",
            subtitle: "3 Glasses",
            iconName: "drop",
            iconColor: .cyan,
            type: .count,
            goalValue: 3
        ),
        HabitModel(
            title: "Go to bed",
            subtitle: "Get 8hrs of sleep",
            iconName: "icon-moon",
            iconColor: .orange
        ),
    ])
}
