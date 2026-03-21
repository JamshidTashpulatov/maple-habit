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
                    withAnimation {
                        hasCompletedOnboarding = true
                        isPresented = false
                    }
                }
                .transition(.opacity)
            } else {
                Color.grayColor3
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(page: pages[index])
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    OnboardingMovingButton(
                        currentPage: currentPage,
                        totalPages: pages.count
                    ) {
                        // Guard against multiple triggers
                        guard !showPersonalizationModal else { return }
                        
                        if currentPage == pages.count - 1 {
                            withAnimation {
                                showPersonalizationModal = true
                            }
                        } else {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                    }
                }
                .overlay {
                    if showPersonalizationModal {
                        PersonalizationModal {
                            withAnimation {
                                showPersonalizationModal = false
                                showPersonalizationFlow = true
                            }
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                }
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: PageData
    
    var body: some View {
        VStack(spacing: 25) {
            Image(page.image)
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 20)
            
            VStack(spacing: 25) {
                StyledTitle(text: page.title, blackParts: page.blackParts, icon: page.titleIcon)
                
                Text(page.subtitle)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.secondaryTextColor.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            .padding(.bottom, 27)
        }
    }
}

struct StyledTitle: View {
    let text: String
    let blackParts: [String]
    let icon: String?
    
    var body: some View {
        // More robust splitting that preserves newlines and handles whitespace
        let tokens = text.components(separatedBy: .whitespaces)
        
        let composed: Text = tokens.reduce(Text("")) { (result, token) -> Text in
            let parts = token.components(separatedBy: "\n")
            
            var tokenText = Text("")
            for (index, part) in parts.enumerated() {
                if !part.isEmpty {
                    // Cleaner keyword matching using trimming for BOTH sides (case-insensitive)
                    let cleanPart = part.trimmingCharacters(in: .punctuationCharacters)
                    let isBlack = blackParts.map { $0.lowercased() }.contains(cleanPart.lowercased())
                    
                    var partText = Text(part)
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(isBlack ? .black : .black.opacity(0.3))
                    
                    if let iconName = icon {
                        if (iconName == "onb_icon1" && cleanPart.lowercased() == "habits") ||
                           (iconName == "onb_icon2" && cleanPart.lowercased() == "ai") ||
                           (iconName == "onb_icon3" && cleanPart.lowercased() == "rules") {
                            partText = partText + Text(" ") + Text(Image(iconName))
                                .baselineOffset(-2)
                        }
                    }
                    tokenText = tokenText + partText
                }
                
                if index < parts.count - 1 {
                    tokenText = tokenText + Text("\n")
                }
            }
            
            // Add a space after the token (unless it's the last one)
            return result + tokenText + (token == tokens.last ? Text("") : Text(" "))
        }
        
        return Group {
            composed
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 40)
        .lineSpacing(-2)
    }
}



#Preview {
    OnboardingView(isPresented: .constant(true))
}
