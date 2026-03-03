import SwiftUI

struct HabitDetailView: View {
    let habit: HabitModel
    @Binding var isPresented: Bool
    var onEdit: (() -> Void)? = nil
    var dayStatus: ((Date) -> DayStatus)? = nil
    var isHabitCompleted: ((Date) -> Bool)? = nil
    
    @State private var showCalendarSheet = false
    
    // Статистика (для примера используем случайные/хардкодные данные,
    // так как в модели пока нет реальной истории)
    let currentStreak: Int = 1
    let bestStreak: Int = 0
    let ongoingStreak: Int = 0
    let totalLogs: Int = 0
    
    // Вычисляем последние 7 дней (включая сегодня)
    private var last7Days: [Date] {
        let today = Calendar.current.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: today)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Псевдо-Drag indicator не нужен для попапа по центру
            
            // Заголовок и кнопка Edit
            HStack {
                Text(habit.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button {
                    onEdit?()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.grayButtonColor)
                            .frame(width: 35, height: 35)
                        Image("pencil")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundColor(Color.grayiconColor)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
            
            // Пятиугольник Streak (Badge)
            ZStack {
                // Placeholder для картинки
                Image("habit-streak-badge")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 170, height: 170)
                
                VStack(spacing: 9) {
                    Text("\(currentStreak)")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(currentStreak > 0 ? Color(hex: "5A8622") : Color(UIColor.systemGray3))
                        
                    
                    Text("JAN")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(currentStreak > 0 ? Color(hex: "5A8622") : Color(UIColor.systemGray3))
                        
                }
                .padding(.top, 20)
            }
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            .zIndex(1)
            
            // Серый блок с неделей
            VStack(spacing: 0) {
                Text("Habit Streak")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 70)
                    .padding(.bottom, 22)
                
                // Неделя кругляшков
                HStack(spacing: 12) {
                    ForEach(last7Days, id: \.self) { date in
                        let dayNum = Calendar.current.component(.day, from: date)
                        let isDone = isHabitCompleted?(date) ?? false
                        let isFuture = date > Calendar.current.startOfDay(for: Date())
                        let isBeforeCreation = date < Calendar.current.startOfDay(for: habit.createdAt)
                        let isMissed = !isDone && !isFuture && !isBeforeCreation
                        
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(isDone ? Color(hex: "B8EC4B") : Color.grayCircleColor)
                                    .frame(width: 32, height: 32)
                                
                                if isDone {
                                    Image("todayCircle")
                                        .resizable()
                                        .frame(width: 32, height: 32)
                                } else if isMissed {
                                    Image("xmark")
                                        .resizable()
                                        .renderingMode(.template)
                                        .frame(width: 11, height: 11)
                                        .foregroundStyle(Color.grayxmarkColor)
                                }
                            }
                            
                            Text("\(dayNum)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.grayColor)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                
                Line()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .frame(height: 1)
                    .foregroundColor(Color.grayDeviderColor)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                
                Button {
                    showCalendarSheet = true
                } label: {
                    Text("See all streaks")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.grayTitleColor)
                }
                .padding(.bottom, 20)
            }
            .background(Color.grayColor2)
            .cornerRadius(24)
            .padding(.horizontal, 24)
            .padding(.top, -65)
            .padding(.bottom, 32)
            
            // Статистика (Best, Ongoing, Total)
            HStack {
                Spacer()
                StatItemView(value: bestStreak, title: "Best", iconLeft: "detail-laurel-left", iconRight: "detail-laurel-right")
                Spacer()
                StatItemView(value: ongoingStreak, title: "Ongoing", iconLeft: nil, iconRight: "detail-fire")
                Spacer()
                StatItemView(value: totalLogs, title: "Total", iconLeft: nil, iconRight: "detail-moon")
                Spacer()
            }
            .padding(.bottom, 40)
            
            // Buttons
            HStack(spacing: 16) {
                Button {
                    isPresented = false
                } label: {
                    Text("Complete")
                        .font(.system(size: 18, weight: .bold))
                        .kerning(-0.23)
                        .foregroundColor(Color.primaryButtonTitleColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.primaryButtonColor)
                        .cornerRadius(28)
                }
                
                Button {
                    isPresented = false
                } label: {
                    Text("Fail")
                        .font(.system(size: 18, weight: .bold))
                        .kerning(-0.23)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.primaryButtonTitleColor2)
                        .cornerRadius(28)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .sheet(isPresented: $showCalendarSheet) {
            HabitCalendarSheetView(
                habit: habit,
                currentStreak: currentStreak,
                dayStatus: { date in
                    let isDone = isHabitCompleted?(date) ?? false
                    if isDone { return .completed }
                    let today = Calendar.current.startOfDay(for: Date())
                    let target = Calendar.current.startOfDay(for: date)
                    let created = Calendar.current.startOfDay(for: habit.createdAt)
                    
                    if target > today { return .none }
                    if target < created { return .none }
                    return .missed
                }
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, -28)
    }
        
}
    

// Вспомогательная фигура - Пятиугольник
struct RoundedPolygonShape: Shape {
    var sides: Int
    var cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Защита от меньше чем 3 углов
        let validSides = max(3, sides)
        
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        // Радиус полигона, с учетом отступа под закругления, чтобы фигура не резалась
        let radius = min(rect.width, rect.height) / 2
        let angle = (Double.pi * 2) / Double(validSides)
        
        // Начальный угол -90 градусов (Пи / 2), чтобы угол был ровно сверху
        let offset = Double.pi / 2
        
        // Находим все острые вершины
        var vertices: [CGPoint] = []
        for i in 0..<validSides {
            let currentAngle = Double(i) * angle - offset
            let x = center.x + radius * CGFloat(cos(currentAngle))
            let y = center.y + radius * CGFloat(sin(currentAngle))
            vertices.append(CGPoint(x: x, y: y))
        }

        // Рисуем скругленные углы, проходя по вершинам
        for i in 0..<vertices.count {
            let current = vertices[i]
            let previous = vertices[(i - 1 + vertices.count) % vertices.count]
            let next = vertices[(i + 1) % vertices.count]
            
            // Вектора от текущей вершины к соседям
            let v1 = CGPoint(x: previous.x - current.x, y: previous.y - current.y)
            let v2 = CGPoint(x: next.x - current.x, y: next.y - current.y)
            
            // Длины векторов
            let len1 = sqrt(v1.x * v1.x + v1.y * v1.y)
            let len2 = sqrt(v2.x * v2.x + v2.y * v2.y)
            
            // Нормализация векторов
            let norm1 = CGPoint(x: v1.x / len1, y: v1.y / len1)
            let norm2 = CGPoint(x: v2.x / len2, y: v2.y / len2)
            
            // Защита от слишком больших радиусов угла (чтобы не было перехлестов)
            let maxRadius = min(len1, len2) / 2
            let safeRadius = min(cornerRadius, maxRadius)
            
            // Точки начала и конца закругления (отступаем safeRadius от вершины по вектору)
            let startRounded = CGPoint(x: current.x + norm1.x * safeRadius, y: current.y + norm1.y * safeRadius)
            let endRounded = CGPoint(x: current.x + norm2.x * safeRadius, y: current.y + norm2.y * safeRadius)
            
            if i == 0 {
                path.move(to: startRounded)
            } else {
                path.addLine(to: startRounded)
            }
            
            // Рисуем дугу закругления (quadratic bezier для простоты, т.к. контрольная точка это и есть наша вершина)
            path.addQuadCurve(to: endRounded, control: current)
        }
        
        path.closeSubpath()
        return path
    }
}

struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: 0))
        return path
    }
}


// Элемент статистики (Best / Ongoing / Total)
struct StatItemView: View {
    let value: Int
    let title: String
    let iconLeft: String?
    let iconRight: String?
    
    var body: some View {
        VStack(spacing: 3) {
            HStack(spacing: 2) {
                if let icon = iconLeft {
                    Image(icon) // Заменить на кастомные, если надо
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

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        HabitDetailView(habit: HabitModel(title: "Sleep", subtitle: "", iconName: "moon", iconColor: .blue), isPresented: .constant(true))
    }
}
