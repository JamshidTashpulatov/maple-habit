import SwiftUI

// MARK: - Main Add Habit View

struct AddHabitView: View {
    @Binding var isPresented: Bool
    var editingHabit: HabitModel? = nil
    let onSave: (HabitModel) -> Void

    @State private var title: String = ""
    @State private var selectedIcon: String = "icon-moon"
    @State private var selectedColor: Color = Color.defaultHabitColor
    @State private var showIconSelector = false
    @State private var showTargetPicker = false
    @State private var showStreakPicker = false
    @State private var showCategoryPicker = false
    @State private var showLogScreen = false
    @State private var showTemplates = false
    @State private var step: Int = 1
    @FocusState private var isTitleFocused: Bool
    @State private var selectedMeasurement: HabitMeasurement = .timer // Выбранное значение
    @State private var targetValue: Int = 30 // Значение Daily target
    @State private var selectedCategory: HabitCategory? = nil

    // Данные для Streak
    @State private var streakType: StreakType = .daily
    @State private var streakWeekDays: Set<Int> = [0,1,2,3,4,5,6]
    @State private var streakMonthDays: Set<Int> = []
    @State private var streakInterval: Int = 2
    
    // Данные для Reminder
    @State private var isReminderEnabled: Bool = false
    @State private var reminderTime: ReminderTime = .min30




