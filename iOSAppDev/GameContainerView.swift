import SwiftUI
import SceneKit

/// Hosts the SceneKit game view and overlays the SwiftUI HUD.
struct GameContainerView: View {
    @StateObject private var controller = GameController()
    @AppStorage("unlocked") private var unlocked: Int = 1
    @State private var showLevels = false

    var body: some View {
        ZStack {
            SceneKitView(controller: controller)
                .ignoresSafeArea()
                .onTapGesture { controller.handleTap() }

            GameHUD(controller: controller, unlocked: $unlocked, showLevels: $showLevels)
        }
        .statusBarHidden()
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showLevels) {
            LevelSelect(controller: controller, unlocked: $unlocked, showLevels: $showLevels)
        }
    }
}

/// Bridges SCNView's render loop into the GameController.
struct SceneKitView: UIViewRepresentable {
    let controller: GameController

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = controller.scene
        view.pointOfView = controller.cameraNode
        view.backgroundColor = .black
        view.delegate = context.coordinator
        view.isUserInteractionEnabled = false
        view.preferredFramesPerSecond = 60
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(controller: controller) }

    final class Coordinator: NSObject, SCNSceneRendererDelegate {
        let controller: GameController
        init(controller: GameController) { self.controller = controller }
        func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
            controller.tick(time: time)
        }
    }
}
