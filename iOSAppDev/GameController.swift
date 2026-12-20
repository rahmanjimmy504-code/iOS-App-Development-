import SceneKit
import UIKit
import Combine

enum GameState: Equatable { case menu, playing, crashed, complete }

/// Drives the whole game: owns the SceneKit scene, the track, the moving line,
/// and the per-frame simulation. SwiftUI observes the @Published fields for the HUD.
final class GameController: ObservableObject {
    @Published var state: GameState = .menu
    @Published var score: Int = 0
    @Published var progress: Float = 0
    @Published var level: LevelDef = LevelDef.levels[0]
    @Published var message: String = ""
    @Published var bestScore: Int = 0

    let scene: SCNScene
    let cameraNode: SCNNode

    private var line: LineNode
    private var trackNodes: [SCNNode] = []
    private var track: Track = Track(segments: [], nodes: [], totalLength: 0)
    private var theme: GameTheme = LevelDef.themes[0]

    private var heading = SCNVector3(0, 0, -1)
    private var pathPos = SCNVector3(0, 0, 0)
    private var segIndex = 0
    private var distRemaining: Float = 0
    private var armed = false
    private var traveled: Float = 0
    private var speed: Float = 6
    private var shake: Float = 0
    private var lastTime: TimeInterval = 0

    init() {
        theme = LevelDef.themes[0]
        (scene, cameraNode) = makeGameScene(theme: theme)
        line = LineNode(theme: theme)
        scene.rootNode.addChildNode(line.node)
        load(level: LevelDef.levels[0])
    }

    // MARK: - Lifecycle

    func load(level: LevelDef) {
        self.level = level
        self.theme = LevelDef.themes[level.themeIndex]
        scene.background.contents = theme.background
        scene.fogColor = theme.fog

        line.node.removeFromParentNode()
        line = LineNode(theme: theme)
        scene.rootNode.addChildNode(line.node)

        rebuildTrack()
        resetToStart()
        bestScore = UserDefaults.standard.integer(forKey: "best_\(level.id)")
        state = .menu
        message = level.name
    }

    func start() {
        guard state == .menu || state == .crashed || state == .complete else { return }
        resetToStart()
        state = .playing
        speed = level.speed
        lastTime = 0
        AudioEngine.shared.playMusic(source: level.music)
    }

    func goToMenu() {
        AudioEngine.shared.stopMusic()
        state = .menu
        message = level.name
    }

    // MARK: - Input

    /// Single-tap = turn. Tap on a straight section = crash; tap at a junction arms the turn.
    func handleTap() {
        guard state == .playing else { return }
        let seg = track.segments[segIndex]
        if seg.turnAtEnd == .none {
            crash()
        } else if !armed {
            armed = true
            AudioEngine.shared.sfx("turn")
            spawnTurnBurst()
        }
    }

    // MARK: - Frame loop (driven by SCNView delegate)

    func tick(time: TimeInterval) {
        if lastTime == 0 { lastTime = time }
        let dt = min(0.05, Float(time - lastTime))
        lastTime = time
        if state == .playing { update(dt) }
        updateCamera(dt)
    }

    // MARK: - Simulation

    private func update(_ dt: Float) {
        var move = speed * dt
        while move > 0, state == .playing {
            let step = min(move, distRemaining)
            pathPos = pathPos + heading * step
            traveled += step
            move -= step
            distRemaining -= step

            if distRemaining <= 0.001 {
                let seg = track.segments[segIndex]
                if seg.turnAtEnd == .none {
                    advanceSegment()
                } else if armed {
                    advanceSegment()
                } else {
                    crash()
                    break
                }
            }
        }

        line.node.position = SCNVector3(pathPos.x, 0.9, pathPos.z)
        line.node.eulerAngles.y = Float(atan2(Double(heading.x), Double(heading.z)))

        progress = totalLength > 0 ? traveled / totalLength : 0
        score = Int(traveled * 10)
    }

    private func advanceSegment() {
        segIndex += 1
        if segIndex >= track.segments.count { complete(); return }
        let next = track.segments[segIndex]
        heading = vec(next.dir)
        distRemaining = next.length
        armed = false
    }

    // MARK: - Outcomes

    private func crash() {
        guard state == .playing else { return }
        state = .crashed
        message = "Crashed!"
        shake = 1.2
        AudioEngine.shared.sfx("crash")
        AudioEngine.shared.stopMusic()
        saveBest()
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    private func complete() {
        guard state == .playing else { return }
        state = .complete
        message = "Level Complete!"
        AudioEngine.shared.sfx("complete")
        AudioEngine.shared.stopMusic()
        saveBest()
        let unlocked = UserDefaults.standard.integer(forKey: "unlocked")
        UserDefaults.standard.set(max(unlocked, level.id + 1), forKey: "unlocked")
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    private func saveBest() {
        let key = "best_\(level.id)"
        let prev = UserDefaults.standard.integer(forKey: key)
        if score > prev { UserDefaults.standard.set(score, forKey: key); bestScore = score }
    }

    // MARK: - Camera + effects

    private func updateCamera(_ dt: Float) {
        let back: Float = 16, height: Float = 11, lookAhead: Float = 12
        var desired = pathPos - heading * back
        desired.y = height
        let lerp = 1 - exp(-dt * 6)
        cameraNode.position = cameraNode.position + (desired - cameraNode.position) * lerp

        if shake > 0.001 {
            let r = SCNVector3(Float.random(in: -1...1), Float.random(in: -1...1), Float.random(in: -1...1)) * shake * 1.5
            cameraNode.position = cameraNode.position + r
            shake *= exp(-dt * 6)
        }

        var look = pathPos + heading * lookAhead
        look.y = 2
        cameraNode.look(at: look)
    }

    private func spawnTurnBurst() {
        let burst = turnBurst(at: SCNVector3(pathPos.x, 0.9, pathPos.z), color: theme.accent)
        burst.isEmitting = true
        let t = SCNMatrix4MakeTranslation(pathPos.x, 0.9, pathPos.z)
        scene.addParticleSystem(burst, transform: t)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { burst.isEmitting = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { self.scene.removeParticleSystem(burst) }
    }

    // MARK: - Track build / reset

    private func rebuildTrack() {
        for n in trackNodes { n.removeFromParentNode() }
        track = TrackGenerator.generate(seed: level.seed, count: level.segmentCount,
                                        turnProbability: level.turnProbability)
        trackNodes = buildTrackNodes(track: track, theme: theme)
        for n in trackNodes { scene.rootNode.addChildNode(n) }
    }

    private func resetToStart() {
        segIndex = 0
        armed = false
        traveled = 0
        pathPos = track.nodes[0]
        heading = vec(track.segments[0].dir)
        distRemaining = track.segments[0].length
        line.node.position = SCNVector3(pathPos.x, 0.9, pathPos.z)
        progress = 0
        score = 0
        shake = 0

        var desired = pathPos - heading * 16
        desired.y = 11
        cameraNode.position = desired
        var look = pathPos + heading * 12
        look.y = 2
        cameraNode.look(at: look)
    }

    private var totalLength: Float { track.totalLength }
}
