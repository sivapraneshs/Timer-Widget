import SwiftUI

struct ContentView: View {
    @ObservedObject var model: CountdownModel

    var body: some View {
        VStack(spacing: 14) {
            Text(displayText)
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            if model.isFinished {
                Text("Time's up!")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            if !model.isRunning {
                HStack(spacing: 8) {
                    LabeledStepper(label: "Days", value: $model.inputDays, range: 0...999)
                    LabeledStepper(label: "Hrs", value: $model.inputHours, range: 0...23)
                    LabeledStepper(label: "Min", value: $model.inputMinutes, range: 0...59)
                    LabeledStepper(label: "Sec", value: $model.inputSeconds, range: 0...59)
                }
            }

            HStack(spacing: 10) {
                if model.isRunning {
                    Button("Pause") { model.pause() }
                } else {
                    Button("Start") { model.start() }
                        .disabled(model.totalInputSeconds == 0 && model.remaining == 0)
                }
                Button("Reset") { model.reset() }
            }
            .buttonStyle(.bordered)

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(width: 260)
    }

    private var displayText: String {
        if model.isRunning || model.isFinished || model.remaining > 0 {
            return CountdownModel.format(model.remaining)
        }
        return CountdownModel.format(model.totalInputSeconds)
    }
}

private struct LabeledStepper: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .none
        f.minimum = 0
        f.maximumFractionDigits = 0
        return f
    }()

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            HStack(spacing: 2) {
                TextField("", value: $value, formatter: Self.formatter)
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .frame(minWidth: 28)
                    .multilineTextAlignment(.trailing)
                    .onChange(of: value) { newValue in
                        let clamped = min(max(newValue, range.lowerBound), range.upperBound)
                        if clamped != newValue { value = clamped }
                    }
                Stepper("", value: $value, in: range)
                    .labelsHidden()
            }
        }
    }
}
