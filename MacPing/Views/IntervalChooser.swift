import SwiftUI

/// Chooses how often to ping: one of the presets, or a custom number of
/// seconds, minutes or hours. With `defaultLabel`, nil means "use the default".
struct IntervalChooser: View {
    @Binding var value: TimeInterval?
    var defaultLabel: String?
    var track: Color = AppColors.ground

    private enum Choice: Hashable {
        case useDefault
        case preset(TimeInterval)
        case custom
    }

    /// Custom was picked, even if the number now matches a preset
    @State private var customChosen = false
    @State private var amount = 5
    @State private var unit = PingInterval.Unit.minutes

    private var isCustom: Bool {
        if customChosen { return true }
        guard let value else { return false }
        return !PingInterval.presets.contains(value)
    }

    var body: some View {
        HStack(spacing: 8) {
            Picker("Every", selection: choice) {
                if let defaultLabel {
                    Text(defaultLabel).tag(Choice.useDefault)
                    Divider()
                }
                ForEach(PingInterval.presets, id: \.self) { seconds in
                    Text(PingInterval.label(seconds)).tag(Choice.preset(seconds))
                }
                Divider()
                Text("Custom").tag(Choice.custom)
            }
            .labelsHidden()
            .fixedSize()
            if isCustom {
                TextField("Amount", value: amountBinding, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 56)
                    .accessibilityLabel("How many")
                PillPicker(selection: unitBinding, options: PingInterval.Unit.allCases,
                           track: track, label: \.label)
                    .frame(width: 150)
            }
            Spacer(minLength: 0)
        }
        .font(.mono(11))
        .onAppear {
            if let value, isCustom { show(value) }
        }
    }

    private var choice: Binding<Choice> {
        Binding {
            guard let value else { return .useDefault }
            return isCustom ? .custom : .preset(value)
        } set: { new in
            switch new {
            case .useDefault:
                customChosen = false
                value = nil
            case .preset(let seconds):
                customChosen = false
                value = seconds
            case .custom:
                customChosen = true
                // Start from what it was, or five minutes
                show(max(value ?? 300, 1))
                apply()
            }
        }
    }

    private var amountBinding: Binding<Int> {
        Binding { amount } set: { new in
            amount = max(1, new)
            apply()
        }
    }

    private var unitBinding: Binding<PingInterval.Unit> {
        Binding { unit } set: { new in
            unit = new
            apply()
        }
    }

    /// Shows a number of seconds in the biggest whole unit
    private func show(_ seconds: TimeInterval) {
        unit = .best(for: seconds)
        amount = max(1, Int((seconds / unit.seconds).rounded()))
    }

    private func apply() {
        let wanted = Double(amount) * unit.seconds
        let seconds = PingInterval.clamp(wanted)
        // Past a day: show the day it was cut to
        if seconds != wanted { show(seconds) }
        value = seconds
    }
}
