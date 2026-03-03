import SwiftUI

// MARK: - Main Add Habit View

struct AddHabitView: View {
    @Binding var isPresented: Bool
    var editingHabit: HabitModel? = nil
    let onSave: (HabitModel) -> Void

    @State private var title: String = ""
    @State private var selectedIcon: String = "icon-moon"
    @State private var selectedColor: Color = Color(hex: "4DC9F0")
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


    private let colorPresets: [(Color, String)] = [
        (Color(hex: "50D2FF"), "50D2FF"),
        (Color(hex: "140F10"), "140F10"),
        (Color(hex: "FF5358"), "FF5358"),
        (Color(hex: "007AFF"), "007AFF"),
        (Color(hex: "62BA46"), "62BA46"),
        (Color(hex: "F74F9E"), "F74F9E"),
        (Color(hex: "A550A7"), "A550A7"),
        (Color(hex: "FFD700"), "FFD700"),
    ]

    var body: some View {
        ZStack {
           Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: Drag Indicator
                Capsule()
                    .fill(Color.dragIndicatorColor)
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                // MARK: Dynamic Content
                if step == 1 {
                    // MARK: Top bar
                    HStack {
                        Button {
                            isPresented = false
                        } label: {
                            Image("xmark")
                                .frame(width: 44, height: 44)
                                .background(Color.xmarkBgColor)
                                .cornerRadius(100)
                                .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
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
                        .tint(Color(hex: "8DC63F"))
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
                    ColorPickerRow(selectedColor: $selectedColor, presets: colorPresets)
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
                                        Circle().stroke(Color(hex: "F9F9F9"), lineWidth: 1)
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
                                SettingRowView(icon: "target", iconColor: .gray, title: "Daily target", value: "\(targetValue) mins", showChevron: true)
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
                                    .tint(Color(hex: "8DC63F"))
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
                        Button {
                            saveHabit()
                        } label: {
                            Text("Continue")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.black)
                                .cornerRadius(28)
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
            .disabled(showIconSelector || showTargetPicker || showStreakPicker || showCategoryPicker) // Блокируем фон, если открыт попап

            // Собственный попап Icon Selector
            if showIconSelector {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showIconSelector = false
                    }

                VStack {
                    Spacer()
                    IconSelectorView(
                        selectedIcon: $selectedIcon,
                        selectedColor: $selectedColor,
                        isPresented: $showIconSelector
                    )
                    .transition(.scale(scale: 0.95).combined(with: .opacity).combined(with: .move(edge: .bottom)))
                    .padding(.bottom, 29)
                }
                .zIndex(1)
            }
            
            // Собственный попап Daily Target
            if showTargetPicker {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showTargetPicker = false
                    }

                VStack {
                    Spacer()
                    DailyTargetPickerView(
                        targetValue: $targetValue,
                        isPresented: $showTargetPicker
                    )
                    .transition(.scale(scale: 0.95).combined(with: .opacity).combined(with: .move(edge: .bottom)))
                    .padding(.bottom, 10)
                }
                .zIndex(2)
            }
            
            // Собственный попап Streak
            if showStreakPicker {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showStreakPicker = false
                    }

                VStack {
                    Spacer()
                    StreakPickerView(
                        isPresented: $showStreakPicker,
                        selectedTab: $streakType,
                        selectedWeekDays: $streakWeekDays,
                        selectedMonthDays: $streakMonthDays,
                        intervalDays: $streakInterval
                    )
                    .transition(.scale(scale: 0.95).combined(with: .opacity).combined(with: .move(edge: .bottom)))
                    .padding(.bottom, 10)
                }
                .zIndex(3)
            }
            
            // Собственный попап Category
            if showCategoryPicker {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showCategoryPicker = false
                    }

                VStack {
                    Spacer()
                    CategoryPickerView(
                        selectedCategory: $selectedCategory,
                        isPresented: $showCategoryPicker
                    )
                    .transition(.scale(scale: 0.95).combined(with: .opacity).combined(with: .move(edge: .bottom)))
                    .padding(.bottom, 10)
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

// MARK: - Color Picker Row (reusable)

struct ColorPickerRow: View {
    @Binding var selectedColor: Color
    let presets: [(Color, String)]
    @State private var showColorPicker = false

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Gradient circle — открывает полноэкранный color picker
                Button {
                    showColorPicker = true
                } label: {
                    Circle()
                        .fill(
                            AngularGradient(
                                colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red],
                                center: .center
                            )
                        )
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)

                // Разделитель
                Rectangle()
                    .fill(Color(UIColor.systemGray4))
                    .frame(width: 1, height: 32)

                // Presets
                ForEach(presets, id: \.1) { color, _ in
                    let isSelected = selectedColor == color
                    ZStack {
                        Circle()
                            .fill(isSelected ? .white : color)
                            .frame(width: 36, height: 36)
                        if isSelected {
                            Circle()
                                .strokeBorder(color, lineWidth: 9)
                                .frame(width: 36, height: 36)
                        }
                    }
                    .onTapGesture { selectedColor = color }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.05), radius: 11, x: 0, y: 4)
        .sheet(isPresented: $showColorPicker) {
            NativeColorPicker(color: $selectedColor)
                .ignoresSafeArea()
        }
    }
}

// MARK: - Icon Selector Sheet

struct IconSelectorView: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: Color
    @Binding var isPresented: Bool

