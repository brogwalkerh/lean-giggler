import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Configure the view
        guard let skView = self.view as? SKView else {
            // Create SKView if not already configured
            let skView = SKView(frame: view.bounds)
            skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view = skView
            configureView(skView)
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
        let scene = MenuScene(size: CGSize(width: 414, height: 896))
        scene.scaleMode = .aspectFill

        skView.presentScene(scene)
    }

    override func loadView() {
        self.view = SKView()
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .portrait
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge {
        return .all
    }
}
