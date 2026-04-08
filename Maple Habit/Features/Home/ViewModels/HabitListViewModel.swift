import SwiftUI
import Combine

enum DayStatus {
    case completed  
    case partial    
    case missed     
    case none       
}

@MainActor
final class HabitListViewModel: ObservableObject {
    
    // MARK: - State
    
    @Published var habits: [HabitModel]
    @Published var selectedDate: Date = Date()
    @Published var showPaywall = false
    @Published var isSubscribed = UserDefaultsStore.isSubscribed
    @Published var habitsLoading = false
    private var completedHabitsByDate: [String: Set<UUID>] = [:]
    
    private var partialProgressByDate: [String: [UUID: Double]] = [:]
    
    private var failedHabitsByDate: [String: Set<UUID>] = [:]
    
    private let storage: HabitStorageProtocol
    private var cancellabels = Set<AnyCancellable>()
    // MARK: - Init
    
    init(habits: [HabitModel] = [], storage: HabitStorageProtocol = HabitStorage()) {
        self.storage = storage
        if !habits.isEmpty {
            self.habits = habits
        } else {
            habitsLoading = true
            self.habits = []
            loadData()
        }
    }
    
    // MARK: - Actions
    
    func toggle(_ habit: HabitModel) {
        let today = Calendar.current.startOfDay(for: Date())
        let target = Calendar.current.startOfDay(for: selectedDate)
        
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
            
            failedHabitsByDate[key]?.remove(habit.id)
            partialProgressByDate[key]?.removeValue(forKey: habit.id)
        }
        
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            habits[index].isCompleted = completedHabitsByDate[key]!.contains(habit.id)
        }
        
        objectWillChange.send()
        saveData()
    }
    
    func savePartialProgress(_ habit: HabitModel, progress: Double) {
        let key = dateKey(selectedDate)
        if partialProgressByDate[key] == nil {
            partialProgressByDate[key] = [:]
        }
        partialProgressByDate[key]![habit.id] = progress
        
        failedHabitsByDate[key]?.remove(habit.id)
        
        objectWillChange.send()
        saveData()
    }
    
    func failHabit(_ habit: HabitModel, on date: Date) {
        let key = dateKey(date)
        if failedHabitsByDate[key] == nil {
            failedHabitsByDate[key] = []
        }
        failedHabitsByDate[key]!.insert(habit.id)
        
        completedHabitsByDate[key]?.remove(habit.id)
        partialProgressByDate[key]?.removeValue(forKey: habit.id)
        
        objectWillChange.send()
        saveData()
    }
    
    func addHabit(_ habit: HabitModel) {
        var newHabit = habit
        newHabit.isScheduledToday = isHabitScheduled(newHabit, on: selectedDate)
        habits.append(newHabit)
        saveData()
        scheduleNotifications(for: newHabit)
    }
    
    func updateHabit(_ habit: HabitModel) {
        if let index = habits.firstIndex(where: { $0.id == habit.id }) {
            var updatedHabit = habit
            updatedHabit.isScheduledToday = isHabitScheduled(updatedHabit, on: selectedDate)
            habits[index] = updatedHabit
            saveData()
            scheduleNotifications(for: updatedHabit)
        }
    }
    
    func deleteHabit(_ habit: HabitModel) {
        // Cancel notifications first
        NotificationManager.shared.cancelHabitReminder(for: habit)
        
        // Remove from habits list
        habits.removeAll { $0.id == habit.id }
        
        // Clean up all progress maps
        for key in completedHabitsByDate.keys {
            completedHabitsByDate[key]?.remove(habit.id)
            if completedHabitsByDate[key]?.isEmpty == true { completedHabitsByDate[key] = nil }
        }
        for key in failedHabitsByDate.keys {
            failedHabitsByDate[key]?.remove(habit.id)
            if failedHabitsByDate[key]?.isEmpty == true { failedHabitsByDate[key] = nil }
        }
        for key in partialProgressByDate.keys {
            partialProgressByDate[key]?.removeValue(forKey: habit.id)
            if partialProgressByDate[key]?.isEmpty == true { partialProgressByDate[key] = nil }
        }
        
        // Re-evaluate day flags for current selected date
        selectDate(selectedDate)
        saveData()
    }
    
    // MARK: - Notifications
    
    private func scheduleNotifications(for habit: HabitModel) {
        if habit.hasReminder, let raw = habit.reminderTimeRaw, let match = ReminderTime.allCases.first(where: { $0.rawValue == raw }) {
            NotificationManager.shared.scheduleHabitReminder(for: habit, reminderDuration: match.timeInterval)
        } else {
            NotificationManager.shared.cancelHabitReminder(for: habit)
        }
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
        
        let key = dateKey(date)
        let completed = completedHabitsByDate[key] ?? []
        habits = habits.map { habit in
            var h = habit
            h.isScheduledToday = isHabitScheduled(h, on: date)
            h.isCompleted = completed.contains(h.id)
            return h
        }
    }
    
    // MARK: - Statistics
    
    func totalCompletedDays(for habit: HabitModel) -> Int {
        return HabitStatsService.totalCompletedDays(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    func calculateStreaks(for habit: HabitModel) -> (current: Int, best: Int) {
        return HabitStatsService.calculateStreaks(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    func completionPercentage(for habit: HabitModel) -> Int {
        return HabitStatsService.completionPercentage(for: habit, completedHabitsByDate: completedHabitsByDate)
    }
    
    // MARK: - Computed
    
    var completedCount: Int {
        habits.filter { $0.isScheduledToday && $0.isCompleted }.count
    }
    
    func dayStatus(for date: Date) -> DayStatus {
        return HabitStatsService.dayStatus(for: date, habits: habits, completedHabitsByDate: completedHabitsByDate)
    }
    
    func isHabitCompleted(_ habit: HabitModel, on date: Date) -> Bool {
        return HabitStatsService.isHabitCompleted(habit, on: date, completedHabitsByDate: completedHabitsByDate)
    }
    
    func partialProgress(for habit: HabitModel, on date: Date) -> Double {
        let key = dateKey(date)
        return partialProgressByDate[key]?[habit.id] ?? 0.0
    }
    
    func isHabitMissed(_ habit: HabitModel, on date: Date) -> Bool {
        return HabitStatsService.isHabitMissed(habit, on: date, completedHabitsByDate: completedHabitsByDate)
    }
    
    func isHabitFailed(_ habit: HabitModel, on date: Date) -> Bool {
        let key = dateKey(date)
        return failedHabitsByDate[key]?.contains(habit.id) ?? false
    }
    
    func isHabitScheduled(_ habit: HabitModel, on date: Date) -> Bool {
        return HabitStatsService.isHabitScheduled(habit, on: date)
    }
    
    func openPaywall(){
        showPaywall = true
    }
    
    // MARK: - App Progress Management
    
    func exportData() -> Data? {
        let export = HabitProgressData(habits: habits, completedHabitsByDate: completedHabitsByDate, partialProgressByDate: partialProgressByDate, failedHabitsByDate: failedHabitsByDate)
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
                self.partialProgressByDate = imported.partialProgressByDate ?? [:]
                self.failedHabitsByDate = imported.failedHabitsByDate ?? [:]
                self.selectDate(self.selectedDate)
            }
        }
    }
    
    func resetAllProgress() {
        habits.removeAll()
        completedHabitsByDate.removeAll()
        partialProgressByDate.removeAll()
        failedHabitsByDate.removeAll()
        selectDate(selectedDate)
        saveData()
    }
    
    // MARK: - Persistence (via Storage)
    
    private func saveData() {
        let progress = HabitProgressData(habits: habits, completedHabitsByDate: completedHabitsByDate, partialProgressByDate: partialProgressByDate, failedHabitsByDate: failedHabitsByDate)
        storage.saveData(progress)
    }
    
    func refresh() {
        loadData()
    }
    
    private func loadData() {
        if let data = storage.loadData() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.habits = data.habits
                self.completedHabitsByDate = data.completedHabitsByDate
                self.partialProgressByDate = data.partialProgressByDate ?? [:]
                self.failedHabitsByDate = data.failedHabitsByDate ?? [:]
                self.selectDate(self.selectedDate)
                self.habitsLoading = false
            }
        }
    }
    
    // MARK: - Select Date
    
    private func dateKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
    
    func canUse(completion: VoidBlock?){
        SubscriptionManager.shared.canUse { canUse in
            if canUse {
                completion?()
            }
        } showPaywall: {
            self.showPaywall = true
        }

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
    ])
}