    private let icons: [[String]] = [
        ["icon-moon", "icon-sun", "icon-cake", "icon-sale", "icon-saturn"],
        ["icon-leaf", "icon-bigtree", "icon-fire", "icon-star", "icon-bus"],
        ["icon-bicycle", "icon-ufo", "icon-treadmill", "icon-airplane", "icon-wheel"],
        ["icon-phone", "icon-comet", "icon-tree", "icon-home", "icon-mouse"],
        ["icon-rain", "icon-idea", "icon-tram", "icon-stream", "icon-tags"]
    ]

    private let colorPresets: [Color] = [
        Color(hex: "4DC9F0"),
        Color(hex: "000000"),
        Color(hex: "EC6353"),
        Color(hex: "4A90E2"),
        Color(hex: "8DC63F"),
        Color(hex: "FF69B4"),
        Color(hex: "FF9500"),
        Color(hex: "AF52DE"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            ZStack {
                Text("Select icon")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image("xmark")
                            .frame(width: 44, height: 44)
                            .background(Color.xmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image("checkmarkwhite")
                            .frame(width: 44, height: 44)
                            .background(Color.checkmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                        
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 20)

            // Selected icon preview
            Circle()
                .fill(
                    LinearGradient(
                        colors: [selectedColor.opacity(0.7), selectedColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 91, height: 91)
                .shadow(color: selectedColor.opacity(0.4), radius: 12, y: 6)
                .overlay {
                    Image(selectedIcon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 31)

            // Icon grid
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    ForEach(icons.indices, id: \.self) { row in
                        HStack(spacing: 12) {
                            ForEach(icons[row], id: \.self) { icon in
                                Button {
                                    selectedIcon = icon
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(selectedIcon == icon
                                                ? selectedColor
                                                : Color(UIColor.systemGray5))
                                            .frame(width: 52, height: 52)
                                        Image(icon)
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 24, height: 24)
                                            .foregroundStyle(selectedIcon == icon ? .white : Color(UIColor.systemGray))
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 16)
            }

            // Color picker row
            ColorPickerRow(selectedColor: $selectedColor, presets: colorPresets.map { ($0, String(describing: $0)) })
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.vertical, 40)
    }
}

// MARK: - Reminder Settings Enum
enum ReminderTime: String, CaseIterable, Identifiable {
    case min30 = "30 Mins"
    case min10 = "10 Mins"
    case min5 = "5 Mins"
    case hour1 = "1 Hour"
    case day1 = "1 Day"
    case min20 = "20 Mins"
    
    var id: String { self.rawValue }
}

// MARK: - Habit Measurement Enum
enum HabitMeasurement: String, CaseIterable, Identifiable {
    case timer = "Timer"
    case count = "Count"
    case volume = "Volume"
    case distance = "Distance"
    case steps = "Steps"
    case repsSets = "Reps / Sets"
    
    var id: String { self.rawValue }
    
    var image: Image {
        switch self {
        case .timer: return Image("timer") // Используйте свои названия ассетов
        case .count: return Image("count")
        case .volume: return Image("volume")
        case .distance: return Image("distance")
        case .steps: return Image("steps")
        case .repsSets: return Image("reps")
        }
    }
}

// MARK: - UIColorWell wrapper (надёжно открывает color picker)

import UIKit

// MARK: - Setting Row View

struct SettingRowView: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let showChevron: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(UIColor.systemGray2))
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16))
                .foregroundColor(Color(UIColor.systemGray))
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(UIColor.systemGray3))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(Color.addViewSettingsRowColor)
        .clipShape(Capsule())
    }
        
}

