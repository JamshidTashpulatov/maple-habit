import SwiftUI

struct DailyTargetPickerView: View {
    @Binding var targetValue: Int
    let measurement: HabitMeasurement
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Daily target")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 48)
            
            StepperControl(
                value: $targetValue,
                step: 5,
                unit: measurement.toHabitType.unit.capitalized(with: nil),
                minValue: 5
            )
            .padding(.bottom, 64)
            
            FullWidthButton(title: "Save") {
                isPresented = false
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
    }
}
