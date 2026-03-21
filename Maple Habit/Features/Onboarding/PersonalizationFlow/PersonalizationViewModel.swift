import SwiftUI
import Combine

struct PersonalizationOption: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let icon: Image
    
    static func == (lhs: PersonalizationOption, rhs: PersonalizationOption) -> Bool {
        lhs.id == rhs.id
    }
}

struct PersonalizationQuestion: Identifiable {
    let id = UUID()
    let title: String
    let options: [PersonalizationOption]
}

enum PersonalizationStep: Equatable {
    case question(Int) // Index of the question
    case processing
    case success
}

class PersonalizationViewModel: ObservableObject {
    @Published var currentStep: PersonalizationStep = .question(0)
    @Published var selections: [Int: PersonalizationOption] = [:] // Question index : Selected option
    @Published var generatedHabits: [HabitModel] = []
    @Published var isLoading = false
    @Published var error: Error?

    private let storage: HabitStorageProtocol = HabitStorage()
    
    let userId: String = {
        let key = "maple_habit_user_id"
        if let existing = UserDefaults.standard.string(forKey: key) {
            return existing
        }
        let newId = UUID().uuidString
        UserDefaults.standard.set(newId, forKey: key)
        return newId
    }()
    
    let questions: [PersonalizationQuestion] = [
        // ... (questions remain the same)
        PersonalizationQuestion(
            title: "How do you feel lately?",
            options: [
                PersonalizationOption(text: "Stressed or anxious", icon: Image("worry")),
                PersonalizationOption(text: "Tired or unmotivated", icon: Image("unhappy")),
                PersonalizationOption(text: "Okay, but could be better", icon: Image("relieved")),
                PersonalizationOption(text: "Energized and focused", icon: Image("relieved-01"))
            ]
        ),
        PersonalizationQuestion(
            title: "What do you want to improve right now?",
            options: [
                PersonalizationOption(text: "Focus and productivity", icon: Image("target-02")),
                PersonalizationOption(text: "Health and fitness", icon: Image("health")),
                PersonalizationOption(text: "Sleep and recovery", icon: Image("sleeping")),
                PersonalizationOption(text: "Digital discipline", icon: Image("computer"))
            ]
        ),
        PersonalizationQuestion(
            title: "How much time can you commit daily?",
            options: [
                PersonalizationOption(text: "Less than 5 minutes", icon: Image("time-half")),
                PersonalizationOption(text: "10-15 mins", icon: Image("time")),
                PersonalizationOption(text: "30+ minutes", icon: Image("hourglass"))
            ]
        ),
        PersonalizationQuestion(
            title: "What's your biggest struggle with habits?",
            options: [
                PersonalizationOption(text: "Staying consistent", icon: Image("checkmark-01")),
                PersonalizationOption(text: "Starting at all", icon: Image("status")),
                PersonalizationOption(text: "Forgetting or skipping", icon: Image("dashed-line")),
                PersonalizationOption(text: "Losing motivation", icon: Image("loom"))
            ]
        ),
        PersonalizationQuestion(
            title: "What's your ideal habit vibe?",
            options: [
                PersonalizationOption(text: "Structured and serious", icon: Image("pyramid")),
                PersonalizationOption(text: "Relaxed and mindful", icon: Image("snow")),
                PersonalizationOption(text: "Fun and gamified", icon: Image("game-controller")),
                PersonalizationOption(text: "Quiet and minimalist", icon: Image("spaceship"))
            ]
        )
    ]
    
    func nextStep() {
        switch currentStep {
        case .question(let index):
            if index < questions.count - 1 {
                currentStep = .question(index + 1)
            } else {
                currentStep = .processing
            }
        case .processing:
            currentStep = .success
        case .success:
            break
        }
    }
    
    @MainActor
    func generateHabits() async {
        isLoading = true
        error = nil
        
        // Map selections to quiz results for backend
        var quizResults: [String: String] = [:]
        for (index, option) in selections {
            let questionTitle = questions[index].title
            quizResults[questionTitle] = option.text
        }
        
        do {
            print("Requesting habits from API for quiz: \(quizResults)")
            let habits = try await AIService.generateHabits(userId: userId, quizResults: quizResults)
            print("Successfully received \(habits.count) habits from API")
            
            self.generatedHabits = habits
            saveHabitsToStorage(habits)
            
            // Advance to success step
            print("Advancing to success step")
            withAnimation {
                currentStep = .success
            }
        } catch {
            self.error = error
            print("❌ Failed to generate habits: \(error)")
            // Fallback to success anyway for now, or show error
            withAnimation {
                currentStep = .success
            }
        }
        
        isLoading = false
    }
    
    private func saveHabitsToStorage(_ newHabits: [HabitModel]) {
        if let existingData = storage.loadData() {
            var allHabits = existingData.habits
            allHabits.append(contentsOf: newHabits)
            
            let updatedData = HabitProgressData(
                habits: allHabits,
                completedHabitsByDate: existingData.completedHabitsByDate,
                partialProgressByDate: existingData.partialProgressByDate,
                failedHabitsByDate: existingData.failedHabitsByDate
            )
            storage.saveData(updatedData)
        } else {
            let data = HabitProgressData(
                habits: newHabits,
                completedHabitsByDate: [:],
                partialProgressByDate: [:],
                failedHabitsByDate: [:]
            )
            storage.saveData(data)
        }
    }
    
    func previousStep() {
        switch currentStep {
        case .question(let index):
            if index > 0 {
                currentStep = .question(index - 1)
            }
        default:
            break
        }
    }
}



