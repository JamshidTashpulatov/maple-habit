import Foundation

struct HabitStatsService {

    // MARK: - Core Stats

    static func totalCompletedDays(for habit: HabitModel, completedHabitsByDate: [String: Set<UUID>]) -> Int {
        return completedHabitsByDate.values.filter { $0.contains(habit.id) }.count
    }

    static func calculateStreaks(for habit: HabitModel, completedHabitsByDate: [String: Set<UUID>]) -> (current: Int, best: Int) {
        let createdStart = Calendar.current.startOfDay(for: habit.createdAt)
        let today = Calendar.current.startOfDay(for: Date())

        var bestStreak = 0
        var tempStreak = 0

        var current = createdStart
        while current <= today {
            if isHabitScheduled(habit, on: current) {
                if isHabitCompleted(habit, on: current, completedHabitsByDate: completedHabitsByDate) {
                    tempStreak += 1
                    bestStreak = max(bestStreak, tempStreak)
                } else if current < today {

                    tempStreak = 0
                }
            }
            if let next = Calendar.current.date(byAdding: .day, value: 1, to: current) {
                current = next
            } else {
                break
            }
        }

        return (current: tempStreak, best: bestStreak)
    }

    static func completionPercentage(for habit: HabitModel, completedHabitsByDate: [String: Set<UUID>]) -> Int {
        let totalFinished = totalCompletedDays(for: habit, completedHabitsByDate: completedHabitsByDate)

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

        return min(100, Int((Double(totalFinished) / Double(totalScheduled)) * 100))
    }

    // MARK: - Day Scheduling & Completion

    static func dayStatus(for date: Date, habits: [HabitModel], completedHabitsByDate: [String: Set<UUID>]) -> DayStatus {
        let key = dateKey(date)
        let scheduled = habits.filter { isHabitScheduled($0, on: date) }
        guard !scheduled.isEmpty else { return .none }

        let doneCount = scheduled.filter {
            completedHabitsByDate[key]?.contains($0.id) ?? false
        }.count

        if doneCount == scheduled.count { return .completed }
        if doneCount > 0 { return .partial }

        let today = Calendar.current.startOfDay(for: Date())
        let day = Calendar.current.startOfDay(for: date)
        return day >= today ? .none : .missed
    }

    static func isHabitCompleted(_ habit: HabitModel, on date: Date, completedHabitsByDate: [String: Set<UUID>]) -> Bool {
        let key = dateKey(date)
        return completedHabitsByDate[key]?.contains(habit.id) ?? false
    }

    static func isHabitMissed(_ habit: HabitModel, on date: Date, completedHabitsByDate: [String: Set<UUID>]) -> Bool {
        let isScheduled = isHabitScheduled(habit, on: date)
        let isCompleted = isHabitCompleted(habit, on: date, completedHabitsByDate: completedHabitsByDate)
        let today = Calendar.current.startOfDay(for: Date())
        let targetDay = Calendar.current.startOfDay(for: date)

        return isScheduled && !isCompleted && targetDay < today
    }

    static func isHabitScheduled(_ habit: HabitModel, on date: Date) -> Bool {
        let targetStart = Calendar.current.startOfDay(for: date)
        let createdStart = Calendar.current.startOfDay(for: habit.createdAt)

        if targetStart < createdStart {
            return false
        }

        switch habit.streakType {
        case .daily:
            let weekday = Calendar.current.component(.weekday, from: targetStart) 
            let mappedWeekday = (weekday + 5) % 7 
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

    static func dateKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
