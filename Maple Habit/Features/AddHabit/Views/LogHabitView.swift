import SwiftUI

struct LogHabitView: View {
    @Binding var isPresented: Bool
    let habitColor: Color
    var onComplete: () -> Void
    
    @State private var pressProgress: CGFloat = 0.0
    @State private var currentSecond: Int = 0
    @State private var isCompleted = false
    @State private var isPressing = false
    @State private var secondTimer: Timer? = nil
    @State private var completionTask: DispatchWorkItem? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Header with Close button
            HStack {
                CloseButton {
                    isPresented = false
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            
            DragIndicator()
                .offset(y: -40) // поднимаем наверх

            Spacer()
            
            // Волнистый круг с анимацией
            ZStack {
                // Фон
                WaveCircleShape(waves: 24, waveHeight: 3)
                    .fill(Color.settingsRowColor)
                
                // Заливка цветом (появляется при удержании)
                WaveCircleShape(waves: 24, waveHeight: 3)
                    .fill(habitColor)
                    // Маска для эффекта "заполнения" снизу вверх
                    .mask(
                        GeometryReader { geo in
                            Rectangle()
                                .frame(height: max(0, geo.size.height * pressProgress))
                                .offset(y: geo.size.height * (1 - pressProgress))
                        }
                    )
                
                // Текст внутри круга
                VStack(spacing: 8) {
                    Text("\(currentSecond)")
                        .font(.system(size: 96, weight: .bold))
                        .foregroundColor(isCompleted ? .white : .black)
                    
                    if !isCompleted {
                        Text("Press and hold for 3\nsecs to log in a habit")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(UIColor.systemGray))
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .frame(width: 315, height: 315)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressing && !isCompleted {
                            startPressing()
                        }
                    }
                    .onEnded { _ in
                        stopPressing()
                    }
            )
            // Добавим Scale эффект при нажатии для большей интерактивности
            .scaleEffect((isPressing && !isCompleted) ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressing)
            
            Spacer()
            
            // Кнопка Done (появляется только после завершения)
            if isCompleted {
                FullWidthButton(title: "Done", style: .primary) {
                    onComplete()
                    isPresented = false
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                // Пустое место, чтобы кнопка не дёргала интерфейс
                Color.clear.frame(height: 56)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
            }
        }
        .background(Color.white.ignoresSafeArea())
    }
    
    // MARK: - Logic
    
    private func startPressing() {
        guard !isCompleted else { return }
        isPressing = true
        currentSecond = 0
        
        // 1. Идеально плавная анимация заливки на 3 секунды
        withAnimation(.linear(duration: 3.0)) {
            pressProgress = 1.0
        }
        
        // 2. Таймер для переключения секунд 0..1..2..3
        secondTimer?.invalidate()
        secondTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if currentSecond < 3 {
                currentSecond += 1
            }
        }
        
        // 3. Вызов успешного завершения через 3 секунды
        let task = DispatchWorkItem {
            finishPressing()
        }
        completionTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0, execute: task)
    }
    
    private func stopPressing() {
        guard !isCompleted else { return }
        isPressing = false
        
        // Отменяем завершение
        completionTask?.cancel()
        completionTask = nil
        
        // Отменяем счетчик секунд
        secondTimer?.invalidate()
        secondTimer = nil
        currentSecond = 0
        
        // Плавно убираем заливку и возвращаем к 0
        withAnimation(.easeOut(duration: 0.3)) {
            pressProgress = 0.0
        }
    }
    
    private func finishPressing() {
        isCompleted = true
        isPressing = false
        currentSecond = 3
        
        secondTimer?.invalidate()
        secondTimer = nil
        
        // Легкая вибрация при успехе
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

#Preview {
    LogHabitView(isPresented: .constant(true), habitColor: Color.defaultHabitColor) {}
}
