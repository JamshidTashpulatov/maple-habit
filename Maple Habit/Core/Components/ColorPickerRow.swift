import SwiftUI
import UIKit

// MARK: - Color Picker Row (reusable)

struct ColorPickerRow: View {
    @Binding var selectedColor: Color
    let presets: [(Color, String)]
    var onShowPicker: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                Button {
                    onShowPicker()
                } label: {
                    Circle()
                        .fill(
                            AngularGradient(
                                colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red],
                                center: .center
                            )
                        )
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color(UIColor.systemGray4))
                    .frame(width: 1, height: 32)

                ForEach(presets, id: \.1) { color, _ in
                    let isSelected = selectedColor == color
                    ZStack {
                        Circle()
                            .fill(isSelected ? .white : color)
                            .frame(width: 36, height: 36)
                        if isSelected {
                            Circle()
                                .strokeBorder(color, lineWidth: 9)
                                .frame(width: 36, height: 36)
                        }
                    }
                    .onTapGesture { selectedColor = color }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(0.05), radius: 11, x: 0, y: 4)
        .shadow(color: Color.black.opacity(0.05), radius: 11, x: 0, y: 4)
    }
}

// MARK: - UIColor Picker Wrapper

struct NativeColorPicker: UIViewControllerRepresentable {
    @Binding var color: Color
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIViewController(context: Context) -> UIColorPickerViewController {
        let picker = UIColorPickerViewController()
        picker.supportsAlpha = false
        picker.selectedColor = UIColor(color)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIColorPickerViewController, context: Context) {
        uiViewController.selectedColor = UIColor(color)
    }

    class Coordinator: NSObject, UIColorPickerViewControllerDelegate {
        var parent: NativeColorPicker
        init(_ parent: NativeColorPicker) { self.parent = parent }

        func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
            parent.color = Color(viewController.selectedColor)
        }

        func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
            parent.dismiss()
        }
    }
}

#Preview {
    ColorPickerRow(
        selectedColor: .constant(.white),
        presets: [
            (.red, "Red"),
            (.orange, "Orange"),
            (.yellow, "Yellow"),
            (.green, "Green"),
            (.blue, "Blue"),
            (.purple, "Purple"),
            (.pink, "Pink"),
            (.gray, "Gray"),
            (.black, "Black"),
            (.white, "White")
        ],
        onShowPicker: {}
    )
}
