import SwiftUI

/// Top-level HUD that swaps overlays based on game state.
struct GameHUD: View {
    @ObservedObject var controller: GameController
    @Binding var unlocked: Int
    @Binding var showLevels: Bool

    var body: some View {
        ZStack {
            switch controller.state {
            case .menu:
                MenuOverlay(controller: controller, unlocked: $unlocked, showLevels: $showLevels)
            case .playing:
                PlayingOverlay(controller: controller)
            case .crashed:
                ResultOverlay(controller: controller, won: false)
            case .complete:
                ResultOverlay(controller: controller, won: true)
            }
        }
        // While playing, let taps fall through to the game's tap gesture.
        .allowsHitTesting(controller.state != .playing)
    }
}

// MARK: - Menu

struct MenuOverlay: View {
    @ObservedObject var controller: GameController
    @Binding var unlocked: Int
    @Binding var showLevels: Bool

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Text("LINE RUSH")
                .font(.system(size: 52, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .cyan, radius: 12)
            Text("Tap to bend the line. Miss a turn and you crash.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            VStack(spacing: 12) {
                Button { controller.start() } label: {
                    Text("PLAY  ·  \(controller.level.name)")
                        .font(.headline).frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(.cyan)
                .padding(.horizontal, 50)

                Button { showLevels = true } label: {
                    Text("Levels")
                        .font(.subheadline).frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(.white)
                .padding(.horizontal, 50)

                if controller.bestScore > 0 {
                    Text("Best: \(controller.bestScore)")
                        .font(.caption).foregroundStyle(.white.opacity(0.6))
                }
            }
            Spacer()
            Text("Music: original synth (NCS-ready — drop in a track in AudioEngine)")
                .font(.caption2).foregroundStyle(.white.opacity(0.4))
                .padding(.bottom, 16)
        }
    }
}

// MARK: - Playing HUD (non-interactive so all taps drive the game)

struct PlayingOverlay: View {
    @ObservedObject var controller: GameController

    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(controller.level.name).font(.headline).foregroundStyle(.white)
                    Text("Score \(controller.score)").font(.subheadline).foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Text("\(Int(controller.progress * 100))%").font(.headline).foregroundStyle(.white)
            }
            .padding(.horizontal, 20).padding(.top, 14)

            GeometryReader { geo in
                Capsule().fill(.white.opacity(0.15))
                    .overlay(alignment: .leading) {
                        Capsule().fill(.cyan)
                            .frame(width: geo.size.width * CGFloat(controller.progress))
                    }
            }
            .frame(height: 8)
            .padding(.horizontal, 20)

            Spacer()
            Text("TAP to turn").font(.caption).foregroundStyle(.white.opacity(0.35))
                .padding(.bottom, 24)
        }
    }
}

// MARK: - Result (crash / complete)

struct ResultOverlay: View {
    @ObservedObject var controller: GameController
    let won: Bool

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Text(controller.message)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(won ? .green : .red)
            Text("Score \(controller.score)   ·   Best \(controller.bestScore)")
                .font(.subheadline).foregroundStyle(.white.opacity(0.85))
            VStack(spacing: 12) {
                Button { controller.start() } label: {
                    Text("RETRY").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).tint(won ? .green : .red)
                .padding(.horizontal, 60)

                Button { controller.goToMenu() } label: {
                    Text("Menu").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(.white)
                .padding(.horizontal, 60)
            }
            Spacer()
        }
    }
}

// MARK: - Level select

struct LevelSelect: View {
    @ObservedObject var controller: GameController
    @Binding var unlocked: Int
    @Binding var showLevels: Bool

    var body: some View {
        NavigationStack {
            List {
                ForEach(LevelDef.levels) { lvl in
                    let isUnlocked = lvl.id <= unlocked
                    Button {
                        controller.load(level: lvl)
                        showLevels = false
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(lvl.name).font(.headline)
                                Text("Speed \(Int(lvl.speed)) · \(lvl.segmentCount) segments")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !isUnlocked { Image(systemName: "lock.fill").foregroundStyle(.secondary) }
                        }
                    }
                    .disabled(!isUnlocked)
                }
            }
            .navigationTitle("Levels")
            .toolbar {
                Button("Done") { showLevels = false }
            }
        }
    }
}
