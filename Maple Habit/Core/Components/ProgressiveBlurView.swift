import SwiftUI

// MARK: - Progressive Blur UIKit View
final class ProgressiveBlurUIView: UIView {

    enum Direction { case top, bottom }

    var direction: Direction = .top { didSet { setNeedsLayout() } }
    var blurStyle: UIBlurEffect.Style = .systemMaterial { didSet { updateEffect() } }

    private let blurView = UIVisualEffectView()
    private let gradientMask = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        isUserInteractionEnabled = false
        blurView.effect = UIBlurEffect(style: blurStyle)
        addSubview(blurView)
        blurView.layer.mask = gradientMask
    }

    private func updateEffect() {
        blurView.effect = UIBlurEffect(style: blurStyle)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        blurView.frame = bounds
        gradientMask.frame = bounds

        let opaque = UIColor.white.cgColor
        let clear  = UIColor.clear.cgColor

        switch direction {
        case .top:
            gradientMask.colors     = [opaque, opaque, clear]
            gradientMask.locations  = [0.0, 0.55, 1.0]
        case .bottom:
            gradientMask.colors     = [clear, opaque, opaque]
            gradientMask.locations  = [0.0, 0.45, 1.0]
        }

        gradientMask.startPoint = CGPoint(x: 0.5, y: 0)
        gradientMask.endPoint   = CGPoint(x: 0.5, y: 1)
    }
}

// MARK: - SwiftUI Wrapper

struct ProgressiveBlurView: UIViewRepresentable {

    enum BlurDirection { case top, bottom }

    var direction: BlurDirection
    var blurStyle: UIBlurEffect.Style = .systemMaterial

    func makeUIView(context: Context) -> ProgressiveBlurUIView {
        let v = ProgressiveBlurUIView()
        v.direction = direction == .top ? .top : .bottom
        v.blurStyle = blurStyle
        return v
    }

    func updateUIView(_ uiView: ProgressiveBlurUIView, context: Context) {
        uiView.direction = direction == .top ? .top : .bottom
        uiView.blurStyle = blurStyle
    }
}
