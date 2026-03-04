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
                selectedColor.ignoresSafeArea()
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
                selectedColor
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            }
            
            // Rays Background
            GeometryReader { geo in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 3)
                StarburstShape(rays: 24)
                    .fill(Color.white.opacity(0.15))
                    .rotationEffect(.degrees(15))
                    // position center at the top third
            }
            .clipShape(RoundedRectangle(cornerRadius: viewState == .main ? 0 : 40, style: .continuous))
            
            VStack {
                Spacer().frame(height: 60)
                
                // Title Area
                Text("Building habit for")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text3D(text: "\(daysFinished)", depth: 8)
                
                Text("Days")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                // Stats glassmorphic cards
                VStack(spacing: 12) {
                    // Consistency Strength
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "dumbbell.fill")
                            Text("Consistency Strength")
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
                            Capsule().fill(Color.white.opacity(consistencyPercentage > 20 ? 0.3 : 0.1)).frame(height: 24)
                            Capsule().fill(Color.white.opacity(consistencyPercentage > 50 ? 0.3 : 0.1)).frame(height: 24)
                            Capsule().fill(Color.white.opacity(consistencyPercentage > 75 ? 0.3 : 0.1)).frame(height: 24)
                            Capsule().fill(Color.white.opacity(consistencyPercentage >= 90 ? 0.3 : 0.1)).frame(height: 24)
                            Capsule().fill(Color.white.opacity(consistencyPercentage == 100 ? 0.3 : 0.1)).frame(height: 24)
                        }
                    }
                    .padding(24)
                    .background(Color.black.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    
                    // Longest Streaks & Best Month
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "flame.fill")
                                Text("Longest Streaks")
                            }.font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                            
                            Text("\(longestStreak)")
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(24)
                        .background(Color.black.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "calendar")
                                Text("Best month")
                            }.font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                            
                            Text("\(bestMonthDays)")
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(24)
                        .background(Color.black.opacity(0.15))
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
                    Image("color-wheel") // placeholder icon
                        .resizable()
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
        let center = CGPoint(x: rect.midX, y: rect.midY - rect.height / 4) // adjust center up
        let maxRadius = max(rect.width, rect.height) * 1.5
        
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
                path.addArc(center: center, radius: maxRadius, startAngle: .radians(startAngle), endAngle: .radians(endAngle), clockwise: false)
                path.closeSubpath()
            }
        }
        
        return path
    }
}

struct Text3D: View {
    let text: String
    let depth: Int
    
    var body: some View {
        ZStack {
            // Drop shadows / back 3D parts
            ForEach(1...depth, id: \.self) { i in
                Text(text)
                    .font(.system(size: 110, weight: .heavy))
                    .foregroundColor(Color.black.opacity(0.3))
                    .offset(y: CGFloat(i * 2))
            }
            
            // Front text
            Text(text)
                .font(.system(size: 110, weight: .heavy))
                .foregroundColor(Color(hex: "346E1D")) // dark shade placeholder
                .overlay(
                    Text(text)
                        .font(.system(size: 110, weight: .heavy))
                        .foregroundColor(Color(hex: "448529")) // top light shade
                        .offset(y: -4)
                )
        }
    }
}

#Preview {
    HabitStatsShareView(habit: HabitListViewModel.sample.habits[0], viewModel: HabitListViewModel.sample)
}
