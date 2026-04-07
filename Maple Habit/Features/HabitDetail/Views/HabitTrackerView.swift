import SwiftUI
import AudioToolbox

struct HabitTrackerView: View {
    let habit: HabitModel
    @Environment(\.dismiss) var dismiss
    var onComplete: () -> Void
    var onProgressUpdate: ((Double) -> Void)?

    @State private var timeRemaining: TimeInterval
    @State private var timerActive = false
    @State private var timer: Timer? = nil
    @State private var currentValue: Double
    @State private var isCompleted = false

    // Landscape detection
    @State private var isLandscape: Bool = false

    init(habit: HabitModel, initialProgress: Double = 0, onProgressUpdate: ((Double) -> Void)? = nil, onComplete: @escaping () -> Void) {
        self.habit = habit
        self.onComplete = onComplete
        self.onProgressUpdate = onProgressUpdate
        let totalSeconds = max(habit.goalValue * 60, 60)
        _timeRemaining = State(initialValue: max(0, totalSeconds - (initialProgress * 60)))
        _currentValue = State(initialValue: initialProgress)
    }

    var body: some View {
        ZStack {
            Color(UIColor.systemBackground).ignoresSafeArea()
            GeometryReader { geo in
                let landscape = geo.size.width > geo.size.height
                Group {
                    if habit.type == .timer {
                        timerLayout(isLandscape: landscape)
                    } else {
                        numberLayout(isLandscape: landscape)
                    }
                }
                .onAppear { isLandscape = landscape }
                .onChange(of: landscape) { isLandscape = $0 }
            }

            if isCompleted {
                CompletionModal {
                    dismiss()
                    onComplete()
                }
            }
        }
        .onAppear {
            if habit.type == .timer {
                startTimer()
            }
        }
        .onDisappear {
            stopTimer()
            saveProgress()
        }
    }

    // MARK: - Timer Layout

    @ViewBuilder
    private func timerLayout(isLandscape: Bool) -> some View {
        if isLandscape {
            HStack(spacing: 0) {
                navigationBar
                    .frame(width: 60)
                Spacer()
                timerRing
                Spacer()
                timerControlsVertical
                    .frame(width: 120)
                    .padding(.trailing, 40)
            }
            .padding(.vertical, 16)
        } else {
            VStack {
                navigationBar.padding(.top, 20)
                Spacer()
                timerRing
                Spacer()
                timerControlsHorizontal.padding(.bottom, 40)
            }
        }
    }

    // MARK: - Number Layout

    @ViewBuilder
    private func numberLayout(isLandscape: Bool) -> some View {
        if isLandscape {
            HStack(spacing: 0) {
                navigationBar.frame(width: 60)
                Spacer()
                numberInputView
                Spacer()
                numberControlsVertical
                    .frame(width: 120)
                    .padding(.trailing, 40)
            }
            .padding(.vertical, 16)
        } else {
            VStack {
                navigationBar.padding(.top, 20)
                Spacer()
                numberInputView
                Spacer()
                numberControls.padding(.bottom, 20)
            }
        }
    }

    // MARK: - Subviews

