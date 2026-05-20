import SpriteKit

// Game-over-Bildschirm -> Punktzahl und zwei Buttons
class GameOverScene: SKScene {

    private let finalScore: Int
    private let shellsCollected: Int

    init(size: CGSize, finalScore: Int, shellsCollected: Int) {
        self.finalScore = finalScore
        self.shellsCollected = shellsCollected
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) wird nicht unterstützt")
    }

    // MARK: - Setup

    // Titel oben ; Score ; Highscore-Banner ; Muschel-Anzahl ; Buttons unten
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.05, green: 0.20, blue: 0.40, alpha: 1.0)

        // Game Over Schriftzug
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "GAME OVER"
        title.fontSize = 56
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height - 150)
        addChild(title)

        // Distanz und Score
        let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.text = "Distanz: \(finalScore)"
        scoreLabel.fontSize = 32
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 230)
        addChild(scoreLabel)

        // Highscore drunter zeigen
        let hsLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        hsLabel.text = "Highscore: \(GameData.highscore)"
        hsLabel.fontSize = 20
        hsLabel.fontColor = SKColor.white.withAlphaComponent(0.85)
        hsLabel.position = CGPoint(x: size.width / 2, y: size.height - 270)
        addChild(hsLabel)

        // Wie viele Muscheln eingesammelt wurden anzeigen
        let shellLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        shellLabel.text = "Gesammelt: \(shellsCollected) Muscheln"
        shellLabel.fontSize = 22
        shellLabel.fontColor = SKColor(red: 1.0, green: 0.85, blue: 0.6, alpha: 1.0)
        shellLabel.position = CGPoint(x: size.width / 2, y: size.height - 320)
        addChild(shellLabel)

        // Zwei Buttons: Nochmal spielen und Menü
        addButton(text: "NOCHMAL", position: CGPoint(x: size.width / 2, y: 220), name: "retry",
                  fillColor: SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0))
        addButton(text: "MENÜ", position: CGPoint(x: size.width / 2, y: 130), name: "menu",
                  fillColor: SKColor(red: 0.4, green: 0.6, blue: 1.0, alpha: 1.0))
    }

    // Hilfsfunktion um doppelten Code zu vermeiden
    private func addButton(text: String, position: CGPoint, name: String, fillColor: SKColor) {
        let buttonSize = CGSize(width: 220, height: 60)
        let bg = SKShapeNode(rectOf: buttonSize, cornerRadius: 20)
        bg.fillColor = fillColor
        bg.strokeColor = .white
        bg.lineWidth = 2
        bg.position = position
        bg.name = name
        addChild(bg)

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = text
        label.fontSize = 26
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.position = position
        label.name = name
        addChild(label)
    }

    // MARK: - Touch-Behandlung

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        // Button Druck -> entsprechende Szene
        if touchedNodes.contains(where: { $0.name == "retry" }) {
            let game = GameScene(size: size)
            game.scaleMode = .resizeFill
            view?.presentScene(game, transition: SKTransition.fade(withDuration: 0.5))
        } else if touchedNodes.contains(where: { $0.name == "menu" }) {
            let menu = MenuScene(size: size)
            menu.scaleMode = .resizeFill
            view?.presentScene(menu, transition: SKTransition.fade(withDuration: 0.5))
        }
    }
}
