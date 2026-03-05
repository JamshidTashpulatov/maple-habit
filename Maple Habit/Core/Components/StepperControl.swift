import SwiftUI

struct StepperControl: View {
    @Binding var value: Int
    var step: Int = 5
    var unit: String = ""
    var minValue: Int = 1
    
    var body: some View {
        HStack(spacing: 40) {
            Button {
                if value > minValue {
                    value = max(minValue, value - step)
                }
            } label: {
                CircleIconButton(
                    systemIcon: "minus",
                    bgColor: .settingsRowColor,
                    iconColor: .black,
                    size: 56
                )
            }
            
            VStack(spacing: 4) {
                Text("\(value)")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(UIColor.systemGray))
                }
            }
            .frame(minWidth: 80)
            
            Button {
                value += step
            } label: {
                CircleIconButton(
                    systemIcon: "plus",
                    bgColor: .settingsRowColor,
                    iconColor: .black,
                    size: 56
                )
            }
        }
    }
}