    private var navigationBar: some View {
        HStack {
            CloseButton(size: 32, style: .flat) { dismiss() }
            Spacer()
            Text(habit.type.rawValue)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.primary)
            Spacer()
            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.horizontal, 24)
    }

    private var timerProgress: Double {
        let total = max(habit.goalValue * 60, 1)
        return 1.0 - (timeRemaining / total)
    }

    private var timerRing: some View {
        ZStack {
            DashRingProgressView(
                progress: timerProgress,
                activeColor: habit.iconColor,
                totalDashes: 72,
                diameter: 280
            )
            Text(timeString(time: timeRemaining))
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(.primary)
                .monospacedDigit()
        }
    }

    private var timerControlsHorizontal: some View {
        HStack(spacing: 24) {
            Button { toggleTimer() } label: {
                CircleIconButton(
                    systemIcon: timerActive ? "pause.fill" : "play.fill",
                    bgColor: timerActive ? .grayColor2 : .startButtonBgColor,
                    iconColor: timerActive ? .gray : .startButtonTextColor
                )
            }
            Button { finishTracking() } label: {
                CircleIconButton(
                    systemIcon: "stop.fill",
                    bgColor: .cancelButtonBgColor,
                    iconColor: .cancelButtonTextColor
                )
            }
        }
    }

    private var timerControlsVertical: some View {
        VStack(spacing: 24) {
            Button { toggleTimer() } label: {
                CircleIconButton(
                    systemIcon: timerActive ? "pause.fill" : "play.fill",
                    bgColor: timerActive ? .grayColor2 : .startButtonBgColor,
                    iconColor: timerActive ? .gray : .startButtonTextColor
                )
            }
            Button { finishTracking() } label: {
                CircleIconButton(
                    systemIcon: "stop.fill",
                    bgColor: .cancelButtonBgColor,
                    iconColor: .cancelButtonTextColor
                )
            }
        }
    }

    // MARK: - Number Input

    private var numberInputView: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 16)
                .foregroundColor(Color(UIColor.systemGray6))
                .frame(width: 250, height: 250)

            let prog = min(currentValue / max(habit.goalValue, 1), 1.0)
            Circle()
                .trim(from: 0.0, to: prog)
                .stroke(style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .foregroundColor(habit.iconColor)
                .rotationEffect(.degrees(-90))
                .frame(width: 250, height: 250)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentValue)

            VStack(spacing: 4) {
                Text("\(Int(currentValue))")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text("of \(Int(habit.goalValue)) \(habit.type.unit)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }

    private var numberControls: some View {
        VStack(spacing: 32) {
            HStack(spacing: 40) {
                stepButton(icon: "minus", inc: false)
                stepButton(icon: "plus", inc: true)
            }
            Button { finishTracking() } label: {
                Text("Complete")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.primaryButtonTitleColor)
                    .frame(width: 200, height: 56)
                    .background(Color.primaryButtonColor)
                    .cornerRadius(28)
            }
        }
    }

    private var numberControlsVertical: some View {
        VStack(spacing: 24) {
            stepButton(icon: "minus", inc: false)
            stepButton(icon: "plus", inc: true)
            Button { finishTracking() } label: {
                Image(systemName: "checkmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color.primaryButtonTitleColor)
                    .frame(width: 56, height: 56)
                    .background(Color.primaryButtonColor)
                    .clipShape(Circle())
            }
        }
    }

    @ViewBuilder
    private func stepButton(icon: String, inc: Bool) -> some View {
        Button {
            let step = max(habit.goalValue / 10, 1)
            if inc {
                currentValue = min(habit.goalValue, currentValue + step)
                if currentValue >= habit.goalValue { finishTracking() }
            } else {
                currentValue = max(0, currentValue - step)
            }
        } label: {
            ZStack {
                Circle()
                    .fill(inc ? habit.iconColor.opacity(0.2) : Color.grayColor2)
                    .frame(width: 64, height: 64)
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(inc ? habit.iconColor : .primary)
            }
        }
    }

    // MARK: - Timer Logic

    private func toggleTimer() {
        if timerActive { pauseTimer() } else { startTimer() }
    }

    private func startTimer() {
        guard !timerActive else { return }
        timerActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                playCompletionSound()
                finishTracking()
            }
        }
    }

    private func pauseTimer() {
        timerActive = false
        timer?.invalidate()
        timer = nil
    }

    private func stopTimer() {
        pauseTimer()
    }

    private func playCompletionSound() {
        // Try Fanfare from system sounds directory
        let fanfarePath = "/System/Library/Audio/UISounds/New/Fanfare.caf"
        let url = URL(fileURLWithPath: fanfarePath)
        var soundID: SystemSoundID = 0
        let status = AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
        if status == kAudioServicesNoError {
            AudioServicesPlaySystemSound(soundID)
        } else {
            // Fallback: "Payment received" sound (1394) or "Bloom" (1300-ish)
            AudioServicesPlaySystemSound(1394)
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Finish & Save

    private func saveProgress() {
        let progress: Double
        if habit.type == .timer {
            let initialTime = max(habit.goalValue * 60, 60)
            let passed = initialTime - timeRemaining
            progress = passed / 60.0
        } else {
            progress = currentValue
        }
        onProgressUpdate?(progress)
    }

    private func finishTracking() {
        stopTimer()
        let progress: Double
        if habit.type == .timer {
            let initialTime = max(habit.goalValue * 60, 60)
            let passed = initialTime - timeRemaining
            progress = passed / 60.0
        } else {
            progress = currentValue
        }

        if progress >= habit.goalValue {
            withAnimation { isCompleted = true }
        } else {
            dismiss()
        }
    }
}

#Preview {
    HabitTrackerView(
        habit: HabitModel(title: "Read", subtitle: "20 min", iconName: "book", iconColor: .blue, type: .timer, goalValue: 20)
    ) {}
}
