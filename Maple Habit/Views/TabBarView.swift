import SwiftUI

/// Нижняя панель таббара: статистика, настройки, AI и кнопка "+"
struct TabBarView: View {
    var onAddHabit: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .center) {
            // Левая группа иконок
            HStack(spacing: 18) {
                tabButton(icon: "chart", label: "Stats")
                tabButton(icon: "settings", label: "Settings")
                tabButton(icon: "ai", label: "AI")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(UIColor.systemGray6))
            .clipShape(Capsule())

            Spacer()

            // Кнопка "+"
            Button {
                onAddHabit?()
            } label: {
                ZStack {
                    Rectangle()
                        .fill(Color.plusButtonColor)
                        .frame(width: 85, height: 46)
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                        .cornerRadius(37.15)

                    Image("plus")
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Helpers

    @ViewBuilder
    private func tabButton(icon: String, label: String) -> some View {
        Button {
            // TODO: navigation
        } label: {
            Image(icon)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    TabBarView()
        .background(Color.white)
}
