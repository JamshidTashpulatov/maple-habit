import SwiftUI

struct StatisticHabitCard: View {
    let habit: HabitModel
    let timeframe: StatisticsTimeframe
    @ObservedObject var viewModel: HabitListViewModel
    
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
            if timeframe == .weekly {
                WeeklyStatView(habit: habit, viewModel: viewModel)
            } else if timeframe == .monthly {
                MonthlyStatView(habit: habit, viewModel: viewModel)
            } else {
                YearlyStatView(habit: habit, viewModel: viewModel)
            }
        }
        .padding(24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 20, y: 10)
    }
}

// MARK: - Placeholder Subviews

struct WeeklyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    
    @State private var weekStartDate: Date = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
    
    var weekDays: [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: weekStartDate) }
    }
    
    var displayedMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: weekStartDate)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(displayedMonth)
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                HStack(spacing: 6) {
                    Button(action: {
                        withAnimation { weekStartDate = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: weekStartDate) ?? weekStartDate }
                    }) { Image("stats-chevronleft") }
                    Button(action: {
                        withAnimation { weekStartDate = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: weekStartDate) ?? weekStartDate }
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
            Divider()
                .padding(.top, 20)
            Text("Habits Stats")
                .font(.system(size: 13, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 9)
        }
    }
}

struct MonthlyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    
    @State private var monthStartDate: Date = {
        let components = Calendar.current.dateComponents([.year, .month], from: Date())
        return Calendar.current.date(from: components) ?? Date()
    }()
    
    var displayedMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: monthStartDate)
    }
    
    var daysInMonth: [Date?] {
        let currentMonth = Calendar.current.component(.month, from: monthStartDate)
        let firstWeekday = Calendar.current.component(.weekday, from: monthStartDate)
        // Adjust depending on whether week starts on Sunday(1) or Monday(2).
        // Let's assume standard Calendar (Sunday=1).
        let offset = firstWeekday - 1
        
        guard let range = Calendar.current.range(of: .day, in: .month, for: monthStartDate) else { return [] }
        
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let date = Calendar.current.date(byAdding: .day, value: day - 1, to: monthStartDate) {
                days.append(date)
            }
        }
        
        // Pad to multiple of 7
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(displayedMonth)
                    .font(.system(size: 14, weight: .bold))
                Spacer()
                HStack(spacing: 12) {
                    Button(action: {
                        withAnimation { monthStartDate = Calendar.current.date(byAdding: .month, value: -1, to: monthStartDate) ?? monthStartDate }
                    }) { Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold)) }
                    Button(action: {
                        withAnimation { monthStartDate = Calendar.current.date(byAdding: .month, value: 1, to: monthStartDate) ?? monthStartDate }
                    }) { Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)) }
                }
                .foregroundColor(.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(UIColor.systemGray6))
                .clipShape(Capsule())
            }
            
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<daysInMonth.count, id: \.self) { index in
                    if let date = daysInMonth[index] {
                        let isCompleted = viewModel.isHabitCompleted(habit, on: date)
                        let isScheduled = viewModel.isHabitScheduled(habit, on: date)
                        let isFuture = Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: Date())
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(isCompleted ? habit.iconColor : (isScheduled && !isFuture ? Color(UIColor.systemGray5) : Color(UIColor.systemGray6).opacity(0.5)))
                                .aspectRatio(1, contentMode: .fit)
                            
                            if isCompleted {
                                Image("leaf") // placeholder
                                    .resizable()
                                    .renderingMode(.template)
                                    .foregroundColor(.white)
                                    .padding(4)
                            }
                        }
                    } else {
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            
            Text("Habits Stats")
                .font(.system(size: 11, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
        }
    }
}

struct YearlyStatView: View {
    let habit: HabitModel
    @ObservedObject var viewModel: HabitListViewModel
    
    @State private var yearDate: Date = {
        let components = Calendar.current.dateComponents([.year], from: Date())
        return Calendar.current.date(from: components) ?? Date()
    }()
    
    var displayedYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: yearDate)
    }
    
    var monthsInYear: [Date] {
        (0..<12).compactMap { Calendar.current.date(byAdding: .month, value: $0, to: yearDate) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(monthsInYear, id: \.self) { monthDate in
                        MiniMonthView(habit: habit, viewModel: viewModel, monthDate: monthDate)
                    }
                }
            }
            
            Divider()
                .padding(.top, 22)
            
            Text("Habits Stats")
                .font(.system(size: 11, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .center)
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
    
    let columns = Array(repeating: GridItem(.fixed(8), spacing: 4), count: 7)
    let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(displayedMonthName)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.black)
            
            HStack(spacing: 4) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.gray)
                        .frame(width: 8)
                }
            }
            
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(0..<daysInMonth.count, id: \.self) { index in
                    if let date = daysInMonth[index] {
                        let isCompleted = viewModel.isHabitCompleted(habit, on: date)
                        let isScheduled = viewModel.isHabitScheduled(habit, on: date)
                        let isFuture = Calendar.current.startOfDay(for: date) > Calendar.current.startOfDay(for: Date())
                        
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(isCompleted ? habit.iconColor : (isScheduled && !isFuture ? Color(UIColor.systemGray5) : Color(UIColor.systemGray6).opacity(0.5)))
                            .frame(width: 8, height: 8)
                    } else {
                        Color.clear.frame(width: 8, height: 8)
                    }
                }
            }
        }
    }
}


#Preview {
    StatisticHabitCard(
        habit: HabitListViewModel.sample.habits[0],
        timeframe: .yearly,
        viewModel: .sample
    )
}
