
import SwiftUI
import SceneKit

struct GameWorld: UIViewRepresentable {
    @ObservedObject var game: GameState

    func makeCoordinator() -> Coordinator {
        Coordinator(game: game)
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()

        view.scene = scene
        view.delegate = context.coordinator
        view.backgroundColor = UIColor(
            red: 0.015,
            green: 0.015,
            blue: 0.07,
            alpha: 1
        )

        view.isPlaying = true
        view.rendersContinuously = true
        view.preferredFramesPerSecond = 60

        context.coordinator.buildWorld(scene)

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.setMovement(game.movement)
    }

    final class Coordinator: NSObject, SCNSceneRendererDelegate {

        private let movementLock = NSLock()
        private var movementSnapshot = CGPoint.zero

        let player = SCNNode()
        let cameraNode = SCNNode()

        var lastTime: TimeInterval = 0

        init(game: GameState) {
            super.init()
            setMovement(game.movement)
        }

        func setMovement(_ movement: CGPoint) {
            movementLock.lock()
            movementSnapshot = movement
            movementLock.unlock()
        }

        private func getMovement() -> CGPoint {
            movementLock.lock()
            defer { movementLock.unlock() }
            return movementSnapshot
        }

        func buildWorld(_ scene: SCNScene) {

            scene.background.contents = UIColor(
                red: 0.01,
                green: 0.01,
                blue: 0.07,
                alpha: 1
            )

            let floor = SCNFloor()
            floor.firstMaterial?.diffuse.contents = UIColor.darkGray

            let floorNode = SCNNode(geometry: floor)
            scene.rootNode.addChildNode(floorNode)

            for x in -3...3 {
                for z in -4...4 {

                    if x == 0 { continue }

                    let height = CGFloat(8 + abs(x * z) % 18)

                    let building = SCNBox(
                        width: 7,
                        height: height,
                        length: 7,
                        chamferRadius: 0.2
                    )

                    let material = SCNMaterial()

                    let color = UIColor(
                        red: 0.08,
                        green: 0.04,
                        blue: 0.20,
                        alpha: 1
                    )

                    material.diffuse.contents = color
                    material.emission.contents = color
                    building.materials = [material]

                    let node = SCNNode(geometry: building)

                    node.position = SCNVector3(
                        Float(x * 13),
                        Float(height / 2),
                        Float(z * 13)
                    )

                    scene.rootNode.addChildNode(node)
                }
            }

            let body = SCNCapsule(
                capRadius: 0.35,
                height: 1.8
            )

            body.firstMaterial?.diffuse.contents = UIColor.cyan
            body.firstMaterial?.emission.contents = UIColor.cyan

            player.geometry = body
            player.position = SCNVector3(0, 1, 0)

            scene.rootNode.addChildNode(player)

            cameraNode.camera = SCNCamera()
            cameraNode.camera?.fieldOfView = 65
            cameraNode.position = SCNVector3(0, 5, 9)

            scene.rootNode.addChildNode(cameraNode)

            let light = SCNLight()
            light.type = .omni
            light.intensity = 1800
            light.color = UIColor.cyan

            let lightNode = SCNNode()
            lightNode.light = light
            lightNode.position = SCNVector3(0, 12, 0)

            scene.rootNode.addChildNode(lightNode)
        }

        @MainActor
func renderer(
            _ renderer: SCNSceneRenderer,
            updateAtTime time: TimeInterval
        ) {

            let delta = lastTime == 0
                ? 0
                : min(max(time - lastTime, 0), 0.05)

            lastTime = time

            let movement = getMovement()

            player.position.x +=
                Float(movement.x) * 7 * Float(delta)

            player.position.z +=
                Float(movement.y) * 7 * Float(delta)

            let target = player.position

            let desired = SCNVector3(
                target.x,
                target.y + 5,
                target.z + 9
            )

            cameraNode.position = SCNVector3(
                cameraNode.position.x * 0.9 + desired.x * 0.1,
                cameraNode.position.y * 0.9 + desired.y * 0.1,
                cameraNode.position.z * 0.9 + desired.z * 0.1
            )

            cameraNode.look(
                at: SCNVector3(
                    target.x,
                    target.y + 1,
                    target.z
                )
            )
        }
    }
}
