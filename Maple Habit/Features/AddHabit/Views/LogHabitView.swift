import SwiftUI
import AudioToolbox

struct LogHabitView: View {
    @Binding var isPresented: Bool
    let habitColor: Color
    var onComplete: () -> Void

    @State private var pressProgress: CGFloat = 0.0
    @State private var currentSecond: Int = 0
    @State private var isCompleted = false
    @State private var isPressing = false
    @State private var showConfetti = false
    @State private var secondTimer: Timer? = nil
    @State private var hapticTimer: Timer? = nil
    @State private var completionTask: DispatchWorkItem? = nil

    var body: some View {
        ZStack {
            VStack(spacing: 0) {

                HStack {
                    CloseButton {
                        isPresented = false
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                DragIndicator()
                    .offset(y: -40)

                Spacer()

                ZStack {
                    WaveCircleShape(waves: 24, waveHeight: 3)
                        .fill(Color.settingsRowColor)

                    WaveCircleShape(waves: 24, waveHeight: 3)
                        .fill(habitColor)
                        .mask(
                            GeometryReader { geo in
                                Rectangle()
                                    .frame(height: max(0, geo.size.height * pressProgress))
                                    .offset(y: geo.size.height * (1 - pressProgress))
                            }
                        )

                    VStack(spacing: 10) {
                        Text("\(currentSecond)")
                            .font(.system(size: 96, weight: .bold))
                            .foregroundColor(isCompleted ? .white : .black)

                        if isCompleted {
                            Text("One more step toward building better habits.")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 28)
                                .transition(.opacity)
                        } else {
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
                .scaleEffect((isPressing && !isCompleted) ? 0.95 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressing)

                Spacer()

                if isCompleted {
                    FullWidthButton(title: "Done", style: .primary) {
                        onComplete()
                        isPresented = false
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Color.clear.frame(height: 56)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                }
            }

            if showConfetti {
                ConfettiEmitterView()
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .background(Color.white.ignoresSafeArea())
    }

    // MARK: - Logic

    private func startPressing() {
        guard !isCompleted else { return }
        isPressing = true
        currentSecond = 0

        withAnimation(.linear(duration: 3.0)) {
            pressProgress = 1.0
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        secondTimer?.invalidate()
        secondTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if currentSecond < 3 {
                currentSecond += 1
            }
        }

        hapticTimer?.invalidate()
        hapticTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if isPressing && !isCompleted {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
        }

        let task = DispatchWorkItem {
            finishPressing()
        }
        completionTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0, execute: task)
    }

    private func stopPressing() {
        guard !isCompleted else { return }
        isPressing = false

        completionTask?.cancel()
        completionTask = nil

        secondTimer?.invalidate()
        secondTimer = nil
        currentSecond = 0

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

        playSuccessSound()
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        withAnimation(.easeOut(duration: 0.15)) {
            showConfetti = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.easeOut(duration: 0.2)) {
                showConfetti = false
            }
        }
    }

    private func playSuccessSound() {
        let fanfarePath = "/System/Library/Audio/UISounds/New/Fanfare.caf"
        let url = URL(fileURLWithPath: fanfarePath)
        var soundID: SystemSoundID = 0
        let status = AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
        if status == kAudioServicesNoError {
            AudioServicesPlaySystemSound(soundID)
        } else {
            AudioServicesPlaySystemSound(1394)
        }
    }
}

private struct ConfettiEmitterView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false

        let emitter = CAEmitterLayer()
        emitter.emitterShape = .line
        emitter.emitterPosition = CGPoint(x: UIScreen.main.bounds.midX, y: -10)
        emitter.emitterSize = CGSize(width: UIScreen.main.bounds.width, height: 2)
        emitter.renderMode = .additive

        let colors: [UIColor] = [
            .systemGreen,
            .systemBlue,
            .systemOrange,
            .systemPink,
            .systemPurple,
            .systemYellow
        ]

        emitter.emitterCells = colors.map { color in
            let cell = CAEmitterCell()
            cell.birthRate = 10
            cell.lifetime = 5.0
            cell.velocity = 180
            cell.velocityRange = 80
            cell.emissionLongitude = .pi
            cell.emissionRange = .pi / 3
            cell.spinRange = 6
            cell.scale = 0.06
            cell.scaleRange = 0.03
            cell.yAcceleration = 220
            cell.contents = ConfettiEmitterView.confettiImage(color: color).cgImage
            return cell
        }

        view.layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            emitter.birthRate = 0
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    static func confettiImage(color: UIColor) -> UIImage {
        let size = CGSize(width: 18, height: 12)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            color.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 3).fill()
        }
    }
}

#Preview {
    LogHabitView(isPresented: .constant(true), habitColor: Color.defaultHabitColor) {}
}
