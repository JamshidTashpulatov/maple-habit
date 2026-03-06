import Foundation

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

    private let userDefaultsKey = "maple_habit_data"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadData() -> HabitProgressData? {
        guard let data = defaults.data(forKey: userDefaultsKey) else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(HabitProgressData.self, from: data)
    }

    func saveData(_ progress: HabitProgressData) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        if let data = try? encoder.encode(progress) {
            defaults.set(data, forKey: userDefaultsKey)
        }
    }
}
