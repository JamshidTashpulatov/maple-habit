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
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.85)) {
                        hasCompletedOnboarding = true
                        isPresented = false
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                mainOnboardingContent
            }
        }
        .animation(.spring(response: 0.40, dampingFraction: 0.85), value: showPersonalizationFlow)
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
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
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
            .animation(nil, value: dragOffset)
    }

    @ViewBuilder
    private var modalOverlay: some View {
        PersonalizationModal {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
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
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            currentPage = page
        }
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: PageData
    @State private var imageAppeared = false
    @State private var lineStates: [Bool] = []
    @State private var subtitleAppeared = false

    private var lines: [String] {
        page.title.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    var body: some View {
        VStack(spacing: 25) {
            imageSection
            textSection
        }
        .onAppear { startAnimation() }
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
            AnimatedStyledTitle(
                lines: lines,
                blackParts: page.blackParts,
                icon: page.titleIcon,
                lineStates: lineStates
            )

            Text(page.subtitle)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color.secondaryTextColor.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .offset(y: subtitleAppeared ? 0 : 12)
                .opacity(subtitleAppeared ? 1 : 0)
        }
        .padding(.bottom, 27)
    }

    private func startAnimation() {
        imageAppeared = false
        subtitleAppeared = false
        lineStates = Array(repeating: false, count: lines.count)

        withAnimation(.spring(response: 0.42, dampingFraction: 0.78).delay(0.04)) {
            imageAppeared = true
        }
        for i in 0..<lines.count {
            let delay = 0.08 + Double(i) * 0.07
            withAnimation(.spring(response: 0.38, dampingFraction: 0.75).delay(delay)) {
                if i < lineStates.count { lineStates[i] = true }
            }
        }
        let subtitleDelay = 0.08 + Double(lines.count) * 0.07 + 0.06
        withAnimation(.spring(response: 0.38, dampingFraction: 0.78).delay(subtitleDelay)) {
            subtitleAppeared = true
        }
    }
}

// MARK: - Animated Styled Title

struct AnimatedStyledTitle: View {
    let lines: [String]
    let blackParts: [String]
    let icon: String?
    let lineStates: [Bool]

    var body: some View {
        VStack(alignment: .center, spacing: 2) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                let appeared = index < lineStates.count ? lineStates[index] : false
                buildLineView(line: line, index: index)
                    .offset(y: appeared ? 0 : 16)
                    .opacity(appeared ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
    }

    @ViewBuilder
    private func buildLineView(line: String, index: Int) -> some View {
        let words = line.components(separatedBy: " ").filter { !$0.isEmpty }
        let loweredBlack = blackParts.map { $0.lowercased() }

        // Use wrapping HStack via ViewThatFits fallback — build as inline attributed text + icon
        lineContent(words: words, loweredBlack: loweredBlack)
    }

    @ViewBuilder
    private func lineContent(words: [String], loweredBlack: [String]) -> some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(Array(words.enumerated()), id: \.offset) { _, word in
                let clean = word.trimmingCharacters(in: .punctuationCharacters)
                let isBlack = loweredBlack.contains(clean.lowercased())
                let showIcon = shouldShowIcon(clean: clean)

                Text(word)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(isBlack ? Color.primary : Color.primary.opacity(0.28))
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)

                if showIcon, let iconName = icon {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 40)
                }
            }
        }
    }

    private func shouldShowIcon(clean: String) -> Bool {
        guard let iconName = icon else { return false }
        let lower = clean.lowercased()
        switch iconName {
        case "onb_icon1": return lower == "habits"
        case "onb_icon2": return lower == "ai"
        case "onb_icon3": return lower == "rules"
        default: return false
        }
    }
}

// MARK: - Styled Title (legacy, kept for compatibility)

struct StyledTitle: View {
    let text: String
    let blackParts: [String]
    let icon: String?

    var body: some View {
        let lines = text.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        AnimatedStyledTitle(
            lines: lines,
            blackParts: blackParts,
            icon: icon,
            lineStates: Array(repeating: true, count: lines.count)
        )
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
