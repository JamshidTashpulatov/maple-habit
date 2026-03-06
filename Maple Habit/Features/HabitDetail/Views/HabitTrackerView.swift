import SwiftUI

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
            Color.white.ignoresSafeArea()

            VStack {

                HStack {
                    CloseButton(size: 32, style: .flat) {
                        dismiss()
                    }

                    Spacer()

                    Text(habit.type.rawValue)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)

                    Spacer()

                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                Spacer()

                if habit.type == .timer {
                    timerView
                } else {
                    numberInputView
                }

                Spacer()

                if habit.type == .timer {
                    timerControls
                } else {
                    numberControls
                }

                Spacer()
            }

            if isCompleted {
                CompletionModal {
                    dismiss()
                    onComplete()
                }
            }
        }
        .onDisappear {
            stopTimer()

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
    }

    // MARK: - Timer View

    private var timerView: some View {
        ZStack {

            Circle()
                .stroke(style: StrokeStyle(lineWidth: 16, dash: [4, 8]))
                .foregroundColor(Color(UIColor.systemGray6))
                .frame(width: 250, height: 250)

            let progress = 1.0 - (timeRemaining / max(habit.goalValue * 60, 1))
            Circle()
                .trim(from: 0.0, to: progress)
                .stroke(style: StrokeStyle(lineWidth: 16, lineCap: .round, dash: [4, 8]))
                .foregroundColor(habit.iconColor)
                .rotationEffect(Angle(degrees: -90))
                .frame(width: 250, height: 250)
                .animation(.linear(duration: 1.0), value: timeRemaining)

            Text(timeString(time: timeRemaining))
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundColor(.black)
        }
    }

    private var timerControls: some View {
        HStack(spacing: 24) {
            Button {
                if timerActive {
                    pauseTimer()
                } else {
                    startTimer()
                }
            } label: {
                CircleIconButton(
                    systemIcon: timerActive ? "pause.fill" : "play.fill",
                    bgColor: timerActive ? .grayColor2 : .startButtonBgColor,
                    iconColor: timerActive ? .gray : .startButtonTextColor
                )
            }

            Button {
                finishTracking()
            } label: {
                CircleIconButton(
                    systemIcon: "stop.fill",
                    bgColor: .cancelButtonBgColor,
                    iconColor: .cancelButtonTextColor
                )
            }
        }
        .padding(.bottom, 40)
    }

    private func startTimer() {
        timerActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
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

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Number Input View (Count, Volume, etc)

    private var numberInputView: some View {
        VStack(spacing: 16) {
            ZStack {

                Circle()
                    .stroke(lineWidth: 16)
                    .foregroundColor(Color(UIColor.systemGray6))
                    .frame(width: 250, height: 250)

                let progress = min(currentValue / max(habit.goalValue, 1), 1.0)
                Circle()
                    .trim(from: 0.0, to: progress)
                    .stroke(style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .foregroundColor(habit.iconColor)
                    .rotationEffect(Angle(degrees: -90))
                    .frame(width: 250, height: 250)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentValue)

                VStack(spacing: 4) {
                    Text("\(Int(currentValue))")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(.black)

                    Text("of \(Int(habit.goalValue)) \(habit.type.unit)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
        }
    }

    private var numberControls: some View {
        VStack(spacing: 32) {
            HStack(spacing: 40) {
                Button {
                    let step = max(habit.goalValue / 10, 1)
                    currentValue = max(0, currentValue - step)
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.grayColor2)
                            .frame(width: 64, height: 64)
                        Image(systemName: "minus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                }

                Button {
                    let step = max(habit.goalValue / 10, 1)
                    currentValue = min(habit.goalValue, currentValue + step)
                    if currentValue >= habit.goalValue {
                        finishTracking()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(habit.iconColor.opacity(0.2))
                            .frame(width: 64, height: 64)
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(habit.iconColor)
                    }
                }
            }

            Button {
                finishTracking()
            } label: {
                Text("Complete")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.primaryButtonTitleColor)
                    .frame(width: 200, height: 56)
                    .background(Color.primaryButtonColor)
                    .cornerRadius(28)
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Actions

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
            withAnimation {
                isCompleted = true
            }
        } else {

            dismiss()
        }
    }
}

#Preview {
    HabitTrackerView(habit: HabitModel(title: "Read", subtitle: "20 pages", iconName: "book", iconColor: .blue, type: .count, goalValue: 20)) {}
}
