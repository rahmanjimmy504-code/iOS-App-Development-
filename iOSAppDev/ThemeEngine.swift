import SwiftUI

struct ThemePreset: Identifiable, Hashable {
    let id: String
    let name: String
    let colors: [Color]
    let isDark: Bool
    init(id: String, name: String, colors: [Color], isDark: Bool = true) {
        self.id = id; self.name = name; self.colors = colors; self.isDark = isDark
    }
    static let all: [ThemePreset] = [
        ThemePreset(id: "Midnight Aurora", name: "Midnight Aurora",
                    colors: [Color(hex: "#0f172a"), Color(hex: "#312e81"), Color(hex: "#5EEAD4")]),
        ThemePreset(id: "Sunset Ember", name: "Sunset Ember",
                    colors: [Color(hex: "#1f1147"), Color(hex: "#ff6a3d"), Color(hex: "#ffd166")]),
        ThemePreset(id: "Cyber Mint", name: "Cyber Mint",
                    colors: [Color(hex: "#02111b"), Color(hex: "#0a3d3a"), Color(hex: "#2dd4bf")]),
        ThemePreset(id: "Warm Paper", name: "Warm Paper",
                    colors: [Color(hex: "#fdf6e3"), Color(hex: "#e7d8b1"), Color(hex: "#b45309")], isDark: false),
        ThemePreset(id: "Monochrome Noir", name: "Monochrome Noir",
                    colors: [Color(hex: "#000000"), Color(hex: "#171717"), Color(hex: "#f5f5f5")]),
    ]
    static func named(_ name: String) -> ThemePreset {
        all.first(where: { $0.name == name }) ?? all[0]
    }
}

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 6: a = 255; r = (int >> 16) & 255; g = (int >> 8) & 255; b = int & 255
        case 8: a = (int >> 24) & 255; r = (int >> 16) & 255; g = (int >> 8) & 255; b = int & 255
        default: a = 255; r = 229; g = 231; b = 235
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

/// Animated mesh/linear background that adapts to iOS availability.
struct MeshBackground: View {
    let colors: [Color]
    var body: some View {
        if #available(iOS 18.0, *) {
            MeshGradient(width: 3, height: 3, points: [
                .init(0, 0), .init(0.5, 0), .init(1, 0),
                .init(0, 0.5), .init(0.5, 0.5), .init(1, 0.5),
                .init(0, 1), .init(0.5, 1), .init(1, 1)
            ], colors: Array(repeating: colors, count: 3).flatMap { $0 })
            .ignoresSafeArea()
        } else {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
    }
}
