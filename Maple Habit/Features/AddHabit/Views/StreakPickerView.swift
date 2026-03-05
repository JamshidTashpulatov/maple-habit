import SwiftUI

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
            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 12)
            
            Text("Streak")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 24)
            
            SegmentedPicker(
                options: StreakType.allCases,
                selected: $selectedTab,
                label: { $0.rawValue }
            )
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
                                            .stroke(Color.dividerGrayColor, lineWidth: selectedMonthDays.contains(day) ? 0 : 1)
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
                
                StepperControl(
                    value: $intervalDays,
                    step: 1,
                    unit: "Days",
                    minValue: 1
                )
                .padding(.bottom, 48)
            }
            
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
