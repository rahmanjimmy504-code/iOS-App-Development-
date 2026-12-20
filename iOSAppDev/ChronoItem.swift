import Foundation
import SwiftData
import SwiftUI

enum ChronoMode: String, Codable, CaseIterable, Identifiable {
    case eventCountdown, durationTimer, intervalLoop
    var id: String { rawValue }
    var label: String {
        switch self {
        case .eventCountdown: return "Event Countdown"
        case .durationTimer: return "Timer"
        case .intervalLoop: return "Interval Loop"
        }
    }
}

enum VisualStyle: String, Codable, CaseIterable, Identifiable {
    case minimalCard, circularRing, flipClock, liquidProgress, dotMatrix
    var id: String { rawValue }
    var label: String {
        switch self {
        case .minimalCard: return "Minimal Card"
        case .circularRing: return "Circular Ring"
        case .flipClock: return "Flip Clock"
        case .liquidProgress: return "Liquid Fill"
        case .dotMatrix: return "Dot Matrix"
        }
    }
}

enum FontDesignOption: String, Codable, CaseIterable, Identifiable {
    case rounded, monospaced, serif, `default`
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var fontDesign: Font.Design {
        switch self {
        case .rounded: return .rounded
        case .monospaced: return .monospaced
        case .serif: return .serif
        case .`default`: return .default
        }
    }
}

enum DisplayUnits: String, Codable, CaseIterable, Identifiable {
    case daysHoursMins, hoursMinsSecs, totalHours, percentageRemaining
    var id: String { rawValue }
    var label: String {
        switch self {
        case .daysHoursMins: return "Days · Hrs · Min"
        case .hoursMinsSecs: return "Hrs · Min · Sec"
        case .totalHours: return "Total Hours"
        case .percentageRemaining: return "% Remaining"
        }
    }
}

@Model
final class ChronoItem: Identifiable {
    var id: UUID
    var createdAt: Date
    var title: String
    var emojiOrSymbol: String
    var mode: ChronoMode
    var targetDate: Date
    var totalDurationSeconds: TimeInterval
    var remainingSeconds: TimeInterval
    var isRunning: Bool
    var lastStartedAt: Date?
    var repeatCount: Int
    var visualStyle: VisualStyle
    var themePreset: String
    var accentHex: String
    var fontDesign: FontDesignOption
    var displayUnits: DisplayUnits
    var completionSound: String
    var isPinned: Bool

    init(title: String = "New Timer",
         emojiOrSymbol: String = "⏱️",
         mode: ChronoMode = .durationTimer,
         targetDate: Date = Date().addingTimeInterval(3600),
         totalDurationSeconds: TimeInterval = 300,
         remainingSeconds: TimeInterval = 300,
         isRunning: Bool = false,
         lastStartedAt: Date? = nil,
         repeatCount: Int = 1,
         visualStyle: VisualStyle = .circularRing,
         themePreset: String = "Midnight Aurora",
         accentHex: String = "#5EEAD4",
         fontDesign: FontDesignOption = .rounded,
         displayUnits: DisplayUnits = .hoursMinsSecs,
         completionSound: String = "default",
         isPinned: Bool = false,
         createdAt: Date = Date()) {
        self.id = UUID()
        self.title = title
        self.emojiOrSymbol = emojiOrSymbol
        self.mode = mode
        self.targetDate = targetDate
        self.totalDurationSeconds = totalDurationSeconds
        self.remainingSeconds = remainingSeconds
        self.isRunning = isRunning
        self.lastStartedAt = lastStartedAt
        self.repeatCount = repeatCount
        self.visualStyle = visualStyle
        self.themePreset = themePreset
        self.accentHex = accentHex
        self.fontDesign = fontDesign
        self.displayUnits = displayUnits
        self.completionSound = completionSound
        self.isPinned = isPinned
        self.createdAt = createdAt
    }

    // MARK: - Live time logic (drift-free: derives from timestamps)
    var currentRemaining: TimeInterval {
        if mode == .eventCountdown { return max(0, targetDate.timeIntervalSinceNow) }
        if isRunning, let start = lastStartedAt {
            return max(0, remainingSeconds - Date().timeIntervalSince(start))
        }
        return max(0, remainingSeconds)
    }

    var isFinished: Bool { currentRemaining <= 0 }

    var progress: Double {
        guard totalDurationSeconds > 0 else { return 0 }
        let elapsed = totalDurationSeconds - currentRemaining
        return min(1, max(0, elapsed / totalDurationSeconds))
    }

    func start() { isRunning = true; lastStartedAt = Date() }
    func pause() { remainingSeconds = currentRemaining; isRunning = false; lastStartedAt = nil }
    func reset() { isRunning = false; lastStartedAt = nil; remainingSeconds = totalDurationSeconds }

    func formatted(using units: DisplayUnits) -> String {
        let r = currentRemaining
        switch units {
        case .daysHoursMins: return r.dhmsCompact()
        case .hoursMinsSecs: return r.hms()
        case .totalHours: return String(format: "%.1f h", r / 3600)
        case .percentageRemaining:
            let pct = totalDurationSeconds > 0 ? (r / totalDurationSeconds) * 100 : 0
            return String(format: "%.0f%%", pct)
        }
    }
}

extension TimeInterval {
    func hms() -> String {
        let t = Int(abs(self))
        return String(format: "%02d:%02d:%02d", t / 3600, (t % 3600) / 60, t % 60)
    }
    func dhmsCompact() -> String {
        let t = Int(self)
        let d = t / 86400, h = (t % 86400) / 3600, m = (t % 3600) / 60
        return d > 0 ? "\(d)d \(h)h \(m)m" : "\(h)h \(m)m"
    }
}
