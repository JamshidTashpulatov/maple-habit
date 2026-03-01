import SwiftUI

struct AddHabitView: View {
    @Binding var isPresented: Bool
    let onSave: (HabitModel) -> Void

    @State private var title: String = ""
    @State private var subtitle: String = ""
    @State private var selectedIcon: String = "moon.fill"
    @State private var selectedColor: Color = Color(hex: "4FB3E8")
    @FocusState private var isTitleFocused: Bool

    private let iconPresets = [
        "moon.fill", "leaf.fill", "heart.fill", "bolt.fill",
        "flame.fill", "star.fill", "book.fill", "music.note",
        "figure.walk", "dumbbell.fill", "drop.fill", "pencil"
    ]

    private let colorPresets: [Color] = [
        Color(hex: "4FB3E8"), // голубой
        Color(hex: "000000"), // чёрный
        Color(hex: "EC6353"), // красный
        Color(hex: "4A90E2"), // синий
        Color(hex: "8DC63F"), // зелёный
        Color(hex: "FF69B4"), // розовый
        Color(hex: "FF9500"), // оранжевый
        Color(hex: "AF52DE"), // фиолетовый
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Drag indicator
            Capsule()
                .fill(Color(UIColor.systemGray4))
                .frame(width: 36, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 20)

            // Заголовок с кнопками X и ✓
            ZStack {
                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(UIColor.systemGray5))
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.primary)
                        }
                    }
                    Spacer()
                    Button {
                        saveHabit()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(UIColor.systemGray5))
                                .frame(width: 36, height: 36)
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.primary)
                        }
                    }
                    .disabled(title.isEmpty)
                    .opacity(title.isEmpty ? 0.4 : 1)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)

            // Иконка привычки
            ZStack {
                Circle()
                    .fill(selectedColor)
                    .frame(width: 90, height: 90)
                Image(systemName: selectedIcon)
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(.white)

                // Кнопка редактирования иконки
                Circle()
                    .fill(Color(UIColor.systemGray5))
                    .frame(width: 26, height: 26)
                    .overlay {
                        Image(systemName: "pencil")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.primary)
                    }
                    .offset(x: 32, y: 32)
            }
            .padding(.bottom, 20)

            // Поле ввода названия
            TextField("Enter a new habit", text: $title)
                .font(.system(size: 20, weight: .medium))
                .multilineTextAlignment(.center)
                .focused($isTitleFocused)
                .padding(.horizontal, 24)
                .padding(.bottom, 6)

            // Поле ввода описания
            TextField("Description (optional)", text: $subtitle)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)

            // Выбор цвета
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(colorPresets.indices, id: \.self) { i in
                        let color = colorPresets[i]
                        Circle()
                            .fill(color)
                            .frame(width: 38, height: 38)
                            .overlay {
                                if selectedColor == color {
                                    Circle()
                                        .strokeBorder(Color.primary, lineWidth: 2.5)
                                        .padding(3)
                                }
                            }
                            .onTapGesture { selectedColor = color }
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 20)

            // Выбор иконки
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(iconPresets, id: \.self) { icon in
                        ZStack {
                            Circle()
                                .fill(selectedIcon == icon
                                    ? selectedColor
                                    : Color(UIColor.systemGray5))
                                .frame(width: 48, height: 48)
                            Image(systemName: icon)
                                .font(.system(size: 20))
                                .foregroundStyle(selectedIcon == icon ? .white : .primary)
                        }
                        .onTapGesture { selectedIcon = icon }
                    }
                }
                .padding(.horizontal, 24)
            }

            Spacer(minLength: 32)
        }
        .background(Color.white)
        .onAppear { isTitleFocused = true }
    }

    // MARK: - Save

    private func saveHabit() {
        guard !title.isEmpty else { return }
        let habit = HabitModel(
            title: title,
            subtitle: subtitle.isEmpty ? "" : subtitle,
            iconName: selectedIcon,
            iconColor: selectedColor
        )
        onSave(habit)
        isPresented = false
    }
}

// MARK: - Preview

#Preview {
    AddHabitView(isPresented: .constant(true), onSave: { _ in })
}