// MARK: - UIColor Picker Wrapper

import UIKit

struct NativeColorPicker: UIViewControllerRepresentable {
    @Binding var color: Color
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIColorPickerViewController {
        let picker = UIColorPickerViewController()
        picker.supportsAlpha = false
        picker.selectedColor = UIColor(color)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIColorPickerViewController, context: Context) {
        uiViewController.selectedColor = UIColor(color)
    }

    class Coordinator: NSObject, UIColorPickerViewControllerDelegate {
        var parent: NativeColorPicker
        init(_ parent: NativeColorPicker) { self.parent = parent }

        func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
            parent.color = Color(viewController.selectedColor)
        }

        func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
            parent.dismiss()
        }
    }
}

// MARK: - Preview

#Preview {
    AddHabitView(isPresented: .constant(true), onSave: { _ in })
}

// MARK: - Daily Target Picker View

struct DailyTargetPickerView: View {
    @Binding var targetValue: Int
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "E0E0E0"))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Daily target")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 48)
            
            // Picker (Minus, Value, Plus)
            HStack(spacing: 40) {
                Button {
                    if targetValue > 5 {
                        targetValue -= 5
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "F4F4F4"))
                            .frame(width: 56, height: 56)
                        Image(systemName: "minus")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                    }
                }
                
                VStack(spacing: 4) {
                    Text("\(targetValue)")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    
                    Text("Mins")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(UIColor.systemGray))
                }
                .frame(minWidth: 80)
                
                Button {
                    targetValue += 5
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "F4F4F4"))
                            .frame(width: 56, height: 56)
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                    }
                }
            }
            .padding(.bottom, 64)
            
            // Save Button
            Button {
                isPresented = false
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(hex: "F4F4F4"))
                    .cornerRadius(28)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
    }
}

// MARK: - Habit Category Enum
enum HabitCategory: String, CaseIterable, Identifiable {
    case health = "Health"
    case mindfulness = "Mindfulness"
    case fitness = "Fitness"
    case learning = "Learning"
    case productivity = "Productivity"
    case selfCare = "Self-care"
    case home = "Home"
    case family = "Family & Relationships"
    case finance = "Finance"
    
    var id: String { self.rawValue }
    
    var iconName: String {
        switch self {
        case .health: return "category_health"
        case .mindfulness: return "category_mindfulness"
        case .fitness: return "category_fitness"
        case .learning: return "category_learning"
        case .productivity: return "category_productivity"
        case .selfCare: return "category_selfcare"
        case .home: return "category_home"
        case .family: return "category_family"
        case .finance: return "category_finance"
        }
    }
}

// MARK: - Category Picker View

struct CategoryPickerView: View {
    @Binding var selectedCategory: HabitCategory?
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "E0E0E0"))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Select Category")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 16)
            
            Divider()
                .padding(.bottom, 8)
            
            // List of Categories
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(HabitCategory.allCases) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            HStack(spacing: 16) {
                                // Попытка загрузить картинку, если нет - прямоугольник
                                Image(category.iconName)
                                    .renderingMode(.template) // Если захотите красить иконки
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .foregroundColor(selectedCategory == category ? .black : Color(UIColor.systemGray2))
                                
                                Text(category.rawValue)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(selectedCategory == category ? .black : Color(UIColor.systemGray))
                                
                                Spacer()
                                
                                if selectedCategory == category {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.black)
                                }
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 24)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.bottom, 24)
            }
            .frame(maxHeight: 400) // Ограничиваем высоту скролла
            
            // Save Button
            Button {
                isPresented = false
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(hex: "F4F4F4"))
                    .cornerRadius(28)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
    }
}

