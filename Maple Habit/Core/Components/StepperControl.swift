import SwiftUI

struct StepperControl: View {
    @Binding var value: Int
    var step: Int = 5
    var unit: String = ""
    var minValue: Int = 1

    @State private var isEditing = false
    @State private var inputText = ""

    var body: some View {
        HStack(spacing: 40) {
            decrementButton
            valueDisplay
            incrementButton
        }
        .sheet(isPresented: $isEditing) {
            ManualInputSheet(
                value: $value,
                unit: unit,
                minValue: minValue,
                isPresented: $isEditing
            )
            .presentationDetents([.height(260)])
            .presentationDragIndicator(.hidden)
        }
    }

    private var decrementButton: some View {
        Button {
            if value > minValue {
                value = max(minValue, value - step)
            }
        } label: {
            CircleIconButton(
                systemIcon: "minus",
                bgColor: .settingsRowColor,
                iconColor: .black,
                size: 56
            )
        }
    }

    private var valueDisplay: some View {
        Button {
            inputText = "\(value)"
            isEditing = true
        } label: {
            VStack(spacing: 4) {
                Text("\(value)")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .underline(color: Color(UIColor.systemGray3))

                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(UIColor.systemGray))
                }
            }
            .frame(minWidth: 80)
        }
        .buttonStyle(.plain)
    }

    private var incrementButton: some View {
        Button {
            value += step
        } label: {
            CircleIconButton(
                systemIcon: "plus",
                bgColor: .settingsRowColor,
                iconColor: .black,
                size: 56
            )
        }
    }
}

// MARK: - Manual Input Sheet

private struct ManualInputSheet: View {
    @Binding var value: Int
    let unit: String
    let minValue: Int
    @Binding var isPresented: Bool

    @State private var inputText: String
    @FocusState private var isFocused: Bool

    init(value: Binding<Int>, unit: String, minValue: Int, isPresented: Binding<Bool>) {
        self._value = value
        self.unit = unit
        self.minValue = minValue
        self._isPresented = isPresented
        self._inputText = State(initialValue: "\(value.wrappedValue)")
    }

    private var parsedValue: Int? {
        guard let n = Int(inputText), n >= minValue else { return nil }
        return n
    }

    var body: some View {
        VStack(spacing: 0) {
            DragIndicator()
                .padding(.top, 16)
                .padding(.bottom, 20)

            Text("Enter value")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 16)

            HStack(spacing: 12) {
                TextField("0", text: $inputText)
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .font(.system(size: 40, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black)
                    .frame(width: 120)
                    .padding(.vertical, 12)
                    .background(Color(UIColor.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(UIColor.systemGray))
                }
            }
            .padding(.bottom, 24)

            FullWidthButton(title: "Save") {
                if let v = parsedValue {
                    value = v
                }
                isPresented = false
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.white)
        .onAppear { isFocused = true }
    }
}
