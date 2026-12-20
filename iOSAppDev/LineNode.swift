import SceneKit
import UIKit

/// The player-controlled glowing line/cube that travels along the track.
final class LineNode {
    let node: SCNNode

    init(theme: GameTheme) {
        let geo = SCNBox(width: 1.5, height: 1.5, length: 1.5, chamferRadius: 0.35)
        let mat = SCNMaterial()
        mat.diffuse.contents = theme.line
        mat.emission.contents = theme.line
        mat.emission.intensity = 1.0
        geo.materials = [mat]

        node = SCNNode(geometry: geo)
        node.position = SCNVector3(0, 0.9, 0)

        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.light?.intensity = 4
        light.light?.color = theme.line
        light.position = SCNVector3(0, 1.6, 0)
        node.addChildNode(light)
    }
}
