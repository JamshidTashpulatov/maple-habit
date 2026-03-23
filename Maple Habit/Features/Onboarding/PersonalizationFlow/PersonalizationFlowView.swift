import SwiftUI

struct PersonalizationFlowView: View {
    @StateObject private var viewModel = PersonalizationViewModel()
    @Environment(\.dismiss) private var dismiss
    let onCompletion: () -> Void
    
    var body: some View {
        ZStack {
            Color.grayColor3.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Navigation Bar (Header) - only show for questions
                if case .question = viewModel.currentStep {
                    HStack {
                        Button(action: {
                            if case .question(let index) = viewModel.currentStep, index > 0 {
                                withAnimation { viewModel.previousStep() }
                            } else {
                                dismiss()
                            }
                        }) {
                            Image("chevron-left-01")
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(Color.checkmarkButtonBGColor))
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            dismiss()
                            onCompletion()
                        }) {
                            Image("xmark")
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(Color.xmarkBgColor))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                } else {
                    // Spacer to keep layout consistent if needed, or just nothing
                    Color.clear.frame(height: 54)
                        .padding(.top, 10)
                }
                
                // Question Content
                if let (question, index) = currentVisibleQuestion() {
                    QuestionView(
                        question: question,
                        pageNumber: index + 1,
                        totalPages: viewModel.questions.count,
                        selectedOption: Binding(
                            get: { viewModel.selections[index] },
                            set: { viewModel.selections[index] = $0 }
                        ),
                        onContinue: {
                            withAnimation(.spring()) {
                                viewModel.nextStep()
                            }
                        }
                    )
                    .blur(radius: viewModel.currentStep == .question(index) ? 0 : 3)
                    .opacity(viewModel.currentStep == .question(index) ? 1.0 : 0.8)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                }
                
                Spacer()
            }
            .blur(radius: isModalDisplayed ? 5 : 0)
            .overlay {
                if isModalDisplayed {
                    Color.black.opacity(0.4).ignoresSafeArea()
                        .onTapGesture {
                            // Optionally dismiss success if tapped
                            if viewModel.currentStep == .success { onCompletion() }
                        }
                }
            }
            
            // Modals Overlay
            VStack {
                Spacer()
                if viewModel.currentStep == .processing {
                    ProcessingHabitsView(viewModel: viewModel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if viewModel.currentStep == .success {
                    PersonalizationSuccessView {
                        onCompletion()
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.bottom, 0) // Proceesing/Success views already have internal padding/offsets
        }
    }
    
    private var isModalDisplayed: Bool {
        viewModel.currentStep == .processing || viewModel.currentStep == .success
    }
    
    private func currentVisibleQuestion() -> (PersonalizationQuestion, Int)? {
        switch viewModel.currentStep {
        case .question(let index):
            return (viewModel.questions[index], index)
        default:
            // If processing/success, show the last question in background
            return (viewModel.questions.last!, viewModel.questions.count - 1)
        }
    }
}

struct QuestionView: View {
    let question: PersonalizationQuestion
    let pageNumber: Int
    let totalPages: Int
    @Binding var selectedOption: PersonalizationOption?
    let onContinue: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            // Progress
            VStack(alignment: .leading, spacing: 13) {
                Text("\(pageNumber) Of \(totalPages) Questions")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.seeExamplesColor)
                    .padding(.top, 52)
                
                // Question Title
                Text(question.title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Options
            VStack(spacing: 8) {
                ForEach(question.options) { option in
                    OptionButton(
                        option: option,
                        isSelected: selectedOption == option
                    ) {
                        selectedOption = option
                    }
                }
            }
            
            Spacer()
            
            // Continue Button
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
            }
            .disabled(selectedOption == nil)
            .padding(.bottom, 27)
        }
        .padding(.horizontal, 20)
    }
}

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
                            .stroke(isSelected ? Color.black : Color.gray.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }
}

#Preview {
    PersonalizationFlowView(onCompletion: {})
}
