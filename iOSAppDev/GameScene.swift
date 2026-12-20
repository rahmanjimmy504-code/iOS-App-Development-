import SceneKit
import UIKit

/// Builds the base scene (camera, lights, fog) and returns it with the camera node.
func makeGameScene(theme: GameTheme) -> (SCNScene, SCNNode) {
    let scene = SCNScene()
    scene.background.contents = theme.background
    scene.fogColor = theme.fog
    scene.fogStartDistance = 40
    scene.fogEndDistance = 130

    let camera = SCNCamera()
    camera.zNear = 0.1
    camera.zFar = 600
    let cameraNode = SCNNode()
    cameraNode.camera = camera
    cameraNode.position = SCNVector3(0, 12, 18)
    scene.rootNode.addChildNode(cameraNode)

    let ambient = SCNNode()
    ambient.light = SCNLight()
    ambient.light?.type = .ambient
    ambient.light?.intensity = 0.7
    ambient.light?.color = UIColor.white
    scene.rootNode.addChildNode(ambient)

    let key = SCNNode()
    key.light = SCNLight()
    key.light?.type = .directional
    key.light?.intensity = 1.1
    key.position = SCNVector3(6, 14, 6)
    scene.rootNode.addChildNode(key)

    return (scene, cameraNode)
}

/// Builds road + rail geometry for a track. Caller adds/removes these nodes from the scene.
func buildTrackNodes(track: Track, theme: GameTheme) -> [SCNNode] {
    let roadW: Float = 2.4
    let thick: Float = 0.5
    let railH: Float = 0.7

    let roadMat = SCNMaterial()
    roadMat.diffuse.contents = theme.road
    roadMat.emission.contents = theme.road
    roadMat.emission.intensity = 0.3

    let railMat = SCNMaterial()
    railMat.diffuse.contents = theme.rail
    railMat.emission.contents = theme.rail
    railMat.emission.intensity = 0.8

    var result: [SCNNode] = []

    for i in 0..<track.segments.count {
        let seg = track.segments[i]
        let start = track.nodes[i]
        let end = track.nodes[i + 1]
        let mid = SCNVector3((start.x + end.x) / 2, 0, (start.z + end.z) / 2)

        let box = SCNBox(width: CGFloat(roadW), height: CGFloat(thick),
                         length: CGFloat(seg.length), chamferRadius: 0.12)
        box.materials = [roadMat]
        let node = SCNNode(geometry: box)
        node.position = SCNVector3(mid.x, -thick / 2, mid.z)
        node.eulerAngles.y = Float(atan2(Double(vec(seg.dir).x), Double(vec(seg.dir).z)))

        for side in [-1, 1] {
            let rail = SCNBox(width: 0.22, height: CGFloat(railH),
                              length: CGFloat(seg.length), chamferRadius: 0.06)
            rail.materials = [railMat]
            let r = SCNNode(geometry: rail)
            r.position = SCNVector3(Float(side) * roadW / 2, railH / 2, 0)
            node.addChildNode(r)
        }

        // Glowing marker at a turn junction to telegraph the upcoming turn.
        if seg.turnAtEnd != .none {
            let mark = SCNNode(geometry: SCNSphere(radius: 0.45))
            mark.geometry?.firstMaterial?.emission.contents = theme.accent
            mark.geometry?.firstMaterial?.diffuse.contents = theme.accent
            mark.position = SCNVector3(0, 0.6, seg.length / 2)
            node.addChildNode(mark)
        }

        result.append(node)
    }
    return result
}

/// A short particle burst at a world position (used when a turn is taken).
func turnBurst(at position: SCNVector3, color: UIColor) -> SCNParticleSystem {
    let ps = SCNParticleSystem()
    ps.birthRate = 400
    ps.particleLifeSpan = 0.5
    ps.particleVelocity = 4
    ps.particleSize = 0.25
    ps.emitterShape = SCNSphere(radius: 0.3)
    ps.particleColor = color
    ps.blendMode = .additive
    ps.isAffectedByGravity = false
    let node = SCNNode()
    node.position = position
    ps.isEmitting = false
    return ps
}
