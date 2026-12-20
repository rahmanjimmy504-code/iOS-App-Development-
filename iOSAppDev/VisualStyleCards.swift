import SwiftUI

/// Renders a ChronoItem using its chosen visual style with live 1s ticks.
struct ChronoCardView: View {
    let item: ChronoItem
    var body: some View {
        switch item.visualStyle {
        case .minimalCard: MinimalCard(item: item)
        case .circularRing: CircularRingCard(item: item)
        case .flipClock: FlipClockCard(item: item)
        case .liquidProgress: LiquidProgressCard(item: item)
        case .dotMatrix: DotMatrixCard(item: item)
        }
    }
}

private func accent(for item: ChronoItem) -> Color { Color(hex: item.accentHex) }
private func palette(for item: ChronoItem) -> [Color] { ThemePreset.named(item.themePreset).colors }
private func timeFont(for item: ChronoItem, size: CGFloat) -> Font {
    .system(size: size, design: item.fontDesign.fontDesign)
}

struct MinimalCard: View {
    let item: ChronoItem
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
            VStack(spacing: 6) {
                Text(item.emojiOrSymbol).font(.system(size: 28))
                Text(item.formatted(using: item.displayUnits))
                    .font(timeFont(for: item, size: 34)).fontWeight(.semibold)
                    .contentTransition(.numericText())
                Text(item.title).font(.footnote).foregroundStyle(.secondary)
            }
            .foregroundStyle(accent(for: item))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct CircularRingCard: View {
    let item: ChronoItem
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                let frac = item.mode == .eventCountdown ? 1 : item.progress
                ZStack {
                    Circle().stroke(lineWidth: size * 0.08).foregroundStyle(.quaternary)
                    Circle().trim(from: 0, to: frac)
                        .stroke(LinearGradient(colors: palette(for: item), startPoint: .top, endPoint: .bottom),
                                style: StrokeStyle(lineWidth: size * 0.08, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 4) {
                        Text(item.emojiOrSymbol).font(.system(size: size * 0.13))
                        Text(item.formatted(using: item.displayUnits))
                            .font(timeFont(for: item, size: size * 0.15)).fontWeight(.semibold)
                            .contentTransition(.numericText())
                    }
                }.frame(width: size, height: size)
            }
        }
    }
}

struct FlipClockCard: View {
    let item: ChronoItem
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
            VStack(spacing: 8) {
                Text(item.emojiOrSymbol).font(.system(size: 24))
                Text(item.formatted(using: .hoursMinsSecs))
                    .font(timeFont(for: item, size: 40)).fontWeight(.bold)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 14).fill(.black.opacity(0.35)))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(accent(for: item), lineWidth: 2))
                    .contentTransition(.numericText())
                Text(item.title).font(.footnote).foregroundStyle(.secondary)
            }
            .foregroundStyle(accent(for: item))
        }
    }
}

struct LiquidProgressCard: View {
    let item: ChronoItem
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
            let frac = item.mode == .eventCountdown ? 1 : item.progress
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 22).fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 22)
                    .fill(LinearGradient(colors: palette(for: item), startPoint: .bottom, endPoint: .top))
                    .frame(height: max(0, min(1, frac)) * 200)
                VStack {
                    Text(item.emojiOrSymbol).font(.system(size: 26))
                    Text(item.formatted(using: item.displayUnits))
                        .font(timeFont(for: item, size: 30)).fontWeight(.semibold)
                        .contentTransition(.numericText())
                }.foregroundStyle(accent(for: item))
            }
            .frame(height: 200).clipped()
        }
    }
}

struct DotMatrixCard: View {
    let item: ChronoItem
    private let columns = 10
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { _ in
            let frac = item.mode == .eventCountdown ? 1 : item.progress
            let lit = Int(frac * Double(columns * 5))
            VStack {
                Text(item.emojiOrSymbol).font(.system(size: 22))
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columns), spacing: 6) {
                    ForEach(0..<(columns * 5), id: \.self) { i in
                        Circle().fill(i < lit ? accent(for: item) : Color.gray.opacity(0.25))
                            .frame(width: 10, height: 10)
                    }
                }.padding(.horizontal, 8)
                Text(item.formatted(using: item.displayUnits))
                    .font(timeFont(for: item, size: 22)).fontWeight(.semibold)
                    .contentTransition(.numericText())
            }.foregroundStyle(accent(for: item))
        }
    }
}
