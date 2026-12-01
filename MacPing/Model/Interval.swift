import Foundation

/// How often a host is pinged: the choices offered, and how they're written
enum PingInterval {
    /// The choices in Settings and on a tile, before Custom
    static let presets: [TimeInterval] = [0.5, 1, 2, 5, 10, 30, 60, 300, 600, 1800]
    /// Anything outside this is brought back into it
    static let range: ClosedRange<TimeInterval> = 0.5...86_400

    /// What a custom interval is counted in
    enum Unit: String, CaseIterable, Sendable {
        case seconds, minutes, hours

        var seconds: TimeInterval {
            switch self {
            case .seconds: return 1
            case .minutes: return 60
            case .hours: return 3600
            }
        }

        var label: String {
            switch self {
            case .seconds: return "sec"
            case .minutes: return "min"
            case .hours: return "hr"
            }
        }

        /// The biggest unit that gives a whole number
        static func best(for value: TimeInterval) -> Unit {
            if value >= 3600, value.truncatingRemainder(dividingBy: 3600) == 0 { return .hours }
            if value >= 60, value.truncatingRemainder(dividingBy: 60) == 0 { return .minutes }
            return .seconds
        }
    }

    /// "500ms", "5s", "1m 30s", "5m", "2h"
    static func label(_ value: TimeInterval) -> String {
        if value < 1 { return "\(Int((value * 1000).rounded()))ms" }
        let total = Int(value.rounded())
        let hours = total / 3600, minutes = total % 3600 / 60, seconds = total % 60
        var parts: [String] = []
        if hours > 0 { parts.append("\(hours)h") }
        if minutes > 0 { parts.append("\(minutes)m") }
        if seconds > 0 || parts.isEmpty { parts.append("\(seconds)s") }
        return parts.joined(separator: " ")
    }

    static func clamp(_ value: TimeInterval) -> TimeInterval {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
