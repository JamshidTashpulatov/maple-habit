import SwiftUI

struct StatisticHabitCard: View {
    let habit: HabitModel
    let timeframe: StatisticsTimeframe
    @ObservedObject var viewModel: HabitListViewModel
    @Binding var date: Date
    
    @State private var showShareView = false
    
    var daysFinished: Int {
        viewModel.totalCompletedDays(for: habit)
    }
    
    var completionPercentage: Int {
        viewModel.completionPercentage(for: habit)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header
            HStack(spacing: 7) {
                // Icon
                ZStack {
                    Image(habit.iconName)
                        .renderingMode(.template)
                        .foregroundStyle(habit.iconColor)
                        .frame(width: 28, height: 28)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    if !habit.subtitle.isEmpty {
                        Text(habit.subtitle)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.secondaryGrayColor.opacity(0.3))
                    }
                }
                Spacer()
            }
            
            // Stats
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(daysFinished)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.black)
                        Text("days")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black)
                    }
                    Text("Finished")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black.opacity(0.5))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(completionPercentage)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.black)
                        Text("%")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.black)
                    }
                    Text("Completed")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black.opacity(0.5))
                }
            }
            
            Divider()
                .padding(.vertical, 4)
            
            // Timeframe specific views
            switch timeframe {
            case .weekly:
                WeeklyStatView(habit: habit, viewModel: viewModel, date: $date, showShareView: $showShareView)
            case .monthly:
                MonthlyStatView(habit: habit, viewModel: viewModel, date: $date, showShareView: $showShareView)
            case .yearly:
                YearlyStatView(habit: habit, viewModel: viewModel, date: $date, showShareView: $showShareView)
            }
        }
        .padding(24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 20, y: 10)
        .fullScreenCover(isPresented: $showShareView) {
            HabitStatsShareView(habit: habit, viewModel: viewModel)
        }
    }
}

// MARK: - Placeholder Subviews

struct WeeklyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    @Binding var date: Date
    @Binding var showShareView: Bool
    
    var weekDays: [Date] {
        let currentWeekStart = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) ?? date
        return (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: currentWeekStart) }
    }
    
    var displayedMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(displayedMonth)
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                HStack(spacing: 6) {
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: date) ?? date }
                    }) { Image("stats-chevronleft") }
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: date) ?? date }
                    }) { Image("stats-chevronright") }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
            
            HStack(spacing: 8) {
                ForEach(weekDays, id: \.self) { date in
                    let isCompleted = viewModel.isHabitCompleted(habit, on: date)
                    ZStack {
                        Circle()
                            .fill(isCompleted ? habit.iconColor : Color.circleGrayColor)
                            .frame(maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fit)
                        
                        // the leaf icon if completed
                        if isCompleted {
                            Image("leaf") // Use exact image name if available, or just a generic icon
                                .resizable()
                                .renderingMode(.template)
                                .foregroundColor(.white)
                                .frame(width: 14, height: 14)
                        }
                    }
                }
            }
            ZStack {
                Divider()
            }
            .padding(.top, 16)
            
            Button(action: {
                showShareView = true
            }) {
                Text("Habits Stats")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.top, 9)
        }
    }
}

struct MonthlyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    @Binding var date: Date
    @Binding var showShareView: Bool
    
    var displayedMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    
    var daysInMonth: [Date?] {
        let currentMonthStart = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: date)) ?? date
        let firstWeekday = Calendar.current.component(.weekday, from: currentMonthStart)
        // Adjust depending on whether week starts on Sunday(1) or Monday(2).
        // Let's assume standard Calendar (Sunday=1).
        let offset = firstWeekday - 1
        
        guard let range = Calendar.current.range(of: .day, in: .month, for: currentMonthStart) else { return [] }
        
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let d = Calendar.current.date(byAdding: .day, value: day - 1, to: currentMonthStart) {
                days.append(d)
            }
        }
        
        // Pad to multiple of 7
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 11), count: 7)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(displayedMonth)
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                HStack(spacing: 6) {
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .month, value: -1, to: date) ?? date }
                    }) { Image("stats-chevronleft") }
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .month, value: 1, to: date) ?? date }
                    }) { Image("stats-chevronright") }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
            
            LazyVGrid(columns: columns, spacing: 11) {
                ForEach(0..<daysInMonth.count, id: \.self) { index in
                    if let date = daysInMonth[index] {
                        let isCompleted = viewModel.isHabitCompleted(habit, on: date)
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(isCompleted ? habit.iconColor : Color.circleGrayColor)
                                .frame(width: 22, height: 22)
                            
                            if isCompleted {
                                Image("leaf") // placeholder
                                    .resizable()
                                    .renderingMode(.template)
                                    .foregroundColor(.white)
                                    .padding(4)
                                    .frame(width: 18, height: 18)
                            }
                        }
                    } else {
                        Color.clear
                            .frame(width: 22, height: 22)
                    }
                }
            }
            Divider()
                .padding(.top, 24)
            
            Button(action: {
                showShareView = true
            }) {
                Text("Habits Stats")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.top, 9)
        }
    }
}

