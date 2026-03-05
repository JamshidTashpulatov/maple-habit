import SwiftUI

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
