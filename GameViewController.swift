import UIKit
import SpriteKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // SKView aufbauen
        let skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)

        // Mit dem Menü starten
        let menu = MenuScene(size: skView.bounds.size)
        menu.scaleMode = .resizeFill
        skView.presentScene(menu)
    }

    // Querformat verbieten
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