    var body: some View {
        ZStack {
           Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: Drag Indicator
                DragIndicator()
                    .padding(.top, 10)

                // MARK: Dynamic Content
                if step == 1 {
                    // MARK: Top bar
                    HStack {
                        CloseButton {
                            isPresented = false
                        }

                        Spacer()

                        Button {
                            if !title.isEmpty {
                                withAnimation { step = 2 }
                            }
                        } label: {
                            Image("checkmarkwhite")
                                .frame(width: 44, height: 44)
                                .background(Color.checkmarkBgColor)
                                .cornerRadius(100)
                                .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                        }
                        .disabled(title.isEmpty)
                        .opacity(title.isEmpty ? 0.4 : 1)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 28)

                    // MARK: Icon
                    Button {
                        isTitleFocused = false
                        showIconSelector = true
                    } label: {
                        ZStack(alignment: .bottomTrailing) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [selectedColor.opacity(0.7), selectedColor],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 91, height: 91)
                                    .shadow(color: selectedColor.opacity(0.4), radius: 16, y: 8)

                                Image(selectedIcon)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 44, height: 44)
                                    .foregroundStyle(.white)
                            }

                            // Карандаш
                            ZStack {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 27, height: 27)
                                Image("pencil")
                            }
                            .offset(x: 4, y: 4)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 24)

                    // MARK: Title field
                    TextField("Enter a new habit", text: $title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .focused($isTitleFocused)
                        .tint(Color.tintGreenColor)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 63)
                        
                    // See templates
                    Button {
                        isTitleFocused = false
                        withAnimation {
                            showTemplates = true
                        }
                    } label: {
                        Text("See templates")
                            .build(color: .seeExamplesColor, font: .semibold(14)) 
                    }
                    .padding(.bottom, 18)

                    // MARK: Color picker row
                    ColorPickerRow(selectedColor: $selectedColor, presets: Color.habitColorPresets)
                        .padding(.horizontal, 24)
                    
                    Spacer()
                } else {
                    // STEP 2: Details Flow
                    VStack(spacing: 0) {
                        Spacer().frame(height: 24)
                        
                        // Big Icon without pencil
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [selectedColor.opacity(0.7), selectedColor],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 91, height: 91)
                                .shadow(color: selectedColor.opacity(0.4), radius: 16, y: 8)

                            Image(selectedIcon)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 44, height: 44)
                                .foregroundStyle(.white)
                        }
                        .padding(.bottom, 24)
                        
                        // Title and edit button
                        HStack(spacing: 12) {
                            Text(title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Button {
                                withAnimation { step = 1 }
                            } label: {
                                Image("pencil")
                                    .frame(width: 27, height: 27)
                                    .background(Color.white)
                                    .overlay(
                                        Circle().stroke(Color.colorStrokeColor, lineWidth: 1)
                                    )
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.bottom, 32)
                        
                        // Settings Pill list
                        VStack(spacing: 12) {
                            // Measurement Row
                            HStack(spacing: 12) {
                                Image(systemName: "ruler.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(UIColor.systemGray2))
                                    .frame(width: 24, height: 24)
                                
                                Text("Measurement")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Spacer()
                                
                                Menu {
                                    ForEach(HabitMeasurement.allCases) { measurement in
                                        Button {
                                            selectedMeasurement = measurement
                                        } label: {
                                            Label {
                                                Text(measurement.rawValue)
                                                    .build(color: .black, font: .heavy(14))
                                            } icon: {
                                                measurement.image
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(selectedMeasurement.rawValue)
                                            .font(.system(size: 16))
                                            .foregroundColor(Color(UIColor.systemGray))
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(Color(UIColor.systemGray3))
                                    }
                                    .contentShape(Rectangle())
                                }
                            }
                            .padding(.horizontal, 16)
                            .frame(height: 56)
                            .background(Color.addViewSettingsRowColor)
                            .clipShape(Capsule())
                            
                            Button {
                                showTargetPicker = true
                            } label: {
                                SettingRowView(
                                    icon: "target", 
                                    iconColor: .gray, 
                                    title: "Daily target", 
                                    value: "\(targetValue) \(selectedMeasurement.toHabitType.unit)", 
                                    showChevron: true
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button {
                                showStreakPicker = true
                            } label: {
                                SettingRowView(icon: "bolt.fill", iconColor: .gray, title: "Streak", value: streakValueString, showChevron: true)
                            }
                            .buttonStyle(PlainButtonStyle())
                            Button {
                                showCategoryPicker = true
                            } label: {
                                SettingRowView(icon: "circle.grid.3x3.fill", iconColor: .gray, title: "Category", value: selectedCategory?.rawValue ?? "Select", showChevron: true)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                        
                        // Box 2: Reminder
                        VStack(spacing: 16) {
                            HStack {
                                Text("Set reminder")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.primary)
                                Spacer()
                                Toggle("", isOn: $isReminderEnabled)
                                    .labelsHidden()
                                    .tint(Color.tintGreenColor)
                            }
                            .padding(.horizontal, 24)
                            
                            if isReminderEnabled {
                                HStack(spacing: 12) {
                                    Image(systemName: "hourglass")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(Color(UIColor.systemGray2))
                                        .frame(width: 24, height: 24)
                                    
                                    Text("Remind me")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                    
                                    Menu {
                                        ForEach(ReminderTime.allCases) { time in
                                            Button {
                                                reminderTime = time
                                            } label: {
                                                Text(time.rawValue)
                                                    .build(color: .black, font: .semibold(14))
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 12) {
                                            Text("\(reminderTime.rawValue) before")
                                                .font(.system(size: 16))
                                                .foregroundColor(Color(UIColor.systemGray))
                                            
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundColor(Color(UIColor.systemGray3))
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .menuOrder(.fixed)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 56)
                                .background(Color.addViewSettingsRowColor)
                                .clipShape(Capsule())
                                .padding(.horizontal, 24)
                            }
                        }
                        
                        
                        Spacer()
                        
                        // Continue Button
                        FullWidthButton(title: "Continue", style: .primary) {
                            saveHabit()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
            .disabled(showIconSelector || showTargetPicker || showStreakPicker || showCategoryPicker) // Блокируем фон, если открыт попап

            // Собственный попап Icon Selector
            if showIconSelector {
                OverlaySheet(isPresented: $showIconSelector) {
                    IconSelectorView(
                        selectedIcon: $selectedIcon,
                        selectedColor: $selectedColor,
                        isPresented: $showIconSelector
                    )
                }
                .zIndex(1)
            }
            
            // Собственный попап Daily Target
            if showTargetPicker {
                OverlaySheet(isPresented: $showTargetPicker) {
                    DailyTargetPickerView(
                        targetValue: $targetValue,
                        measurement: selectedMeasurement,
                        isPresented: $showTargetPicker
                    )
                }
                .zIndex(2)
            }
            
            // Собственный попап Streak
            if showStreakPicker {
                OverlaySheet(isPresented: $showStreakPicker) {
                    StreakPickerView(
                        isPresented: $showStreakPicker,
                        selectedTab: $streakType,
                        selectedWeekDays: $streakWeekDays,
                        selectedMonthDays: $streakMonthDays,
                        intervalDays: $streakInterval
                    )
                }
                .zIndex(3)
            }
            
            if showCategoryPicker {
                OverlaySheet(isPresented: $showCategoryPicker) {
                    CategoryPickerView(
                        selectedCategory: $selectedCategory,
                        isPresented: $showCategoryPicker
                    )
                }
                .zIndex(4)
            }
            
            // Templates Full View
            if showTemplates {
                TemplatesView(
                    isPresented: $showTemplates,
                    onSelect: { template in
                        // Применяем шаблон
                        self.title = template.title
                        self.selectedIcon = template.iconName
                        self.selectedColor = template.iconColor
                        self.selectedMeasurement = template.measurement
                        self.targetValue = template.targetValue
                        
                        // Переходим на шаг 2 и закрываем
                        withAnimation {
                            self.showTemplates = false
                            // Даем чуть времени окну закрыться перед переходом на шаг 2
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                withAnimation {
                                    self.step = 2
                                }
                            }
                        }
                    }
                )
                .transition(.move(edge: .bottom))
                .zIndex(5)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showIconSelector)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showTargetPicker)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showStreakPicker)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showCategoryPicker)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: showTemplates)
        .onAppear {
            if let habit = editingHabit {
                title = habit.title
                selectedIcon = habit.iconName
                selectedColor = habit.iconColor
                streakType = habit.streakType
                streakWeekDays = habit.streakWeekDays
                streakMonthDays = habit.streakMonthDays
                streakInterval = habit.streakInterval
                
                // Map HabitType back to HabitMeasurement if possible
                if habit.type == .timer { selectedMeasurement = .timer }
                else if habit.type == .count { selectedMeasurement = .count }
                else if habit.type == .volume { selectedMeasurement = .volume }
                else if habit.type == .distance { selectedMeasurement = .distance }
                else if habit.type == .steps { selectedMeasurement = .steps }
                else if habit.type == .reps { selectedMeasurement = .repsSets }
                
                targetValue = Int(habit.goalValue)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isTitleFocused = true
            }
        }
        .fullScreenCover(isPresented: $showLogScreen) {
            LogHabitView(isPresented: $showLogScreen, habitColor: selectedColor) {
                // При вызове onComplete из LogHabitView, сохраняем и закрываем всё
                let generatedSubtitle = "\(targetValue) \(selectedMeasurement == .timer ? "Mins" : selectedMeasurement.rawValue)"
                
                onSave(HabitModel(
                    id: editingHabit?.id ?? UUID(),
                    title: title,
                    subtitle: generatedSubtitle,
                    iconName: selectedIcon,
                    iconColor: selectedColor,
                    isCompleted: editingHabit?.isCompleted ?? false,
                    isScheduledToday: true, // Will be dynamically computed later
                    type: selectedMeasurement.toHabitType,
                    goalValue: Double(targetValue),
                    streakType: streakType,
                    streakWeekDays: streakWeekDays,
                    streakMonthDays: streakMonthDays,
                    streakInterval: streakInterval
                ))
                isPresented = false
            }
        }
    }

    private var streakValueString: String {
        switch streakType {
        case .daily:
            if streakWeekDays.count == 7 { return "Everyday" }
            if streakWeekDays.isEmpty { return "Not set" }
            return "\(streakWeekDays.count) days / week"
        case .monthly:
            if streakMonthDays.isEmpty { return "Not set" }
            return "\(streakMonthDays.count) days / month"
        case .intervals:
            return "Every \(streakInterval) days"
        }
    }

    private func saveHabit() {
        guard !title.isEmpty else { return }
        showLogScreen = true
    }
}


// MARK: - Preview

#Preview {
    AddHabitView(isPresented: .constant(true), onSave: { _ in })
}




