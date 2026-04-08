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

            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 24)

            Text("Statistics")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 24)

            SegmentedPicker(
                options: StatisticsTimeframe.allCases,
                selected: $selectedTimeframe,
                label: { $0.rawValue }
            )
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 24)

            ZStack(alignment: .top) {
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
                    .padding(.top, 6) // avoids top-edge clipping under the header
                    .padding(.horizontal, 24)
                    .padding(.bottom, 80)
                }
                .scrollClipDisabledIfAvailable()

                TopEdgeProgressiveBlur()
                    .frame(height: 64)
                    .allowsHitTesting(false)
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
                        .font(.system(size: 14, weight: .semibold))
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

private struct TopEdgeProgressiveBlur: View {
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .black, location: 0.0),
                        .init(color: .black.opacity(0.85), location: 0.35),
                        .init(color: .black.opacity(0.25), location: 0.75),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .opacity(0.95)
    }
}

private extension View {
    @ViewBuilder
    func scrollClipDisabledIfAvailable() -> some View {
        if #available(iOS 17.0, *) {
            self.scrollClipDisabled()
        } else {
            self
        }
    }
}

#Preview {
    StatisticsView(viewModel: HabitListViewModel())
}
