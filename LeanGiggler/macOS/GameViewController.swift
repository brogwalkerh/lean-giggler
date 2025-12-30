import Cocoa
import SpriteKit
import GameplayKit

class GameViewController: NSViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Configure the view
        guard let skView = self.view as? SKView else {
            return
        }

        configureView(skView)
    }

    private func configureView(_ skView: SKView) {
        // Configure SKView
        skView.ignoresSiblingOrder = true

        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif

        // Create and present the menu scene
        let scene = MenuScene(size: CGSize(width: 800, height: 600))
        scene.scaleMode = .aspectFit

        skView.presentScene(scene)
    }

    override func loadView() {
        self.view = SKView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
    }
}

// MARK: - Keyboard Event Handling
extension GameViewController {
    override func keyDown(with event: NSEvent) {
        // Forward to the scene
        if let skView = view as? SKView,
           let scene = skView.scene {
            scene.keyDown(with: event)
        }
    }

    override func keyUp(with event: NSEvent) {
        // Forward to the scene
        if let skView = view as? SKView,
           let scene = skView.scene {
            scene.keyUp(with: event)
        }
    }

    override var acceptsFirstResponder: Bool {
        return true
    }
}
