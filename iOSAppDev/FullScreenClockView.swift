import SwiftUI

/// Distraction-free "Desk / StandBy" mode: expands the chosen card,
/// keeps the screen awake, and hides chrome.
struct FullScreenClockView: View {
    let item: ChronoItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            MeshBackground(colors: ThemePreset.named(item.themePreset).colors)
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").font(.title)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }.padding()
                Spacer()
                Text(item.emojiOrSymbol).font(.system(size: 64))
                ChronoCardView(item: item).frame(height: 260)
                Text(item.title).font(.title2).foregroundStyle(.white)
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
