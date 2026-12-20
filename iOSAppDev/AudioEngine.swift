import AVFoundation
import UIKit

/// Handles all audio with zero bundled assets:
/// - Music: procedural synthesized loop by default; can use a bundled or remote NCS track if supplied.
/// - SFX: turn / crash / complete, also synthesized.
///
/// NOTE on NCS: if you supply an NCS track (bundled file or remote URL), credit the artist/track
/// in-app per the NCS license. The default is a fully original synthesized loop, so no attribution
/// is required for that fallback.
final class AudioEngine {
    static let shared = AudioEngine()

    private let engine = AVAudioEngine()
    private let musicPlayer = AVAudioPlayerNode()
    private let sfxPlayer = AVAudioPlayerNode()
    private let sampleRate: Double = 44100

    private var musicBuffer: AVAudioPCMBuffer?
    private var sfxBuffers: [String: AVAudioPCMBuffer] = [:]
    private var filePlayer: AVAudioPlayer?

    private var musicFormat: AVAudioFormat { AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)! }
    private var sfxFormat: AVAudioFormat { AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)! }

    private init() {
        engine.attach(musicPlayer)
        engine.attach(sfxPlayer)
        engine.connect(musicPlayer, to: engine.mainMixerNode, format: musicFormat)
        engine.connect(sfxPlayer, to: engine.mainMixerNode, format: sfxFormat)
        engine.mainMixerNode.outputVolume = 0.9
        do { try engine.start() } catch { /* audio optional */ }
        buildMusicBuffer()
        buildSfx()
    }

    // MARK: - Music

    func playMusic(source: MusicSource) {
        stopMusic()
        switch source {
        case .procedural:
            guard let buf = musicBuffer else { return }
            musicPlayer.scheduleBuffer(buf, at: nil, options: .loops)
            musicPlayer.play()
        case .bundled(let name):
            if let url = Bundle.main.url(forResource: name, withExtension: nil) {
                startFileMusic(url: url)
            } else {
                proceduralFallback()
            }
        case .remote(let urlStr):
            if let url = URL(string: urlStr) {
                startFileMusic(url: url)
            } else {
                proceduralFallback()
            }
        }
    }

    func stopMusic() {
        musicPlayer.stop()
        musicPlayer.reset()
        filePlayer?.stop()
        filePlayer = nil
    }

    private func startFileMusic(url: URL) {
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.prepareToPlay()
            if player.play() { filePlayer = player }
            else { proceduralFallback() }
        } catch {
            proceduralFallback()
        }
    }

    private func proceduralFallback() {
        guard let buf = musicBuffer else { return }
        musicPlayer.scheduleBuffer(buf, at: nil, options: .loops)
        musicPlayer.play()
    }

    // MARK: - SFX

    func sfx(_ name: String) {
        guard let buf = sfxBuffers[name] else { return }
        sfxPlayer.scheduleBuffer(buf)
        if !sfxPlayer.isPlaying { sfxPlayer.play() }
    }

    // MARK: - Buffer building

    private func buildMusicBuffer() {
        let seconds = 4.0
        let frames = AVAudioFrameCount(sampleRate * seconds)
        guard let buf = AVAudioPCMBuffer(pcmFormat: musicFormat, frameCapacity: frames) else { return }
        buf.frameLength = frames
        let ch0 = buf.floatChannelData![0]
        let ch1 = buf.floatChannelData![1]

        // A minor pentatonic arpeggio loop + soft bass.
        let scale: [Float] = [220.0, 261.63, 293.66, 329.63, 392.0, 440.0]
        let noteLen = 0.25
        let noteFrames = Int(sampleRate * noteLen)

        for i in 0..<Int(frames) {
            let t = Double(i) / sampleRate
            let noteIdx = Int(t / noteLen) % scale.count
            let freq = Double(scale[noteIdx])
            let base = Double(i) - Double((Int(t / noteLen)) * noteFrames)
            let within = base / Double(noteFrames)
            let env = Float(sin(.pi * within))
            let s = Float(sin(2 * Double.pi * freq * t)) * Float(0.16) * env
            let bass = Float(sin(2 * Double.pi * (freq / 2) * t)) * Float(0.07)
            ch0[i] = s + bass
            ch1[i] = s + bass
        }
        musicBuffer = buf
    }

    private func makeBuffer(seconds: Double, fill: (Double) -> Float) -> AVAudioPCMBuffer? {
        let frames = AVAudioFrameCount(sampleRate * seconds)
        guard let buf = AVAudioPCMBuffer(pcmFormat: sfxFormat, frameCapacity: frames) else { return nil }
        buf.frameLength = frames
        let data = buf.floatChannelData![0]
        for i in 0..<Int(frames) { data[i] = fill(Double(i) / sampleRate) }
        return buf
    }

    private func buildSfx() {
        sfxBuffers["turn"] = makeBuffer(seconds: 0.12) { t in
            let f = 880 + 440 * t
            return Float(sin(2 * Double.pi * f * t)) * Float(exp(-t * 12)) * Float(0.4)
        }
        sfxBuffers["complete"] = makeBuffer(seconds: 0.6) { t in
            let notes: [Float] = [523.25, 659.25, 783.99, 1046.5]
            let idx = min(notes.count - 1, Int(t / 0.12))
            let f = Double(notes[idx])
            return Float(sin(2 * Double.pi * f * t)) * Float(exp(-t * 3)) * Float(0.4)
        }
        sfxBuffers["crash"] = makeBuffer(seconds: 0.45) { t in
            let n = Float.random(in: -1...1)
            return n * Float(exp(-t * 8)) * Float(0.5)
        }
    }
}
