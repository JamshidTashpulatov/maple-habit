import SwiftUI
import UIKit

struct IconSelectorView: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: Color
    @Binding var isPresented: Bool
    var onShowPicker: () -> Void
    
    @State private var query: String = ""
    
    private struct SymbolOption: Identifiable {
        let id = UUID()
        let name: String
        let keywords: [String]
    }
    
    // Top ~100 commonly useful SF Symbols (prefer fill variants)
    private let symbolOptions: [SymbolOption] = [
        .init(name: "book.fill", keywords: ["read", "reading", "book", "study"]),
        .init(name: "bookmark.fill", keywords: ["save", "bookmark"]),
        .init(name: "pencil.and.outline", keywords: ["journal", "write", "writing", "note"]),
        .init(name: "note.text", keywords: ["note", "review", "plan"]),
        .init(name: "checklist", keywords: ["plan", "todo", "tasks", "review"]),
        .init(name: "calendar.circle.fill", keywords: ["calendar", "date"]),
        .init(name: "clock.fill", keywords: ["time", "timer"]),
        .init(name: "timer.circle.fill", keywords: ["timer", "deep work", "focus"]),
        .init(name: "brain.head.profile", keywords: ["meditate", "mind", "mindfulness"]),
        .init(name: "sparkles", keywords: ["clean", "tidy", "space"]),
        .init(name: "drop.fill", keywords: ["water", "drink", "hydration"]),
        .init(name: "leaf.fill", keywords: ["habit", "nature", "green"]),
        .init(name: "flame.fill", keywords: ["streak", "fire", "energy"]),
        .init(name: "bolt.fill", keywords: ["energy", "streak"]),
        .init(name: "bed.double.fill", keywords: ["sleep", "bed", "rest"]),
        .init(name: "moon.stars.fill", keywords: ["sleep", "night"]),
        .init(name: "sunrise.fill", keywords: ["wake", "morning"]),
        .init(name: "figure.walk.circle.fill", keywords: ["walk", "steps", "move"]),
        .init(name: "figure.run.circle.fill", keywords: ["run", "exercise"]),
        .init(name: "figure.strengthtraining.traditional.circle.fill", keywords: ["exercise", "workout", "gym"]),
        .init(name: "bicycle.circle.fill", keywords: ["bike", "cycling"]),
        .init(name: "dumbbell.fill", keywords: ["workout", "exercise", "gym"]),
        .init(name: "heart.fill", keywords: ["health", "heart"]),
        .init(name: "lungs.fill", keywords: ["breathing", "health"]),
        .init(name: "hare.fill", keywords: ["fast", "run"]),
        .init(name: "tortoise.fill", keywords: ["slow", "steady"]),
        .init(name: "headphones.circle.fill", keywords: ["podcast", "music", "listen"]),
        .init(name: "mic.fill", keywords: ["podcast", "record"]),
        .init(name: "music.note", keywords: ["music", "listen"]),
        .init(name: "globe.americas.fill", keywords: ["english", "language", "learn"]),
        .init(name: "graduationcap.fill", keywords: ["learn", "study"]),
        .init(name: "lightbulb.fill", keywords: ["idea", "learn"]),
        .init(name: "hammer.fill", keywords: ["practice", "skill", "build"]),
        .init(name: "wrench.and.screwdriver.fill", keywords: ["skill", "tools"]),
        .init(name: "briefcase.fill", keywords: ["work", "deep work"]),
        .init(name: "paperplane.fill", keywords: ["send", "launch"]),
        .init(name: "ellipsis.bubble.fill", keywords: ["chat", "talk"]),
        .init(name: "phone.fill", keywords: ["call", "phone"]),
        .init(name: "iphone.slash.circle.fill", keywords: ["no phone", "no social", "focus"]),
        .init(name: "nosign", keywords: ["no", "stop", "no sugar"]),
        .init(name: "cube.fill", keywords: ["practice", "skill"]),
        .init(name: "paintbrush.fill", keywords: ["art", "creative"]),
        .init(name: "camera.fill", keywords: ["photo"]),
        .init(name: "fork.knife.circle.fill", keywords: ["food", "diet"]),
        .init(name: "cup.and.saucer.fill", keywords: ["coffee", "tea"]),
        .init(name: "car.fill", keywords: ["drive"]),
        .init(name: "tram.fill", keywords: ["commute"]),
        .init(name: "airplane.circle.fill", keywords: ["travel"]),
        .init(name: "house.fill", keywords: ["home"]),
        .init(name: "trash.fill", keywords: ["clean"]),
        .init(name: "broom.fill", keywords: ["clean", "space"]),
        .init(name: "washer.fill", keywords: ["laundry"]),
        .init(name: "cart.fill", keywords: ["shopping"]),
        .init(name: "creditcard.fill", keywords: ["finance"]),
        .init(name: "banknote.fill", keywords: ["money", "finance"]),
        .init(name: "chart.bar.fill", keywords: ["stats", "progress"]),
        .init(name: "chart.line.uptrend.xyaxis", keywords: ["progress", "growth"]),
        .init(name: "target", keywords: ["goal", "target"]),
        .init(name: "flag.fill", keywords: ["goal"]),
        .init(name: "star.fill", keywords: ["favorite", "goal"]),
        .init(name: "bell.fill", keywords: ["reminder", "notification"]),
        .init(name: "location.fill", keywords: ["location"]),
        .init(name: "map.fill", keywords: ["map"]),
        .init(name: "shield.fill", keywords: ["security"]),
        .init(name: "lock.fill", keywords: ["lock"]),
        .init(name: "checkmark.circle.fill", keywords: ["done", "complete"]),
        .init(name: "xmark.circle.fill", keywords: ["missed", "fail"]),
        .init(name: "exclamationmark.triangle.fill", keywords: ["warning"]),
        .init(name: "person.fill", keywords: ["self"]),
        .init(name: "person.2.fill", keywords: ["friends", "family"]),
        .init(name: "hands.sparkles.fill", keywords: ["gratitude", "self care"]),
        .init(name: "hand.thumbsup.fill", keywords: ["good", "like"]),
        .init(name: "quote.bubble.fill", keywords: ["journal", "thoughts"]),
        .init(name: "doc.text.fill", keywords: ["document", "notes"]),
        .init(name: "envelope.fill", keywords: ["email"]),
        .init(name: "wifi", keywords: ["internet"]),
        .init(name: "bolt.circle.fill", keywords: ["energy"]),
        .init(name: "flame.circle.fill", keywords: ["streak"]),
        .init(name: "drop.circle.fill", keywords: ["water"]),
        .init(name: "leaf.circle.fill", keywords: ["habit"]),
        .init(name: "eye.slash.fill", keywords: ["focus", "no social"]),
        .init(name: "square.and.pencil", keywords: ["write", "journal"]),
        .init(name: "text.book.closed.fill", keywords: ["read", "book"]),
        .init(name: "books.vertical.fill", keywords: ["read", "study"]),
        .init(name: "person.fill.checkmark", keywords: ["routine", "habit"]),
        .init(name: "figure.mind.and.body", keywords: ["meditate", "yoga"]),
        .init(name: "figure.yoga", keywords: ["yoga", "stretch"]),
        .init(name: "figure.cooldown", keywords: ["stretch", "cooldown"]),
        .init(name: "figure.hiking", keywords: ["walk", "hike"]),
        .init(name: "shoe.fill", keywords: ["walk", "run"]),
        .init(name: "mappin.and.ellipse", keywords: ["location", "walk"]),
        .init(name: "sun.max.fill", keywords: ["morning", "sun"]),
        .init(name: "cloud.moon.fill", keywords: ["night"]),
        .init(name: "zzz", keywords: ["sleep"]),
        .init(name: "cup.and.saucer.fill", keywords: ["drink"]),
        .init(name: "waterbottle.fill", keywords: ["water"]),
        .init(name: "fork.knife", keywords: ["diet"]),
        .init(name: "carrot.fill", keywords: ["healthy", "diet"]),
        .init(name: "pill.fill", keywords: ["health"]),
        .init(name: "stethoscope", keywords: ["health"]),
        .init(name: "waveform.path.ecg", keywords: ["health"]),
        .init(name: "scalemass.fill", keywords: ["weight"]),
        .init(name: "figure.rower", keywords: ["exercise"]),
        .init(name: "figure.core.training", keywords: ["exercise"]),
        .init(name: "figure.pilates", keywords: ["exercise"]),
        .init(name: "gamecontroller.fill", keywords: ["games"]),
        .init(name: "tv.fill", keywords: ["screen"]),
        .init(name: "headphones", keywords: ["listen"]),
        .init(name: "speaker.wave.2.fill", keywords: ["audio"]),
        .init(name: "bubble.left.and.bubble.right.fill", keywords: ["social"]),
        .init(name: "wifi.slash", keywords: ["offline", "no internet"]),
        .init(name: "square.grid.2x2.fill", keywords: ["apps", "social media"])
    ]

    private let colorPresets: [Color] = [
        Color.defaultHabitColor,
        Color.iconBlack,
        Color.selectedDateColor,
        Color.iconSteelBlue,
        Color.tintGreenColor,
        Color.iconHotPink,
        Color.iconOrange,
        Color.iconViolet,
    ]

    var body: some View {
        VStack(spacing: 0) {

            ZStack {
                Text("Select icon")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image("xmark")
                            .frame(width: 44, height: 44)
                            .background(Color.xmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image("checkmarkwhite")
                            .frame(width: 44, height: 44)
                            .background(Color.checkmarkBgColor)
                            .cornerRadius(100)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)

                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 20)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [selectedColor.opacity(0.7), selectedColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 91, height: 91)
                .shadow(color: selectedColor.opacity(0.4), radius: 12, y: 6)
                .overlay {
                    iconPreview(name: selectedIcon)
                }
                .padding(.bottom, 31)

            searchField
                .padding(.horizontal, 24)
                .padding(.bottom, 12)

            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 16) {
                    ForEach(filteredSymbols) { symbol in
                        Button {
                            selectedIcon = symbol.name
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(selectedIcon == symbol.name ? selectedColor : Color(UIColor.systemGray5))
                                    .frame(width: 52, height: 52)
                                Image(systemName: symbol.name)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(selectedIcon == symbol.name ? .white : Color(UIColor.systemGray))
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 340)

            ColorPickerRow(
                selectedColor: $selectedColor,
                presets: colorPresets.map { ($0, String(describing: $0)) },
                onShowPicker: onShowPicker
            )
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
    }
    
    private var filteredSymbols: [SymbolOption] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return symbolOptions }
        return symbolOptions.filter { opt in
            opt.name.lowercased().contains(q) || opt.keywords.contains(where: { $0.lowercased().contains(q) })
        }
    }
    
    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color(UIColor.systemGray2))
            TextField("Search icons (e.g. Reading)", text: $query)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color(UIColor.systemGray6))
        .clipShape(Capsule())
    }
    
    @ViewBuilder
    private func iconPreview(name: String) -> some View {
        if UIImage(systemName: name) != nil {
            Image(systemName: name)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.white)
        } else {
            Image(name)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    IconSelectorView(selectedIcon: .constant("icon-moon"), selectedColor: .constant(.black), isPresented: .constant(true), onShowPicker: {})
        .background(.black)
}
