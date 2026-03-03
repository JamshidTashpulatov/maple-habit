import SwiftUI

struct StatisticsView: View {
    @ObservedObject var viewModel: HabitListViewModel
    
    @State private var selectedTimeframe: StatisticsTimeframe = .monthly
    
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
                            .font(.system(size: 14, weight: selectedTimeframe == timeframe ? .bold : .regular))
                            .foregroundColor(selectedTimeframe == timeframe ? .black : .gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                GeometryReader { geo in
                                    if selectedTimeframe == timeframe {
                                        Capsule()
                                            .fill(Color.white)
                                            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
                                    }
                                }
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color(UIColor.systemGray6))
            .clipShape(Capsule())
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            
            ScrollView {
                LazyVStack(spacing: 24) {
                    ForEach(viewModel.habits) { habit in
                        StatisticHabitCard(
                            habit: habit,
                            timeframe: selectedTimeframe,
                            viewModel: viewModel
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .background(Color.white)
    }
}

#Preview {
    StatisticsView(viewModel: HabitListViewModel())
}
