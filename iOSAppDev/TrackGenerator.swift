import Foundation
import SceneKit

// MARK: - Direction + turn math (XZ plane)

enum Dir: Int, Codable { case north = 0, east = 1, south = 2, west = 3 }

enum Turn: String, Codable { case none = "none", left = "left", right = "right" }

func vec(_ d: Dir) -> SCNVector3 {
    switch d {
    case .north: return SCNVector3(0, 0, -1)
    case .east:  return SCNVector3(1, 0, 0)
    case .south: return SCNVector3(0, 0, 1)
    case .west:  return SCNVector3(-1, 0, 0)
    }
}

/// Turn a direction left (counter-clockwise from above) or right (clockwise).
func turnDir(_ d: Dir, _ t: Turn) -> Dir {
    switch t {
    case .none:  return d
    case .left:  return Dir(rawValue: (d.rawValue + 3) % 4)!
    case .right: return Dir(rawValue: (d.rawValue + 1) % 4)!
    }
}

// MARK: - SCNVector3 helpers

extension SCNVector3 {
    static func + (a: SCNVector3, b: SCNVector3) -> SCNVector3 {
        SCNVector3(a.x + b.x, a.y + b.y, a.z + b.z)
    }
    static func * (a: SCNVector3, s: Float) -> SCNVector3 {
        SCNVector3(a.x * s, a.y * s, a.z * s)
    }
    static func - (a: SCNVector3, b: SCNVector3) -> SCNVector3 {
        SCNVector3(a.x - b.x, a.y - b.y, a.z - b.z)
    }
}

// MARK: - Seeded RNG (splitmix64, no dependencies)

struct RNG {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
    mutating func float() -> Float { Float(next() & 0x00FFFFFF) / Float(0x00FFFFFF) }
    mutating func int(in range: ClosedRange<Int>) -> Int {
        Int(float() * Float(range.upperBound - range.lowerBound + 1)) + range.lowerBound
    }
}

// MARK: - Track model

struct TrackSegment {
    let dir: Dir
    let length: Float
    let turnAtEnd: Turn
}

struct Track {
    let segments: [TrackSegment]
    /// node[0] is the start of segment 0; node[i+1] is the end of segment i / start of segment i+1.
    let nodes: [SCNVector3]
    let totalLength: Float
}

struct TrackGenerator {
    /// Generates a deterministic winding path. The line auto-runs forward; the player taps
    /// to turn at each junction. Left/right turns only (never a 180° reversal).
    static func generate(seed: UInt64, count: Int, turnProbability: Float) -> Track {
        var rng = RNG(seed: seed)
        var dir: Dir = .north
        var pos = SCNVector3(0, 0, 0)
        var segments: [TrackSegment] = []
        var nodes: [SCNVector3] = [pos]
        var total: Float = 0

        for i in 0..<count {
            let length = Float(rng.int(in: 8...16))
            var t: Turn = .none
            if i >= 2, rng.float() < turnProbability {
                t = rng.float() < 0.5 ? .left : .right
            }
            segments.append(TrackSegment(dir: dir, length: length, turnAtEnd: t))
            total += length
            pos = pos + vec(dir) * length
            nodes.append(pos)
            dir = turnDir(dir, t)
        }
        return Track(segments: segments, nodes: nodes, totalLength: total)
    }
}
