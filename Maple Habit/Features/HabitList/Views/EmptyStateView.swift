import SwiftUI

struct EmptyStateView: View {
    var onAddHabit: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Icon
            ZStack {
               Image("emptyviewicon")
            }
            .padding(.top, 20)
            
            // Text Group
            VStack(spacing: 8) {
                Text("Your habit journey\nstarts here")
                    .font(.system(size: 24, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                
                Text("Add your first habit and begin\nbuilding streaks.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.secondaryTextColor.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 6)
            
            // Button
            Button(action: onAddHabit) {
                Text("Add a habit")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 55)
                    .background(Color.addHabitButtonBGColor)
                    .cornerRadius(41)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - Preview
#Preview {
    EmptyStateView(onAddHabit: {})
        .background(Color.white)
}
