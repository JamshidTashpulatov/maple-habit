import SwiftUI

enum HabitStatsViewState {
    case main
    case customize
    case share
}

struct HabitStatsShareView: View {
    let habit: HabitModel
    let viewModel: HabitListViewModel
    
    @Environment(\.dismiss) var dismiss
    
    @State private var viewState: HabitStatsViewState = .main
    @State private var selectedColor: Color
    
    init(habit: HabitModel, viewModel: HabitListViewModel) {
        self.habit = habit
        self.viewModel = viewModel
        self._selectedColor = State(initialValue: habit.iconColor)
    }
    
    // Example computed stats
    var daysFinished: Int {
        viewModel.totalCompletedDays(for: habit)
    }
    var consistencyPercentage: Int {
        viewModel.completionPercentage(for: habit) // approximate
    }
    var longestStreak: Int {
        daysFinished // placeholder since no streak logic exists yet
    }
    var bestMonthDays: Int {
        // Just placeholder for now
        daysFinished
    }
    
    var body: some View {
        ZStack {
            // Background
            if viewState == .main {
                LinearGradient(colors: [selectedColor.opacity(0.8), selectedColor, selectedColor, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            } else {
                Color.white.ignoresSafeArea()
            }
            
            VStack {
                // Top nav for customize/share
                if viewState != .main {
                    topNavigationBar
                }
                
                Spacer()
                
                // The Main Card Content
                mainCard
                    .scaleEffect(viewState == .main ? 1.0 : 0.8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewState)
                
                Spacer()
                
                // Bottom Controls
                bottomControls
            }
            
            // Close button for main view
            if viewState == .main {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }
                    }
                    .padding(24)
                    Spacer()
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewState)
    }
    
    // MARK: - Subviews
    
    private var topNavigationBar: some View {
        HStack {
            Button(action: {
                viewState = .main
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)
                    .padding(12)
                    .background(Color.gray.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(viewState == .customize ? "Customize color" : "Share")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
            
            Spacer()
            
            Button(action: {
                viewState = .main // or save color
            }) {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.gray)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
    
    // The main green component that scales down
    private var mainCard: some View {
        ZStack {
            // Card background (used when scaled down, to cut off rays)
            if viewState != .main {
                LinearGradient(colors: [selectedColor.opacity(0.8), selectedColor, selectedColor, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            }
            
            // Rays Background
            GeometryReader { geo in
                let size = max(geo.size.width, geo.size.height) * 2
                let centerY = geo.size.height * 0.4
                StarburstShape(rays: 28)
                    .fill(Color.white.opacity(0.12))
                    .frame(width: size, height: size)
                    .position(x: geo.size.width / 2, y: centerY)
            }
            .clipShape(RoundedRectangle(cornerRadius: viewState == .main ? 0 : 40, style: .continuous))
            
            VStack {
                Spacer()
                
                // Title Area
                VStack(spacing: 0) {
                    Text("Building habit for")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text3D(text: "\(daysFinished)", color: selectedColor, depth: 8)
                        .padding(.vertical, 0)
                    
                    Text("Days")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .offset(y: -12)
                }
                
                Spacer()
                
                // Stats glassmorphic cards
                VStack(spacing: 12) {
                    // Consistency Strength
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "dumbbell.fill")
                            Text("Consistency strength")
                            Spacer()
                            Text("Weak") // Or derived from percentage
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text("\(consistencyPercentage)")
                                .font(.system(size: 32, weight: .heavy))
                            Text("%")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        
                        // Fake progress bar segments
                        HStack(spacing: 8) {
                            ForEach(0..<5) { i in
                                Capsule()
                                    .fill(Color.white.opacity(consistencyPercentage > (i * 20) ? 0.4 : 0.1))
                                    .frame(height: 16)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.black.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    
                    // Longest Streaks & Best Month
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "flame.fill").font(.system(size: 13))
                                Text("Longest streaks")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            
                            Text("\(longestStreak)")
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color.black.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Image(systemName: "calendar").font(.system(size: 13))
                                Text("Best month")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            
                            Text("\(bestMonthDays)")
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color.black.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, viewState == .main ? 100 : 24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: viewState == .main ? .infinity : 600)
    }
    
    @ViewBuilder
    private var bottomControls: some View {
        if viewState == .main {
            HStack(spacing: 16) {
                Button(action: {
                    viewState = .share
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(selectedColor.opacity(0.8))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .clipShape(Capsule())
                }
                
                Button(action: {
                    viewState = .customize
                }) {
                    HStack {
                        Image(systemName: "paintpalette.fill")
                        Text("Customize")
                    }
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else if viewState == .customize {
            // Color picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    Circle()
                        .fill(AngularGradient(gradient: Gradient(colors: [.red, .yellow, .green, .blue, .purple, .red]), center: .center))
                        .frame(width: 40, height: 40)
                    
                    let colors: [Color] = [.green, .black, .red, .blue, .green.opacity(0.7), .pink]
                    ForEach(colors, id: \.self) { color in
                        Circle()
                            .fill(color)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle().stroke(Color.black.opacity(0.1), lineWidth: selectedColor == color ? 3 : 0)
                            )
                            .onTapGesture {
                                withAnimation { selectedColor = color }
                            }
                    }
                }
                .padding(.horizontal, 24)
            }
            .frame(height: 80)
            .padding(.bottom, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else if viewState == .share {
            // Share icons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 24) {
                    let shareOptions = [
                        ("Download", "arrow.down.circle.fill", Color.green),
                        ("Copy Link", "link.circle.fill", Color.gray),
                        ("Instagram", "camera.circle.fill", Color.purple),
                        ("Tiktok", "music.note", Color.black),
                        ("Telegram", "paperplane.circle.fill", Color.blue),
                        ("Whatsapp", "phone.circle.fill", Color.green)
                    ]
                    
                    ForEach(shareOptions, id: \.0) { option in
                        VStack(spacing: 8) {
                            Image(systemName: option.1)
                                .resizable()
                                .frame(width: 50, height: 50)
                                .foregroundColor(option.2)
                            Text(option.0)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.black)
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
            .frame(height: 100)
            .padding(.bottom, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

// MARK: - Supporting Views

struct StarburstShape: Shape {
    var rays: Int
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius = max(rect.width, rect.height)
        
        let angleStep = .pi * 2.0 / Double(rays)
        
        for i in 0..<rays {
            if i % 2 == 0 {
                let startAngle = angleStep * Double(i)
                let endAngle = angleStep * Double(i + 1)
                
                path.move(to: center)
                path.addLine(to: CGPoint(
                    x: center.x + CGFloat(cos(startAngle)) * maxRadius,
                    y: center.y + CGFloat(sin(startAngle)) * maxRadius
                ))
                path.addLine(to: CGPoint(
                    x: center.x + CGFloat(cos(endAngle)) * maxRadius,
                    y: center.y + CGFloat(sin(endAngle)) * maxRadius
                ))
                path.closeSubpath()
            }
        }
        
        return path
    }
}

struct Text3D: View {
    let text: String
    let color: Color
    let depth: Int
    
    var body: some View {
        ZStack {
            // Drop shadows / back 3D parts
            ForEach(1...depth, id: \.self) { i in
                Text(text)
                    .font(.system(size: 110, weight: .heavy))
                    .foregroundColor(color)
                    .brightness(-0.3)
                    .offset(y: CGFloat(i * 2))
            }
            
            // Front text
            Text(text)
                .font(.system(size: 110, weight: .heavy))
                .foregroundColor(color)
                .brightness(-0.1)
                .overlay(
                    Text(text)
                        .font(.system(size: 110, weight: .heavy))
                        .foregroundColor(color)
                        .brightness(0.1)
                        .offset(y: -3)
                        .mask(Text(text).font(.system(size: 110, weight: .heavy)))
                )
        }
    }
}

#Preview {
    HabitStatsShareView(habit: HabitListViewModel.sample.habits[0], viewModel: HabitListViewModel.sample)
}
