import SwiftUI

/// Stat item (value + title with optional icons) used in HabitDetailView
struct StatItemView: View {
    let value: Int
    let title: String
    let iconLeft: String?
    let iconRight: String?
    
    var body: some View {
        VStack(spacing: 3) {
            HStack(spacing: 2) {
                if let icon = iconLeft {
                    Image(icon)
                }
                
                Text("\(value)")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.black)
                
                if let icon = iconRight {
                    Image(icon)
                }
            }
            
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(UIColor.systemGray))
        }
    }
}
