import SceneKit
import UIKit

// MARK: - Procedural textures

private func gradientImage(top: UIColor, bottom: UIColor) -> UIImage {
    let size = CGSize(width: 16, height: 256)
    return UIGraphicsImageRenderer(size: size).image { ctx in
        let cg = ctx.cgContext
        let colors = [top.cgColor, bottom.cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: size.height), options: [])
        }
    }
}

private func gridTexture(line: UIColor) -> UIImage {
    let s = 256
    return UIGraphicsImageRenderer(size: CGSize(width: s, height: s)).image { ctx in
        UIColor(red: 0.02, green: 0.02, blue: 0.06, alpha: 1).setFill()
        ctx.fill(CGRect(x: 0, y: 0, width: s, height: s))
        ctx.cgContext.setStrokeColor(line.withAlphaComponent(0.22).cgColor)
        ctx.cgContext.setLineWidth(2)
        for i in 0...8 {
            let p = CGFloat(i) * CGFloat(s) / 8
            ctx.cgContext.move(to: CGPoint(x: p, y: 0)); ctx.cgContext.addLine(to: CGPoint(x: p, y: CGFloat(s)))
            ctx.cgContext.move(to: CGPoint(x: 0, y: p)); ctx.cgContext.addLine(to: CGPoint(x: CGFloat(s), y: p))
        }
        ctx.cgContext.strokePath()
    }
}

private extension UIColor {
    func darkened(_ f: CGFloat) -> UIColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return UIColor(hue: h, saturation: s, brightness: max(0, b * f), alpha: a)
    }
}

// MARK: - Scene

func makeGameScene(theme: GameTheme) -> (SCNScene, SCNNode) {
    let scene = SCNScene()
    scene.background.contents = gradientImage(top: theme.background, bottom: theme.background.darkened(0.35))
    scene.fogColor = theme.fog
    scene.fogStartDistance = 55
    scene.fogEndDistance = 170

    let camera = SCNCamera()
    camera.zNear = 0.1
    camera.zFar = 800
    let cameraNode = SCNNode()
    cameraNode.camera = camera
    cameraNode.position = SCNVector3(0, 12, 18)
    scene.rootNode.addChildNode(cameraNode)

    let ambient = SCNNode()
    ambient.light = SCNLight()
    ambient.light?.type = .ambient
    ambient.light?.intensity = 0.7
    scene.rootNode.addChildNode(ambient)

    let key = SCNNode()
    key.light = SCNLight()
    key.light?.type = .directional
    key.light?.intensity = 1.0
    key.position = SCNVector3(6, 16, 6)
    scene.rootNode.addChildNode(key)

    let ground = SCNNode(geometry: SCNPlane(width: 700, height: 700))
    ground.geometry?.firstMaterial?.diffuse.contents = gridTexture(line: theme.accent)
    ground.geometry?.firstMaterial?.isDoubleSided = true
    ground.geometry?.firstMaterial?.lightingModel = .constant
    ground.eulerAngles.x = -.pi / 2
    ground.position.y = -4
    scene.rootNode.addChildNode(ground)

    return (scene, cameraNode)
}

// MARK: - Track geometry

func buildTrackNodes(track: Track, theme: GameTheme) -> [SCNNode] {
    let roadW: Float = 2.6
    let thick: Float = 0.5
    let railH: Float = 0.8

    let roadMat = SCNMaterial()
    roadMat.diffuse.contents = theme.road
    roadMat.roughness.contents = 0.6
    roadMat.metalness.contents = 0.2

    let railMat = SCNMaterial()
    railMat.diffuse.contents = theme.rail
    railMat.emission.contents = theme.rail
    railMat.emission.intensity = 0.7
    railMat.metalness.contents = 0.5
    railMat.roughness.contents = 0.3

    let stripeMat = SCNMaterial()
    stripeMat.diffuse.contents = theme.accent
    stripeMat.emission.contents = theme.accent
    stripeMat.emission.intensity = 1.3

    var result: [SCNNode] = []
    for i in 0..<track.segments.count {
        let seg = track.segments[i]
        let start = track.nodes[i]
        let end = track.nodes[i + 1]
        let mid = SCNVector3((start.x + end.x) / 2, 0, (start.z + end.z) / 2)
        let yaw = atan2(Double(vec(seg.dir).x), Double(vec(seg.dir).z))

        let node = SCNNode()
        node.position = SCNVector3(mid.x, -thick / 2, mid.z)
        node.eulerAngles.y = Float(yaw)

        let road = SCNNode(geometry: SCNBox(width: CGFloat(roadW), height: CGFloat(thick),
                                           length: CGFloat(seg.length), chamferRadius: 0.1))
        road.geometry?.materials = [roadMat]
        node.addChildNode(road)

        let stripe = SCNNode(geometry: SCNBox(width: 0.2, height: 0.08,
                                             length: CGFloat(seg.length), chamferRadius: 0.04))
        stripe.geometry?.materials = [stripeMat]
        stripe.position = SCNVector3(0, thick / 2 + 0.04, 0)
        node.addChildNode(stripe)

        for side in [-1, 1] {
            let rail = SCNNode(geometry: SCNBox(width: 0.22, height: CGFloat(railH),
                                               length: CGFloat(seg.length), chamferRadius: 0.06))
            rail.geometry?.materials = [railMat]
            rail.position = SCNVector3(Float(side) * roadW / 2, railH / 2, 0)
            node.addChildNode(rail)
        }

        if seg.turnAtEnd != .none {
            let mark = SCNNode(geometry: SCNSphere(radius: 0.5))
            mark.geometry?.firstMaterial?.diffuse.contents = theme.accent
            mark.geometry?.firstMaterial?.emission.contents = theme.accent
            mark.geometry?.firstMaterial?.emission.intensity = 1.0
            mark.position = SCNVector3(0, 0.7, seg.length / 2)
            node.addChildNode(mark)
        }

        result.append(node)
    }
    return result
}

// MARK: - Turn burst

func turnBurst(at position: SCNVector3, color: UIColor) -> SCNParticleSystem {
    let ps = SCNParticleSystem()
    ps.birthRate = 0
    ps.particleLifeSpan = 0.5
    ps.particleVelocity = 4
    ps.particleSize = 0.3
    ps.emitterShape = SCNSphere(radius: 0.3)
    ps.particleColor = color
    ps.blendMode = .additive
    ps.isAffectedByGravity = false
    return ps
}
