import SwiftUI

enum HabitStatsViewState {
    case main
    case customize
    case share
}

struct HabitStatsShareView: View {
    let habit: HabitModel
    let viewModel: HabitListViewModel

    @Environment(\.dismiss) var dismiss

    @State private var viewState: HabitStatsViewState = .main
    @State private var selectedColor: Color
    @State private var rayOriginY: CGFloat = 0
    @State private var showColorPicker = false

    @State private var showingAlert = false
    @State private var alertMessage = ""

    init(habit: HabitModel, viewModel: HabitListViewModel) {
        self.habit = habit
        self.viewModel = viewModel
        self._selectedColor = State(initialValue: habit.iconColor)
    }

    var daysFinished: Int {
        viewModel.totalCompletedDays(for: habit)
    }
    var consistencyPercentage: Int {
        viewModel.completionPercentage(for: habit) 
    }
    var longestStreak: Int {
        daysFinished 
    }
    var bestMonthDays: Int {
        daysFinished
    }

    private var consistencyStrengthLabel: String {
        switch consistencyPercentage {
        case 0...20: return "Weak"
        case 21...50: return "Moderate"
        case 51...80: return "Strong"
        case 81...100: return "Elite"
        default: return "Weak"
        }
    }

    var body: some View {
        ZStack {

            if viewState == .main {
                LinearGradient(colors: [selectedColor.opacity(0.8), selectedColor, selectedColor], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                GeometryReader { geo in
                    let size = max(geo.size.width, geo.size.height) * 2.8
                    let cy = rayOriginY > 0 ? rayOriginY : geo.size.height * 0.32
                    StarburstShape(rays: 32)
                        .fill(Color.white.opacity(0.12))
                        .frame(width: size, height: size)
                        .position(x: geo.size.width / 2, y: cy)
                }
                .ignoresSafeArea()
            } else {
                Color.white.ignoresSafeArea()
            }

            VStack(spacing: 0) {

                if viewState != .main {
                    topNavigationBar
                }

                Spacer()

                mainCard
                    .scaleEffect(viewState == .main ? 1.0 : 0.8)
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewState)

                bottomControls
            }

            if viewState == .main {
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            dismiss()
                        }) {
                            Image("xmark")
                                .renderingMode(.template)
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.05))
                                .clipShape(Circle())
                        }
                    }
                    .padding(24)
                    Spacer()
                }
            }
            
            if showColorPicker {
                OverlaySheet(isPresented: $showColorPicker) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Colors")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                            Spacer()
                            CloseButton {
                                showColorPicker = false
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .padding(.bottom, 16)

                        NativeColorPicker(color: $selectedColor)
                            .frame(height: 400)
                            .padding(.bottom, 16)
                    }
                }
                .zIndex(100)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewState)
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Success"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Subviews

    private var topNavigationBar: some View {
        HStack {
            Button(action: {
                viewState = .main
            }) {
                Image("xmark")
                    .renderingMode(.template)
                    .foregroundColor(.black.opacity(0.86))
                    .padding(12)
                    .background(Color.xmarkBgColor)
                    .clipShape(Circle())
            }

            Spacer()

            Text(viewState == .customize ? "Customize color" : "Share")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)

            Spacer()

            Button(action: {
                viewState = .main 
            }) {
                Image("checkmark-custom")
                    .renderingMode(.template)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.checkmarkBgColor)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, ((UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.safeAreaInsets.top ?? 44))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var mainCard: some View {
        ZStack {

            if viewState != .main {
                LinearGradient(colors: [selectedColor.opacity(0.8), selectedColor, selectedColor], startPoint: .top, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))

                GeometryReader { geo in
                    let size = max(geo.size.width, geo.size.height) * 2.5
                    let centerY = geo.size.height * 0.36
                    StarburstShape(rays: 32)
                        .fill(Color.white.opacity(0.14))
                        .frame(width: size, height: size)
                        .position(x: geo.size.width / 2, y: centerY)
                }
                .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            }

            VStack {
                Spacer()

                VStack(spacing: 0) {
                    Text("Building habit for")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)

                    Text3D(text: "\(daysFinished)", color: selectedColor, depth: 8)
                        .padding(.vertical, 0)
                        .background(
                            GeometryReader { proxy in
                                Color.clear
                                    .onAppear {
                                        let frame = proxy.frame(in: .global)
                                        rayOriginY = frame.midY
                                    }
                                    .onChange(of: proxy.frame(in: .global).midY) { newY in
                                        rayOriginY = newY
                                    }
                            }
                        )

                    Text("Days")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .offset(y: -12)
                }

                Spacer()

                statsCards

                attributionRow
                    .padding(.bottom, viewState == .main ? 20 : 24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: viewState == .main ? .infinity : 600)
        .clipShape(
            RoundedRectangle(cornerRadius: viewState == .main ? 0 : 40, style: .continuous)
        )
    }

    private var statsCards: some View {
        VStack(spacing: 12) {
            consistencyCard

            HStack(spacing: 12) {
                longestStreakCard
                bestMonthCard
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .padding(.top, 24)
        .background(
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [selectedColor.opacity(0), selectedColor],
                    startPoint: .top,
                    endPoint: .init(x: 0.5, y: 0.4)
                )
            }
        )
    }

    private var consistencyCard: some View {
        GlassStatCard(bgColor: selectedColor) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 5) {
                    Image("icon-dumbbell")
                        .renderingMode(.template)
                        .frame(width: 18, height: 18)
                    Text("Consistency strength")
                    Spacer()
                    Text(consistencyStrengthLabel) 
                        .font(.system(size: 12, weight: .black))
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)

                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(consistencyPercentage)")
                        .font(.system(size: 27, weight: .black))
                    Text("%")
                        .font(.system(size: 10.5, weight: .black))
                }
                .foregroundColor(.white)

                consistencyProgressBar
            }
        }
    }

    private var consistencyProgressBar: some View {
        let totalSegments = 14
        let filledCount = Int(CGFloat(max(0, min(100, consistencyPercentage))) / 100.0 * CGFloat(totalSegments))
        let halfFilled = filledCount / 2
        return HStack(spacing: 4) {
            ForEach(0..<totalSegments, id: \.self) { index in
                if index < filledCount {

                    let opacity: CGFloat = index < halfFilled
                        ? (halfFilled > 0 ? 0.08 + (CGFloat(index) / CGFloat(halfFilled)) * 0.92 : 1.0)
                        : 1.0
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(opacity))
                        .frame(height: 10)
                } else {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.18))
                        .frame(height: 10)
                }
            }
        }
    }

    private var longestStreakCard: some View {
        GlassStatCard(bgColor: selectedColor) {
            HStack(spacing: 6) {
                Image("icon-fire")
                    .renderingMode(.template)
                Text("Longest Streaks")
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(.white)

            Text("\(longestStreak)")
                .font(.system(size: 27, weight: .black))
                .foregroundColor(.white)
        }
    }

    private var bestMonthCard: some View {
        GlassStatCard(bgColor: selectedColor) {
            HStack(spacing: 6) {
                Image("calendar")
                    .renderingMode(.template)
                Text("Best month")
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)

            Text("\(bestMonthDays)")
                .font(.system(size: 27, weight: .black))
                .foregroundColor(.white)
        }
    }

    @ViewBuilder
    private var bottomControls: some View {
        if viewState == .main {
            mainBottomControls
        } else if viewState == .customize {
            customizeBottomControls
        } else if viewState == .share {
            shareBottomControls
        }
    }

    private var mainBottomControls: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                Button(action: {
                    viewState = .share
                }) {
                    HStack {
                        Image("share")
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 24, height: 24)
                        Text("Share")
                    }
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(selectedColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .clipShape(Capsule())
                }

                Button(action: {
                    viewState = .customize
                }) {
                    HStack {
                        Image("clipboard")
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 24, height: 24)
                        Text("Customize")
                    }
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(
            selectedColor
                .ignoresSafeArea(edges: .bottom)
        )
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var customizeBottomControls: some View {
        ColorPickerRow(selectedColor: $selectedColor, presets: Color.habitColorPresets) {
            showColorPicker = true
        }
        .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private let shareOptions: [(String, String, Color)] = [
        ("Download", "download", .green),
        ("Copy", "copylink", .gray),
        ("Instagram", "instagram", .purple),
        ("Tiktok", "tiktok", .black),
        ("Telegram", "telegram", .blue),
        ("Whatsapp", "whatsapp", .green)
    ]

    private var shareBottomControls: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 24) {
                ForEach(shareOptions, id: \.0) { option in
                    Button {
                        handleShareOption(option.0)
                    } label: {
                        VStack(spacing: 8) {
                            Image(option.1)
                                .resizable()
                                .frame(width: 50, height: 50)
                                .foregroundColor(option.2)
                            Text(option.0)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.black)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
        }
        .frame(height: 100)
        .padding(.bottom, 16)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    @MainActor
    private func handleShareOption(_ optionName: String) {
        guard let image = renderImage() else { return }

        switch optionName {
        case "Download":
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            alertMessage = "Image saved to Photos!"
            showingAlert = true
        case "Copy":
            UIPasteboard.general.image = image
            alertMessage = "Image copied to clipboard!"
            showingAlert = true
        case "Instagram":
            shareToInstagram(image: image)
        case "Tiktok":
            shareToTikTok(image: image)
        case "Whatsapp":
            shareToWhatsApp(image: image)
        case "Telegram":
            shareToTelegram(image: image)
        default:
            presentShareSheet(items: [image, "Check out my habit stats!"])
        }
    }

    private func shareToInstagram(image: ImageType) {

        guard let url = URL(string: "instagram-stories://share?source_application=maplehabit") else {
            presentShareSheet(items: [image])
            return
        }

        if UIApplication.shared.canOpenURL(url) {
            guard let imageData = image.pngData() else { return }
            let pasteboardItems: [String: Any] = [
                "com.instagram.sharedSticker.backgroundImage": imageData,
                "com.instagram.sharedSticker.backgroundTopColor": selectedColor.toHex() ?? "#FFFFFF",
                "com.instagram.sharedSticker.backgroundBottomColor": selectedColor.toHex() ?? "#FFFFFF"
            ]

            UIPasteboard.general.setItems([pasteboardItems], options: [.expirationDate: Date().addingTimeInterval(60 * 5)])
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else {

            presentShareSheet(items: [image])
        }
    }

    private func shareToWhatsApp(image: ImageType) {

        UIPasteboard.general.image = image

        if let url = URL(string: "whatsapp://send?text=Check%20out%20my%20habit%20stats!(Image%20copied%20to%20clipboard)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            presentShareSheet(items: [image])
        }
    }

    private func shareToTikTok(image: ImageType) {
        // Save to Photos first (TikTok reads from camera roll)
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        if let url = URL(string: "tiktok://"),
           UIApplication.shared.canOpenURL(url) {
            alertMessage = "Image saved! Opening TikTok..."
            showingAlert = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                UIApplication.shared.open(url)
            }
        } else {
            presentShareSheet(items: [image])
        }
    }

    private func shareToTelegram(image: ImageType) {
        UIPasteboard.general.image = image
        if let url = URL(string: "tg://msg?text=Check%20out%20my%20habit%20stats!(Image%20copied%20to%20clipboard)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            presentShareSheet(items: [image])
        }
    }

    typealias ImageType = UIImage

    private func presentShareSheet(items: [Any]) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else { return }

        var controller = rootVC
        while let presented = controller.presentedViewController {
            controller = presented
        }

        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        controller.present(activityVC, animated: true)
    }

    private var captureView: some View {
        ZStack {
            LinearGradient(colors: [selectedColor.opacity(0.8), selectedColor, selectedColor], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            GeometryReader { geo in
                let size = max(geo.size.width, geo.size.height) * 2.8
                let cy = geo.size.height * 0.32
                StarburstShape(rays: 32)
                    .fill(Color.white.opacity(0.12))
                    .frame(width: size, height: size)
                    .position(x: geo.size.width / 2, y: cy)
            }
            .ignoresSafeArea()

            VStack {
                Spacer()

                VStack(spacing: 0) {
                    Text("Building habit for")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)

                    Text3D(text: "\(daysFinished)", color: selectedColor, depth: 8)
                        .padding(.vertical, 0)

                    Text("Days")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .offset(y: -12)
                }

                Spacer()

                statsCards
                
                attributionRow
                    .padding(.top, 15)
            }
        }
        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
    }

    private var attributionRow: some View {
        HStack(spacing: 2) {
            Text("Powered by ")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            HStack(spacing: 0) {
                Image("icon")
                
                Text("Maple Habit")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
    }

    @MainActor
    private func renderImage() -> UIImage? {
        let renderer = ImageRenderer(content: captureView)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}

#Preview {
    let vm = HabitListViewModel.sample
    let habit = HabitModel(
        title: "Morning Run",
        subtitle: "30 mins",
        iconName: "icon-leaf",
        iconColor: Color.toggleGreenColor,
        isCompleted: true
    )
    return HabitStatsShareView(habit: habit, viewModel: vm)
}