enum StreakType: String, CaseIterable, Codable {
    case daily = "Daily"
    case monthly = "Monthly"
    case intervals = "Intervals"
}

struct StreakPickerView: View {
    @Binding var isPresented: Bool
    @Binding var selectedTab: StreakType
    
    // Daily
    let weekDays = ["M", "T", "W", "TH", "F", "S", "S"]
    @Binding var selectedWeekDays: Set<Int>
    
    // Monthly
    let monthDays = Array(1...31)
    @Binding var selectedMonthDays: Set<Int>
    
    // Intervals
    @Binding var intervalDays: Int
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "E0E0E0"))
                .frame(width: 40, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Streak")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 24)
            
            // Picker Tab
            HStack(spacing: 0) {
                ForEach(StreakType.allCases, id: \.self) { tab in
                    Button {
                        withAnimation { selectedTab = tab }
                    } label: {
                        Text(tab.rawValue)
                            .font(.system(size: 14, weight: selectedTab == tab ? .bold : .medium))
                            .foregroundColor(selectedTab == tab ? .black : Color(UIColor.systemGray))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedTab == tab ? Color.white : Color.clear)
                                    .shadow(color: selectedTab == tab ? Color.black.opacity(0.1) : Color.clear, radius: 4, y: 2)
                            )
                    }
                }
            }
            .padding(4)
            .background(Color(hex: "F4F4F4"))
            .cornerRadius(24)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            
            // Content
            if selectedTab == .daily {
                Text("Select the days for your habit.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(UIColor.systemGray))
                    .padding(.bottom, 24)
                
                HStack(spacing: 12) {
                    ForEach(0..<weekDays.count, id: \.self) { index in
                        Button {
                            if selectedWeekDays.contains(index) {
                                selectedWeekDays.remove(index)
                            } else {
                                selectedWeekDays.insert(index)
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(selectedWeekDays.contains(index) ? Color.black : Color.clear)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.black, lineWidth: selectedWeekDays.contains(index) ? 0 : 1)
                                    )
                                    .frame(width: 36, height: 36)
                                Text(weekDays[index])
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(selectedWeekDays.contains(index) ? .white : .black)
                            }
                        }
                    }
                }
                .padding(.bottom, 48)
                
            } else if selectedTab == .monthly {
                Text("Select the days for your habit.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(UIColor.systemGray))
                    .padding(.bottom, 24)
                
                let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 7)
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(monthDays, id: \.self) { day in
                        Button {
                            if selectedMonthDays.contains(day) {
                                selectedMonthDays.remove(day)
                            } else {
                                selectedMonthDays.insert(day)
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(selectedMonthDays.contains(day) ? Color.black : Color.clear)
                                    .overlay(
                                        Circle()
                                            .stroke(Color(hex: "E0E0E0"), lineWidth: selectedMonthDays.contains(day) ? 0 : 1)
                                    )
                                    .frame(width: 36, height: 36)
                                Text("\(day)")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(selectedMonthDays.contains(day) ? .white : .black)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
                
            } else { // intervals
                Text("Select day intervals your habit.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(UIColor.systemGray))
                    .padding(.bottom, 32)
                
                HStack(spacing: 40) {
                    Button {
                        if intervalDays > 1 {
                            intervalDays -= 1
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "F4F4F4"))
                                .frame(width: 56, height: 56)
                            Image(systemName: "minus")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.black)
                        }
                    }
                    
                    VStack(spacing: 4) {
                        Text("\(intervalDays)")
                            .font(.system(size: 56, weight: .bold))
                            .foregroundColor(.black)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        
                        Text("Days")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(UIColor.systemGray))
                    }
                    .frame(minWidth: 80)
                    
                    Button {
                        intervalDays += 1
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "F4F4F4"))
                                .frame(width: 56, height: 56)
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.black)
                        }
                    }
                }
                .padding(.bottom, 48)
            }
            
            // Save Button
            Button {
                isPresented = false
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(hex: "F4F4F4"))
                    .cornerRadius(28)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
    }
}
