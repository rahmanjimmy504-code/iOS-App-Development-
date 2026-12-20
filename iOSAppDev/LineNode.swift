import SceneKit
import UIKit

/// The player: a composed 3D model (tapered body + glowing core + ring) with a
/// continuous particle trail and an attached light, all built procedurally in SceneKit.
final class LineNode {
    let node: SCNNode

    init(theme: GameTheme) {
        node = SCNNode()

        // Tapered body pointing along +Z (the travel direction).
        let bodyGeo = SCNCone(topRadius: 0.15, bottomRadius: 0.7, height: 2.4)
        bodyGeo.radialSegmentCount = 6
        let bodyMat = SCNMaterial()
        bodyMat.diffuse.contents = theme.line
        bodyMat.emission.contents = theme.line
        bodyMat.emission.intensity = 0.8
        bodyMat.metalness.contents = 0.5
        bodyMat.roughness.contents = 0.3
        let body = SCNNode(geometry: bodyGeo)
        body.eulerAngles.x = -.pi / 2
        body.position = SCNVector3(0, 0.9, 0)
        node.addChildNode(body)

        // Bright core.
        let core = SCNNode(geometry: SCNSphere(radius: 0.45))
        core.geometry?.firstMaterial?.diffuse.contents = theme.line
        core.geometry?.firstMaterial?.emission.contents = UIColor.white
        core.geometry?.firstMaterial?.emission.intensity = 1.5
        core.position = SCNVector3(0, 0.9, -0.2)
        node.addChildNode(core)

        // Accent ring.
        let ring = SCNNode(geometry: SCNTorus(ringRadius: 0.8, pipeRadius: 0.08))
        ring.geometry?.firstMaterial?.diffuse.contents = theme.accent
        ring.geometry?.firstMaterial?.emission.contents = theme.accent
        ring.geometry?.firstMaterial?.emission.intensity = 1.0
        ring.position = SCNVector3(0, 0.9, 0)
        node.addChildNode(ring)

        // Light that travels with the line.
        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.light?.intensity = 5
        light.light?.color = theme.line
        light.position = SCNVector3(0, 1.6, 0)
        node.addChildNode(light)

        // Continuous additive trail behind the line.
        let trail = SCNParticleSystem()
        trail.birthRate = 140
        trail.particleLifeSpan = 0.6
        trail.particleVelocity = 0.5
        trail.particleSize = 0.35
        trail.direction = SCNVector3(0, 0, -1)
        trail.spreadingAngle = 0.4
        trail.particleColor = theme.line
        trail.blendMode = .additive
        trail.emitterShape = SCNSphere(radius: 0.3)
        trail.isAffectedByGravity = false
        let trailNode = SCNNode()
        trailNode.position = SCNVector3(0, 0.9, -0.4)
        trailNode.addParticleSystem(trail)
        node.addChildNode(trailNode)
    }
}
