import Foundation
import CoreData
import SwiftUI
import UserNotifications

struct HabitProgressData: Codable {
    let habits: [HabitModel]
    let completedHabitsByDate: [String: Set<UUID>]
    var partialProgressByDate: [String: [UUID: Double]]?
    var failedHabitsByDate: [String: Set<UUID>]?
}

protocol HabitStorageProtocol {
    func loadData() -> HabitProgressData?
    func saveData(_ data: HabitProgressData)
}

final class HabitStorage: HabitStorageProtocol {

    private let context = CoreDataManager.shared.persistentContainer.viewContext

    func loadData() -> HabitProgressData? {
        var habits: [HabitModel] = []
        var completedHabitsByDate: [String: Set<UUID>] = [:]
        var partialProgress: [String: [UUID: Double]] = [:]
        var failedHabitsByDate: [String: Set<UUID>] = [:]

        context.performAndWait {
            // Fetch Habits
            let habitRequest = NSFetchRequest<NSManagedObject>(entityName: "HabitEntity")
            if let results = try? context.fetch(habitRequest) {
                for entity in results {
                    let id = entity.value(forKey: "id") as? UUID ?? UUID()
                    let title = entity.value(forKey: "title") as? String ?? ""
                    let subtitle = entity.value(forKey: "subtitle") as? String ?? ""
                    let iconName = entity.value(forKey: "iconName") as? String ?? ""
                    let iconColorHex = entity.value(forKey: "iconColorHex") as? String ?? "000000"
                    
                    let isCompleted = entity.value(forKey: "isCompleted") as? Bool ?? false
                    let isScheduledToday = entity.value(forKey: "isScheduledToday") as? Bool ?? true
                    let createdAt = entity.value(forKey: "createdAt") as? Date ?? Date()
                    let typeStr = entity.value(forKey: "type") as? String ?? "Complete"
                    let goalValue = entity.value(forKey: "goalValue") as? Double ?? 0
                    let streakTypeStr = entity.value(forKey: "streakType") as? String ?? "daily"
                    
                    let streakWeekDaysStr = entity.value(forKey: "streakWeekDays") as? String ?? "[]"
                    let streakMonthDaysStr = entity.value(forKey: "streakMonthDays") as? String ?? "[]"
                    let interval = entity.value(forKey: "streakInterval") as? Int ?? 2
                    
                    let wDays = (try? JSONDecoder().decode(Set<Int>.self, from: streakWeekDaysStr.data(using: .utf8)!)) ?? []
                    let mDays = (try? JSONDecoder().decode(Set<Int>.self, from: streakMonthDaysStr.data(using: .utf8)!)) ?? []
                    
                    let typ = HabitType(rawValue: typeStr) ?? .boolean
                    let stTyp = StreakType(rawValue: streakTypeStr) ?? .daily

                    let hasReminder = entity.value(forKey: "hasReminder") as? Bool ?? false
                    let reminderTimeRaw = entity.value(forKey: "reminderTimeRaw") as? String

                    let model = HabitModel(
                        id: id, title: title, subtitle: subtitle, iconName: iconName,
                        iconColor: Color(hex: iconColorHex), isCompleted: isCompleted,
                        isScheduledToday: isScheduledToday, createdAt: createdAt, type: typ,
                        goalValue: goalValue, streakType: stTyp, streakWeekDays: wDays,
                        streakMonthDays: mDays, streakInterval: interval,
                        hasReminder: hasReminder, reminderTimeRaw: reminderTimeRaw
                    )
                    habits.append(model)
                }
            }

            // Fetch Logs
            let logRequest = NSFetchRequest<NSManagedObject>(entityName: "HabitLogEntity")
            if let logResults = try? context.fetch(logRequest) {
                for log in logResults {
                    let habitId = log.value(forKey: "habitId") as? UUID ?? UUID()
                    let dateKey = log.value(forKey: "dateKey") as? String ?? ""
                    let status = log.value(forKey: "status") as? Int16 ?? 0
                    let prog = log.value(forKey: "partialProgress") as? Double ?? 0
                    
                    if status == 1 {
                        if completedHabitsByDate[dateKey] == nil { completedHabitsByDate[dateKey] = [] }
                        completedHabitsByDate[dateKey]?.insert(habitId)
                    } else if status == 2 {
                        if failedHabitsByDate[dateKey] == nil { failedHabitsByDate[dateKey] = [] }
                        failedHabitsByDate[dateKey]?.insert(habitId)
                    }
                    
                    if prog > 0 {
                        if partialProgress[dateKey] == nil { partialProgress[dateKey] = [:] }
                        partialProgress[dateKey]?[habitId] = prog
                    }
                }
            }
        }

        return HabitProgressData(
            habits: habits,
            completedHabitsByDate: completedHabitsByDate,
            partialProgressByDate: partialProgress.isEmpty ? nil : partialProgress,
            failedHabitsByDate: failedHabitsByDate.isEmpty ? nil : failedHabitsByDate
        )
    }