struct YearlyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    @Binding var date: Date
    @Binding var showShareView: Bool
    
    var displayedYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: date)
    }
    
    var monthsInYear: [Date] {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: date)) ?? date
        return (0..<12).compactMap { Calendar.current.date(byAdding: .month, value: $0, to: startOfYear) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(displayedYear)
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                HStack(spacing: 6) {
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .year, value: -1, to: date) ?? date }
                    }) { Image("stats-chevronleft") }
                    Button(action: {
                        withAnimation { date = Calendar.current.date(byAdding: .year, value: 1, to: date) ?? date }
                    }) { Image("stats-chevronright") }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(monthsInYear, id: \.self) { monthDate in
                        MiniMonthView(habit: habit, viewModel: viewModel, monthDate: monthDate)
                    }
                }
            }
            
            Divider()
                .padding(.top, 22)
            
            Button(action: {
                showShareView = true
            }) {
                Text("Habits Stats")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.top, 9)
        }
    }
}

struct MiniMonthView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    let monthDate: Date
    
    var displayedMonthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: monthDate)
    }
    
    var daysInMonth: [Date?] {
        let firstWeekday = Calendar.current.component(.weekday, from: monthDate)
        let offset = firstWeekday - 1
        guard let range = Calendar.current.range(of: .day, in: .month, for: monthDate) else { return [] }
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let date = Calendar.current.date(byAdding: .day, value: day - 1, to: monthDate) {
                days.append(date)
            }
        }
        while days.count % 7 != 0 { days.append(nil) }
        return days
    }
    
    let columns = Array(repeating: GridItem(.fixed(14), spacing: 6), count: 7)
    let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(displayedMonthName)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.black)
            
            HStack(spacing: 6) {
                ForEach(0..<weekdays.count, id: \.self) { index in
                    Text(weekdays[index])
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.gray)
                        .frame(width: 14)
                }
            }
            
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(0..<daysInMonth.count, id: \.self) { index in
                    if let date = daysInMonth[index] {
                        let isCompleted = viewModel.isHabitCompleted(habit, on: date)
                        
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(isCompleted ? habit.iconColor : Color.circleGrayColor)
                            .frame(width: 14, height: 14)
                    } else {
                        Color.clear.frame(width: 14, height: 14)
                    }
                }
            }
        }
    }
}



// MARK: - Custom Date Picker Sheet
struct CustomDatePickerSheet: View {
    @Binding var selectedDate: Date
    @Environment(\.dismiss) var dismiss
    
    @State private var currentMonth: Date
    
    init(selectedDate: Binding<Date>) {
        self._selectedDate = selectedDate
        let comps = Calendar.current.dateComponents([.year, .month], from: selectedDate.wrappedValue)
        self._currentMonth = State(initialValue: Calendar.current.date(from: comps) ?? selectedDate.wrappedValue)
    }
    
    var displayedMonthYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    var daysInMonth: [Date?] {
        var cal = Calendar.current
        cal.firstWeekday = 2 // Monday
        let weekday = cal.component(.weekday, from: currentMonth)
        let offset = (weekday + 5) % 7
        
        guard let range = cal.range(of: .day, in: .month, for: currentMonth) else { return [] }
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let date = cal.date(byAdding: .day, value: day - 1, to: currentMonth) {
                days.append(date)
            }
        }
        while days.count % 7 != 0 { days.append(nil) }
        return days
    }
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    let weekdays = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
    
    var body: some View {
        VStack(spacing: 24) {
            Capsule()
                .fill(Color.dragIndicatorColor)
                .frame(width: 40, height: 4)
                .padding(.top, 16)
            
            HStack {
                Button(action: {
                    withAnimation { currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth }
                }) {
                    ZStack {
                        Circle().strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                            .frame(width: 32, height: 32)
                        Image(systemName: "chevron.left").font(.system(size: 14)).foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Text(displayedMonthYear)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button(action: {
                    withAnimation { currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth }
                }) {
                    ZStack {
                        Circle().strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                            .frame(width: 32, height: 32)
                        Image(systemName: "chevron.right").font(.system(size: 14)).foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 24)
            
            VStack(spacing: 16) {
                HStack {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(0..<daysInMonth.count, id: \.self) { index in
                        if let date = daysInMonth[index] {
                            let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                                .foregroundColor(isSelected ? .white : .black)
                                .frame(width: 36, height: 36)
                                .background(
                                    Circle().fill(isSelected ? Color.black : Color.clear)
                                )
                                .onTapGesture {
                                    selectedDate = date
                                    dismiss()
                                }
                        } else {
                            Color.clear.frame(width: 36, height: 36)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
        .background(Color.white)
        .presentationDetents([.height(440)])
    }
}

#Preview {
    StatisticHabitCard(
        habit: HabitListViewModel.sample.habits[0],
        timeframe: .weekly,
        viewModel: .sample,
        date: .constant(Date())
    )
}
