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
        let today = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: selectedDate)
        
        // Нельзя менять статус в прошедшие дни
        if target < today {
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
    }

    func addHabit(_ habit: HabitModel) {
        habits.append(habit)
    }

    func updateHabit(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index] = habit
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
    
    /// Total number of days this habit was completed
    func totalCompletedDays(for habit: HabitModel) -> Int {
        return completedHabitsByDate.values.filter { $0.contains(habit.id) }.count
    }
    
    /// Calculate percentage based on days scheduled since creation until today
    func completionPercentage(for habit: HabitModel) -> Int {
        let totalFinished = totalCompletedDays(for: habit)
        
        let createdStart = Calendar.current.startOfDay(for: habit.createdAt)
        let today = Calendar.current.startOfDay(for: Date())
        var totalScheduled = 0
        
        var current = createdStart
        while current <= today {
            if isHabitScheduled(habit, on: current) {
                totalScheduled += 1
            }
            if let next = Calendar.current.date(byAdding: .day, value: 1, to: current) {
                current = next
            } else {
                break
            }
        }
        
        guard totalScheduled > 0 else { return 0 }
        
        // Cap at 100 in case of data inconsistencies
        return min(100, Int((Double(totalFinished) / Double(totalScheduled)) * 100))
    }
    
    // MARK: - Computed

    var completedCount: Int {
        habits.filter(\.isCompleted).count
    }

    /// Статус дня для отображения в календаре
    func dayStatus(for date: Date) -> DayStatus {
        let key = dateKey(date)
        let scheduled = habits.filter { isHabitScheduled($0, on: date) }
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

    /// Проверка, выполнена ли конкретная привычка в заданный день
    func isHabitCompleted(_ habit: HabitModel, on date: Date) -> Bool {
        let key = dateKey(date)
        return completedHabitsByDate[key]?.contains(habit.id) ?? false
    }

    /// Проверка, запланирована ли привычка на конкретный день
    func isHabitScheduled(_ habit: HabitModel, on date: Date) -> Bool {
        let targetStart = Calendar.current.startOfDay(for: date)
        let createdStart = Calendar.current.startOfDay(for: habit.createdAt)
        
        // Привычку нельзя выполнить до её создания
        if targetStart < createdStart {
            return false
        }
        
        switch habit.streakType {
        case .daily:
            // streakWeekDays (0 = Пн, 1 = Вт, ..., 6 = Вс)
            // Но в Calendar: 1 = Вс, 2 = Пн, ..., 7 = Сб
            let weekday = Calendar.current.component(.weekday, from: targetStart) // 1...7
            let mappedWeekday = (weekday + 5) % 7 // Перевод в 0...6 (0 = Пн)
            
            return habit.streakWeekDays.contains(mappedWeekday)
            
        case .monthly:
            let dayNum = Calendar.current.component(.day, from: targetStart)
            return habit.streakMonthDays.contains(dayNum)
            
        case .intervals:
            let diffComponents = Calendar.current.dateComponents([.day], from: createdStart, to: targetStart)
            if let diffDays = diffComponents.day {
                return diffDays >= 0 && diffDays % habit.streakInterval == 0
            }
            return false
        }
    }

    // MARK: - App Progress Management
    
    struct ExportData: Codable {
        let habits: [HabitModel]
        let completedHabitsByDate: [String: Set<UUID>]
    }
    
    func exportData() -> Data? {
        let export = ExportData(habits: habits, completedHabitsByDate: completedHabitsByDate)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode(export)
    }
    
    func importData(from data: Data) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let imported = try? decoder.decode(ExportData.self, from: data) {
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
        // Here you would also clear UserDefaults or database if implemented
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
            title: "Go to bed",
            subtitle: "Get 8hrs of sleep",
            iconName: "icon-moon",
            iconColor: .orange
        ),
        HabitModel(
            title: "Wish Jamik happy birthday",
            subtitle: "5 Mins",
            iconName: "icon-cake",
            iconColor: .blue
        ),
        HabitModel(
            title: "Water Plants",
            subtitle: "35 Mins",
            iconName: "icon-leaf",
            iconColor: .green
        ),
    ])
}