    func saveData(_ progress: HabitProgressData) {
        context.perform {
            print("💾 Saving \(progress.habits.count) habits to CoreData...")
            // Upsert Habits
            let habitRequest = NSFetchRequest<NSManagedObject>(entityName: "HabitEntity")
            let existingHabits = (try? self.context.fetch(habitRequest)) ?? []
            print("Found \(existingHabits.count) existing habits in DB")
            var habitMap = Dictionary(uniqueKeysWithValues: existingHabits.compactMap { ($0.value(forKey: "id") as? UUID, $0) })
            
            for habit in progress.habits {
                let entity = habitMap[habit.id] ?? NSEntityDescription.insertNewObject(forEntityName: "HabitEntity", into: self.context)
                
                print("Setting values for habit: \(habit.title) (\(habit.id))")
                entity.setValue(habit.id, forKey: "id")
                entity.setValue(habit.title, forKey: "title")
                entity.setValue(habit.subtitle, forKey: "subtitle")
                entity.setValue(habit.iconName, forKey: "iconName")
                entity.setValue(habit.iconColor.toHex() ?? "000000", forKey: "iconColorHex")
                entity.setValue(habit.isCompleted, forKey: "isCompleted")
                entity.setValue(habit.isScheduledToday, forKey: "isScheduledToday")
                entity.setValue(habit.createdAt, forKey: "createdAt")
                entity.setValue(habit.type.rawValue, forKey: "type")
                entity.setValue(habit.goalValue, forKey: "goalValue")
                entity.setValue(habit.streakType.rawValue, forKey: "streakType")
                
                let wData = try? JSONEncoder().encode(habit.streakWeekDays)
                entity.setValue(String(data: wData ?? Data(), encoding: .utf8), forKey: "streakWeekDays")
                
                let mData = try? JSONEncoder().encode(habit.streakMonthDays)
                entity.setValue(String(data: mData ?? Data(), encoding: .utf8), forKey: "streakMonthDays")
                
                entity.setValue(habit.streakInterval, forKey: "streakInterval")
                entity.setValue(habit.hasReminder, forKey: "hasReminder")
                entity.setValue(habit.reminderTimeRaw, forKey: "reminderTimeRaw")
                
                habitMap.removeValue(forKey: habit.id)
            }
            
            // Delete removed habits
            for (_, entity) in habitMap {
                self.context.delete(entity)
            }

            // Sync Logs (Clear all existing and rewrite)
            let logRequest = NSFetchRequest<NSManagedObject>(entityName: "HabitLogEntity")
            let existingLogs = (try? self.context.fetch(logRequest)) ?? []
            for log in existingLogs { self.context.delete(log) }
            
            var allDates = Set(progress.completedHabitsByDate.keys)
            if let failedKeys = progress.failedHabitsByDate?.keys {
                allDates.formUnion(failedKeys)
            }
            if let partialKeys = progress.partialProgressByDate?.keys {
                allDates.formUnion(partialKeys)
            }
            
            for dateKey in allDates {
                let completed = progress.completedHabitsByDate[dateKey] ?? []
                let failed = progress.failedHabitsByDate?[dateKey] ?? []
                let partials = progress.partialProgressByDate?[dateKey] ?? [:]
                
                let allHabits = completed.union(failed).union(Set(partials.keys))
                
                for hId in allHabits {
                    let log = NSEntityDescription.insertNewObject(forEntityName: "HabitLogEntity", into: self.context)
                    log.setValue(hId, forKey: "habitId")
                    log.setValue(dateKey, forKey: "dateKey")
                    
                    if completed.contains(hId) {
                        log.setValue(Int16(1), forKey: "status")
                    } else if failed.contains(hId) {
                        log.setValue(Int16(2), forKey: "status")
                    } else {
                        log.setValue(Int16(0), forKey: "status")
                    }
                    
                    log.setValue(partials[hId] ?? 0.0, forKey: "partialProgress")
                }
            }
            
            do {
                try self.context.save()
                print("✅ CoreData context saved successfully")
            } catch {
                print("❌ Failed to save to CoreData: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Core Data Manager

final class CoreDataManager {
    static let shared = CoreDataManager()

    let persistentContainer: NSPersistentContainer

    private init() {
        let model = CoreDataManager.createModel()
        persistentContainer = NSPersistentContainer(name: "MapleHabitDB", managedObjectModel: model)
        
        let description = persistentContainer.persistentStoreDescriptions.first
        description?.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        
        persistentContainer.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Failed to load CoreData: \(error.localizedDescription)")
            }
        }
    }

    private static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // MARK: - Habit Entity
        let habitEntity = NSEntityDescription()
        habitEntity.name = "HabitEntity"
        habitEntity.managedObjectClassName = "NSManagedObject"

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let titleAttr = NSAttributeDescription()
        titleAttr.name = "title"
        titleAttr.attributeType = .stringAttributeType
        titleAttr.isOptional = false

        let subtitleAttr = NSAttributeDescription()
        subtitleAttr.name = "subtitle"
        subtitleAttr.attributeType = .stringAttributeType
        subtitleAttr.isOptional = false

        let iconNameAttr = NSAttributeDescription()
        iconNameAttr.name = "iconName"
        iconNameAttr.attributeType = .stringAttributeType
        iconNameAttr.isOptional = false

        let iconColorHexAttr = NSAttributeDescription()
        iconColorHexAttr.name = "iconColorHex"
        iconColorHexAttr.attributeType = .stringAttributeType
        iconColorHexAttr.isOptional = false

        let isCompletedAttr = NSAttributeDescription()
        isCompletedAttr.name = "isCompleted"
        isCompletedAttr.attributeType = .booleanAttributeType
        isCompletedAttr.isOptional = false

        let isScheduledTodayAttr = NSAttributeDescription()
        isScheduledTodayAttr.name = "isScheduledToday"
        isScheduledTodayAttr.attributeType = .booleanAttributeType
        isScheduledTodayAttr.isOptional = false

        let createdAtAttr = NSAttributeDescription()
        createdAtAttr.name = "createdAt"
        createdAtAttr.attributeType = .dateAttributeType
        createdAtAttr.isOptional = false

        let typeAttr = NSAttributeDescription()
        typeAttr.name = "type"
        typeAttr.attributeType = .stringAttributeType
        typeAttr.isOptional = false

        let goalValueAttr = NSAttributeDescription()
        goalValueAttr.name = "goalValue"
        goalValueAttr.attributeType = .doubleAttributeType
        goalValueAttr.isOptional = false

        let streakTypeAttr = NSAttributeDescription()
        streakTypeAttr.name = "streakType"
        streakTypeAttr.attributeType = .stringAttributeType
        streakTypeAttr.isOptional = false

        let streakWeekDaysAttr = NSAttributeDescription()
        streakWeekDaysAttr.name = "streakWeekDays"
        streakWeekDaysAttr.attributeType = .stringAttributeType
        streakWeekDaysAttr.isOptional = false

        let streakMonthDaysAttr = NSAttributeDescription()
        streakMonthDaysAttr.name = "streakMonthDays"
        streakMonthDaysAttr.attributeType = .stringAttributeType
        streakMonthDaysAttr.isOptional = false

        let streakIntervalAttr = NSAttributeDescription()
        streakIntervalAttr.name = "streakInterval"
        streakIntervalAttr.attributeType = .integer64AttributeType
        streakIntervalAttr.isOptional = false

        let hasReminderAttr = NSAttributeDescription()
        hasReminderAttr.name = "hasReminder"
        hasReminderAttr.attributeType = .booleanAttributeType
        hasReminderAttr.isOptional = false

        let reminderTimeRawAttr = NSAttributeDescription()
        reminderTimeRawAttr.name = "reminderTimeRaw"
        reminderTimeRawAttr.attributeType = .stringAttributeType
        reminderTimeRawAttr.isOptional = true

        habitEntity.properties = [
            idAttr, titleAttr, subtitleAttr, iconNameAttr, iconColorHexAttr,
            isCompletedAttr, isScheduledTodayAttr, createdAtAttr, typeAttr,
            goalValueAttr, streakTypeAttr, streakWeekDaysAttr, streakMonthDaysAttr, streakIntervalAttr,
            hasReminderAttr, reminderTimeRawAttr
        ]

        // MARK: - Habit Log Entity
        let logEntity = NSEntityDescription()
        logEntity.name = "HabitLogEntity"
        logEntity.managedObjectClassName = "NSManagedObject"

        let logHabitIdAttr = NSAttributeDescription()
        logHabitIdAttr.name = "habitId"
        logHabitIdAttr.attributeType = .UUIDAttributeType
        logHabitIdAttr.isOptional = false

        let logDateKeyAttr = NSAttributeDescription()
        logDateKeyAttr.name = "dateKey"
        logDateKeyAttr.attributeType = .stringAttributeType
        logDateKeyAttr.isOptional = false

        let logStatusAttr = NSAttributeDescription()
        logStatusAttr.name = "status"
        logStatusAttr.attributeType = .integer16AttributeType
        logStatusAttr.isOptional = false // 1: completed, 2: failed

        let logProgressAttr = NSAttributeDescription()
        logProgressAttr.name = "partialProgress"
        logProgressAttr.attributeType = .doubleAttributeType
        logProgressAttr.isOptional = false

        logEntity.properties = [logHabitIdAttr, logDateKeyAttr, logStatusAttr, logProgressAttr]

        model.entities = [habitEntity, logEntity]
        return model
    }
}

// MARK: - Notification Manager

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permissions granted.")
            } else if let error = error {
                print("Notification permissions error: \(error.localizedDescription)")
            }
        }
    }

    func scheduleHabitReminder(for habit: HabitModel, reminderDuration: TimeInterval) {
        // Cancel existing
        cancelHabitReminder(for: habit)

        let content = UNMutableNotificationContent()
        content.title = "Time for \(habit.title)!"
        content.body = "Don't break your streak! Your goal: \(habit.subtitle)."
        content.sound = .default

        var dateComponentsSet = [DateComponents]()

        switch habit.streakType {
        case .daily:
            if habit.streakWeekDays.isEmpty { return }
            for weekdayInd in habit.streakWeekDays {
                // Calendar weekdays: Sunday=1, Monday=2.. mapping from 0=Mon, 6=Sun
                let calendarWeekday = (weekdayInd + 1 == 7) ? 1 : weekdayInd + 2
                var components = DateComponents()
                components.weekday = calendarWeekday
                
                let targetDate = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
                let reminderDate = targetDate.addingTimeInterval(-reminderDuration)
                components.hour = Calendar.current.component(.hour, from: reminderDate)
                components.minute = Calendar.current.component(.minute, from: reminderDate)
                dateComponentsSet.append(components)
            }
        case .monthly:
            for day in habit.streakMonthDays {
                var components = DateComponents()
                components.day = day
                let targetDate = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
                let reminderDate = targetDate.addingTimeInterval(-reminderDuration)
                components.hour = Calendar.current.component(.hour, from: reminderDate)
                components.minute = Calendar.current.component(.minute, from: reminderDate)
                dateComponentsSet.append(components)
            }
        case .intervals:
            break
        }

        for (i, components) in dateComponentsSet.enumerated() {
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: "\(habit.id.uuidString)-\(i)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                }
            }
        }
    }

    func cancelHabitReminder(for habit: HabitModel) {
        let identifiers = (0..<31).map { "\(habit.id.uuidString)-\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}
