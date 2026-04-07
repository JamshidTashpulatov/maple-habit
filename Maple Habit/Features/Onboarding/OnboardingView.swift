import SwiftUI

struct PageData {
    let title: String
    let blackParts: [String]
    let subtitle: String
    let image: String
    let titleIcon: String?
}

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var showPersonalizationModal = false
    @State private var showPersonalizationFlow = false
    @State private var direction: Edge = .trailing
    @State private var dragOffset: CGFloat = 0

    private let pages: [PageData] = [
        PageData(
            title: "Build better, habits,\nevery day",
            blackParts: ["better", "habits"],
            subtitle: "Set your goals, track your progress, and \nstay motivated. All in one simple app.",
            image: "onb1",
            titleIcon: "onb_icon1"
        ),
        PageData(
            title: "Get smarter\n with AI \nsuggestions",
            blackParts: ["smarter", "AI"],
            subtitle: "Not sure where to start? Tell us your goals\nand get habits tailored just for you.",
            image: "onb2",
            titleIcon: "onb_icon2"
        ),
        PageData(
            title: "Stay on track \nYour rules \nyour way",
            blackParts: ["track", "rules", "way"],
            subtitle: "Set custom reminders, track your progress,\nand stay focused. All in one place.",
            image: "onb3",
            titleIcon: "onb_icon3"
        )
    ]

    var body: some View {
        ZStack {
            if showPersonalizationFlow {
                PersonalizationFlowView {
                    withAnimation(.easeOut(duration: 0.4)) {
                        hasCompletedOnboarding = true
                        isPresented = false
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                mainOnboardingContent
            }
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.85), value: showPersonalizationFlow)
    }

    // MARK: - Main Content

    @ViewBuilder
    private var mainOnboardingContent: some View {
        ZStack {
            Color.grayColor3.ignoresSafeArea()

            VStack(spacing: 0) {
                pageContent
                    .gesture(swipeGesture)

                OnboardingMovingButton(
                    currentPage: currentPage,
                    totalPages: pages.count
                ) {
                    guard !showPersonalizationModal else { return }
                    if currentPage == pages.count - 1 {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showPersonalizationModal = true
                        }
                    } else {
                        goToPage(currentPage + 1)
                    }
                }
            }
            .overlay {
                if showPersonalizationModal {
                    modalOverlay
                }
            }
        }
    }

    @ViewBuilder
    private var pageContent: some View {
        OnboardingPageView(page: pages[currentPage])
            .id(currentPage)
            .transition(.asymmetric(
                insertion: .move(edge: direction).combined(with: .opacity),
                removal: .move(edge: direction == .trailing ? .leading : .trailing).combined(with: .opacity)
            ))
            .offset(x: dragOffset)
    }

    @ViewBuilder
    private var modalOverlay: some View {
        PersonalizationModal {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
                showPersonalizationModal = false
                showPersonalizationFlow = true
            }
        }
        .transition(
            .opacity
            .combined(with: .move(edge: .bottom))
            .combined(with: .scale(scale: 0.95))
        )
    }

    // MARK: - Gestures

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 30, coordinateSpace: .local)
            .onChanged { value in
                dragOffset = value.translation.width * 0.4
            }
            .onEnded { value in
                let threshold: CGFloat = 50
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    dragOffset = 0
                }
                if value.translation.width < -threshold, currentPage < pages.count - 1 {
                    goToPage(currentPage + 1)
                } else if value.translation.width > threshold, currentPage > 0 {
                    goToPage(currentPage - 1)
                }
            }
    }

    private func goToPage(_ page: Int) {
        direction = page > currentPage ? .trailing : .leading
        withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
            currentPage = page
        }
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: PageData
    @State private var imageAppeared = false
    @State private var textAppeared = false

    var body: some View {
        VStack(spacing: 25) {
            imageSection
            textSection
        }
        .onAppear { animateIn() }
    }

    @ViewBuilder
    private var imageSection: some View {
        Image(page.image)
            .resizable()
            .scaledToFit()
            .padding(.horizontal, 20)
            .scaleEffect(imageAppeared ? 1.0 : 0.88)
            .opacity(imageAppeared ? 1.0 : 0.0)
    }

    @ViewBuilder
    private var textSection: some View {
        VStack(spacing: 25) {
            StyledTitle(
                text: page.title,
                blackParts: page.blackParts,
                icon: page.titleIcon
            )

            Text(page.subtitle)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color.secondaryTextColor.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
        .padding(.bottom, 27)
        .offset(y: textAppeared ? 0 : 18)
        .opacity(textAppeared ? 1.0 : 0.0)
    }

    private func animateIn() {
        imageAppeared = false
        textAppeared = false
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.05)) {
            imageAppeared = true
        }
        withAnimation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.15)) {
            textAppeared = true
        }
    }
}

// MARK: - Styled Title

struct StyledTitle: View {
    let text: String
    let blackParts: [String]
    let icon: String?

    var body: some View {
        let composed = buildComposedText()
        Group { composed }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            .lineSpacing(-2)
    }

    private func buildComposedText() -> Text {
        let tokens = text.components(separatedBy: .whitespaces)
        let loweredBlack = blackParts.map { $0.lowercased() }
        return tokens.reduce(Text("")) { result, token in
            let parts = token.components(separatedBy: "\n")
            var tokenText = Text("")
            for (index, part) in parts.enumerated() {
                if !part.isEmpty {
                    let cleanPart = part.trimmingCharacters(in: .punctuationCharacters)
                    let isBlack = loweredBlack.contains(cleanPart.lowercased())
                    var partText = Text(part)
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(isBlack ? .black : .black.opacity(0.3))
                    partText = appendIconIfNeeded(to: partText, cleanPart: cleanPart)
                    tokenText = tokenText + partText
                }
                if index < parts.count - 1 {
                    tokenText = tokenText + Text("\n")
                }
            }
            let spacer = (token == tokens.last) ? Text("") : Text(" ")
            return result + tokenText + spacer
        }
    }

    private func appendIconIfNeeded(to partText: Text, cleanPart: String) -> Text {
        guard let iconName = icon else { return partText }
        let lower = cleanPart.lowercased()
        let shouldAppend = (iconName == "onb_icon1" && lower == "habits") ||
                           (iconName == "onb_icon2" && lower == "ai") ||
                           (iconName == "onb_icon3" && lower == "rules")
        guard shouldAppend else { return partText }
        return partText + Text(" ") + Text(Image(iconName)).baselineOffset(-2)
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
