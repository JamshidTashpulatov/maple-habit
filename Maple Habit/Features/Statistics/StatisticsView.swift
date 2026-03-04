import SwiftUI

struct StatisticsView: View {
    @ObservedObject var viewModel: HabitListViewModel
    
    @State private var selectedTimeframe: StatisticsTimeframe = .monthly
    @State private var globalDate: Date = Date()
    @State private var showDatePicker = false
    
    var pickerButtonTitle: String {
        let formatter = DateFormatter()
        if selectedTimeframe == .yearly {
            formatter.dateFormat = "yyyy"
        } else {
            formatter.dateFormat = "MMMM"
        }
        return formatter.string(from: globalDate)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag Indicator for Sheet
            Capsule()
                .fill(Color.dragIndicatorColor)
                .frame(width: 50, height: 4)
                .padding(.top, 16)
                .padding(.bottom, 24)
            
            Text("Statistics")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 24)
            
            // Custom Segmented Picker
            HStack(spacing: 0) {
                ForEach(StatisticsTimeframe.allCases) { timeframe in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTimeframe = timeframe
                        }
                    }) {
                        Text(timeframe.rawValue)
                            .font(.system(size: 14, weight: selectedTimeframe == timeframe ? .semibold : .medium))
                            .foregroundColor(selectedTimeframe == timeframe ? .black : Color.black.opacity(0.5))
                            .frame(maxWidth: 94)
                            .padding(.vertical, 12)
                            .background(
                                ZStack {
                                    if selectedTimeframe == timeframe {
                                        Capsule()
                                            .fill(Color.white)
                                    }
                                }
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 24)
            
            ScrollView {
                LazyVStack(spacing: 24) {
                    ForEach(viewModel.habits) { habit in
                        StatisticHabitCard(
                            habit: habit,
                            timeframe: selectedTimeframe,
                            viewModel: viewModel,
                            date: $globalDate
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 80) // Add padding so scroll doesn't hide behind button
            }
        }
        .background(Color.grayColor3)
        .overlay(alignment: .bottom) {
            Button(action: {
                showDatePicker = true
            }) {
                HStack(spacing: 6) {
                    Text(pickerButtonTitle)
                        .font(.system(size: 14, weight: .semibold))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
                )
            }
            .padding(.bottom, 32)
        }
        .sheet(isPresented: $showDatePicker) {
            CustomDatePickerSheet(selectedDate: $globalDate)
        }
    }
}

#Preview {
    StatisticsView(viewModel: HabitListViewModel())
}
