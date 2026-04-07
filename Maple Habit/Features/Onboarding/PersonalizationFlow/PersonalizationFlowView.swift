import SwiftUI

struct PersonalizationFlowView: View {
    @StateObject private var viewModel = PersonalizationViewModel()
    @Environment(\.dismiss) private var dismiss
    let onCompletion: () -> Void

    var body: some View {
        ZStack {
            Color.grayColor3.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                questionContent
                Spacer()
            }
            .blur(radius: isModalDisplayed ? 5 : 0)
            .animation(.easeOut(duration: 0.35), value: isModalDisplayed)
            .overlay { dimOverlay }

            modalLayer
        }
    }

    // MARK: - Header

    @ViewBuilder
    private var headerBar: some View {
        if case .question = viewModel.currentStep {
            HStack {
                Button(action: handleBack) {
                    Image("chevron-left-01")
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.checkmarkButtonBGColor))
                }
                Spacer()
                Button(action: { dismiss(); onCompletion() }) {
                    Image("xmark")
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.xmarkBgColor))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .transition(.opacity.combined(with: .move(edge: .top)))
        } else {
            Color.clear.frame(height: 54).padding(.top, 10)
        }
    }

    // MARK: - Question Content

    @ViewBuilder
    private var questionContent: some View {
        if let (question, index) = currentVisibleQuestion() {
            let isActive = viewModel.currentStep == .question(index)
            QuestionView(
                question: question,
                pageNumber: index + 1,
                totalPages: viewModel.questions.count,
                selectedOption: Binding(
                    get: { viewModel.selections[index] },
                    set: { viewModel.selections[index] = $0 }
                ),
                onContinue: {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                        viewModel.nextStep()
                    }
                }
            )
            .id(index)
            .blur(radius: isActive ? 0 : 3)
            .opacity(isActive ? 1.0 : 0.8)
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.currentStep)
        }
    }

    // MARK: - Modal Layer

    @ViewBuilder
    private var dimOverlay: some View {
        if isModalDisplayed {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .transition(.opacity)
                .onTapGesture {
                    if viewModel.currentStep == .success { onCompletion() }
                }
        }
    }

    @ViewBuilder
    private var modalLayer: some View {
        VStack {
            Spacer()
            if viewModel.currentStep == .processing {
                ProcessingHabitsView(viewModel: viewModel)
                    .transition(
                        .move(edge: .bottom)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.95, anchor: .bottom))
                    )
            } else if viewModel.currentStep == .success {
                PersonalizationSuccessView { onCompletion() }
                    .transition(
                        .move(edge: .bottom)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.95, anchor: .bottom))
                    )
            }
        }
        .animation(.spring(response: 0.40, dampingFraction: 0.82), value: viewModel.currentStep)
    }

    // MARK: - Helpers

    private var isModalDisplayed: Bool {
        viewModel.currentStep == .processing || viewModel.currentStep == .success
    }

    private func handleBack() {
        if case .question(let index) = viewModel.currentStep, index > 0 {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                viewModel.previousStep()
            }
        } else {
            dismiss()
        }
    }

    private func currentVisibleQuestion() -> (PersonalizationQuestion, Int)? {
        switch viewModel.currentStep {
        case .question(let index):
            return (viewModel.questions[index], index)
        default:
            return (viewModel.questions.last!, viewModel.questions.count - 1)
        }
    }
}

// MARK: - Question View

struct QuestionView: View {
    let question: PersonalizationQuestion
    let pageNumber: Int
    let totalPages: Int
    @Binding var selectedOption: PersonalizationOption?
    let onContinue: () -> Void
    @State private var optionsAppeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            questionHeader
            optionsList
            Spacer()
            continueButton
        }
        .padding(.horizontal, 20)
        .onAppear {
            optionsAppeared = false
            withAnimation(.spring(response: 0.38, dampingFraction: 0.8).delay(0.07)) {
                optionsAppeared = true
            }
        }
    }

    @ViewBuilder
    private var questionHeader: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("\(pageNumber) Of \(totalPages) Questions")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.seeExamplesColor)
                .padding(.top, 52)

            Text(question.title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.black)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var optionsList: some View {
        VStack(spacing: 8) {
            ForEach(Array(question.options.enumerated()), id: \.element.id) { idx, option in
                OptionButton(
                    option: option,
                    isSelected: selectedOption == option
                ) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selectedOption = option
                    }
                }
                .offset(y: optionsAppeared ? 0 : 20)
                .opacity(optionsAppeared ? 1 : 0)
                .animation(
                    .spring(response: 0.35, dampingFraction: 0.78)
                        .delay(Double(idx) * 0.045),
                    value: optionsAppeared
                )
            }
        }
    }

    @ViewBuilder
    private var continueButton: some View {
        Button(action: onContinue) {
            Text("Continue")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    Capsule()
                        .fill(selectedOption != nil ? Color.blackButtonBGColor : Color.blackButtonBGColor.opacity(0.3))
                )
                .animation(.easeOut(duration: 0.25), value: selectedOption != nil)
        }
        .disabled(selectedOption == nil)
        .padding(.bottom, 27)
    }
}

// MARK: - Option Button

struct OptionButton: View {
    let option: PersonalizationOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                option.icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)

                Text(option.text)
                    .kerning(-0.31)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.black)

                Spacer()
            }
            .padding(.horizontal, 20)
            .frame(height: 59)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(isSelected ? Color.black : Color.gray.opacity(0.2), lineWidth: isSelected ? 1.5 : 1)
                    )
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    PersonalizationFlowView(onCompletion: {})
}
