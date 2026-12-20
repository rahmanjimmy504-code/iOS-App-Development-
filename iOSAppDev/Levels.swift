import UIKit

/// Where the background music for a level comes from.
/// - procedural: synthesized in-code melody (no assets, always works)
/// - bundled:    a file already in the app bundle (e.g. an NCS track you add)
/// - remote:     a streamable URL (e.g. an NCS track hosted online)
enum MusicSource: Codable {
    case procedural
    case bundled(String)
    case remote(String)
}

/// A level definition. Difficulty scales with speed, length, and turn frequency.
struct LevelDef: Identifiable, Codable {
    let id: Int
    let name: String
    let seed: UInt64
    let segmentCount: Int
    let speed: Float          // world units per second
    let turnProbability: Float
    let themeIndex: Int
    let music: MusicSource

    // MARK: - Catalog

    static let themes: [GameTheme] = [
        GameTheme(background: .black,        road: UIColor(hex: "#1b2a4a"), rail: UIColor(hex: "#5EEAD4"), line: UIColor(hex: "#5EEAD4"), accent: UIColor(hex: "#5EEAD4"), fog: UIColor(hex: "#05070f")),
        GameTheme(background: UIColor(hex: "#0b0033"), road: UIColor(hex: "#2a0a5e"), rail: UIColor(hex: "#FF4FD8"), line: UIColor(hex: "#FF4FD8"), accent: UIColor(hex: "#FF4FD8"), fog: UIColor(hex: "#0b0033")),
        GameTheme(background: UIColor(hex: "#001b1b"), road: UIColor(hex: "#06403f"), rail: UIColor(hex: "#7CFFB2"), line: UIColor(hex: "#7CFFB2"), accent: UIColor(hex: "#7CFFB2"), fog: UIColor(hex: "#001b1b")),
        GameTheme(background: UIColor(hex: "#2a0000"), road: UIColor(hex: "#5e0a0a"), rail: UIColor(hex: "#FF6B3D"), line: UIColor(hex: "#FFD23D"), accent: UIColor(hex: "#FF6B3D"), fog: UIColor(hex: "#2a0000")),
        GameTheme(background: UIColor(hex: "#10002a"), road: UIColor(hex: "#3a0a6e"), rail: UIColor(hex: "#B388FF"), line: UIColor(hex: "#80D0FF"), accent: UIColor(hex: "#B388FF"), fog: UIColor(hex: "#10002a"))
    ]

    static let levels: [LevelDef] = [
        LevelDef(id: 1, name: "First Steps",   seed: 1011, segmentCount: 26, speed: 6,  turnProbability: 0.35, themeIndex: 0, music: .procedural),
        LevelDef(id: 2, name: "Neon Drive",    seed: 2027, segmentCount: 36, speed: 8,  turnProbability: 0.45, themeIndex: 1, music: .procedural),
        LevelDef(id: 3, name: "Aurora Rush",   seed: 3041, segmentCount: 46, speed: 10, turnProbability: 0.50, themeIndex: 2, music: .procedural),
        LevelDef(id: 4, name: "Crimson Pulse", seed: 4057, segmentCount: 56, speed: 12, turnProbability: 0.55, themeIndex: 3, music: .procedural),
        LevelDef(id: 5, name: "Hyper Line",    seed: 5077, segmentCount: 68, speed: 14, turnProbability: 0.60, themeIndex: 4, music: .procedural)
    ]
}

// MARK: - UIColor hex helper

extension UIColor {
    convenience init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.hasPrefix("#") ? String(s.dropFirst()) : s
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
