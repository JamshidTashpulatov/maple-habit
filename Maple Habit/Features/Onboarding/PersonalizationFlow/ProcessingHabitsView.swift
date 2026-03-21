import SwiftUI

struct ProcessingHabitsView: View {
    let onComplete: () -> Void
    @State private var progress: Double = 0
    @State private var phase = 0 // For text variation
    
    let phases = [
        "Analyzing your vibe...",
        "Selecting best match...",
        "Crafting your habits...",
        "Almost there..."
    ]
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 40) {
                // Animation area
                GifView(name: "loading")
                    .frame(width: 80, height: 80)
                    .padding(.top, 40)
                
                VStack(spacing: 16) {
                    Text("Generating your\npersonalized habits")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                    
                    Text(phases[phase])
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.gray)
                        .transition(.opacity)
                        .id(phase)
                }
                .padding(.bottom, 50)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 32))
            .padding(.horizontal, 20)
            .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: -10)
            .padding(.bottom, 36)
        }
        .onAppear {
            startGeneration()
        }
    }
    
    func startGeneration() {
        // Simple progress simulation
        withAnimation(.linear(duration: 3.5)) {
            progress = 1.0
        }
        
        // Cycle through phases
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { timer in
            withAnimation {
                if phase < phases.count - 1 {
                    phase += 1
                } else {
                    timer.invalidate()
                    onComplete()
                }
            }
        }
    }
}

#Preview {
    ProcessingHabitsView(onComplete: {})
}
