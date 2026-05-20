import SpriteKit

// Hauptmenü mit Charakterauswahl
class MenuScene: SKScene {

    private var characterCards: [(node: SKNode, info: CharacterInfo)] = []

    // MARK: - Setup

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.05, green: 0.30, blue: 0.50, alpha: 1.0)

        setupHighscore()
        setupTitle()
        setupCharacterCards()
        setupPlayButton()
    }

    private func setupTitle() {
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "FISH RUSH"
        title.fontSize = min(54, size.width * 0.13)
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height - 120)
        title.zPosition = 5
        addChild(title)

        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitle.text = "Wähle deinen Fisch"
        subtitle.fontSize = 20
        subtitle.fontColor = SKColor.white.withAlphaComponent(0.85)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height - 170)
        subtitle.zPosition = 5
        addChild(subtitle)
    }

    // Highscore mittig oben
    private func setupHighscore() {
        let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
        label.text = "🏆 Highscore: \(GameData.highscore)"
        label.fontSize = 18
        label.fontColor = SKColor.white.withAlphaComponent(0.9)
        label.position = CGPoint(x: size.width / 2, y: size.height - 50)
        label.zPosition = 10
        addChild(label)
    }

    // MARK: - Charakterauswahl

    // 4 Karten nebeneinander
    private func setupCharacterCards() {
        let characters = CharacterInfo.allCharacters

        // Padding und Abstände zwischen den karten
        let horizontalPadding: CGFloat = 12
        let interCardSpacing: CGFloat = 6
        let cardCount = CGFloat(characters.count)
        // Breite passend zur Bildschirmbreite ausrechnen
        let availableWidth = size.width - 2 * horizontalPadding
        let cardWidth = (availableWidth - (cardCount - 1) * interCardSpacing) / cardCount
        let cardHeight: CGFloat = min(220, size.height * 0.32)
        let cardsCenterY = size.height / 2 - 15

        // pro Charakter eine Karte bauen und positionieren
        for (index, info) in characters.enumerated() {
            let card = createCharacterCard(
                info: info,
                size: CGSize(width: cardWidth, height: cardHeight)
            )
            let x = horizontalPadding + cardWidth / 2 + CGFloat(index) * (cardWidth + interCardSpacing)
            card.position = CGPoint(x: x, y: cardsCenterY)
            card.zPosition = 5
            addChild(card)
            characterCards.append((node: card, info: info))
        }
    }

    // Eine einzelne Karte: Hintergrund + Fisch + Name + Status-Label
    private func createCharacterCard(info: CharacterInfo, size: CGSize) -> SKNode {
        let container = SKNode()
        container.name = "card_\(info.id)"

        let isSelected = GameData.selectedCharacter == info.id

        let background = SKShapeNode(rectOf: size, cornerRadius: 16)
        background.fillColor = SKColor.white.withAlphaComponent(0.18)
        // Gelber Rahmen wenn ausgewählt
        background.strokeColor = isSelected ? .yellow : SKColor.white.withAlphaComponent(0.4)
        background.lineWidth = isSelected ? 4 : 2
        background.name = "card_\(info.id)"
        container.addChild(background)

        // Mini-Fisch als Vorschau -> 1 Bahn Version bauen extra für das Menü
        let previewLanes: [CGFloat] = [0]
        let preview = Player(character: info, lanePositions: previewLanes, startLane: 0)
        preview.position = CGPoint(x: 0, y: size.height * 0.18)
        preview.setScale(0.75)
        preview.physicsBody = nil   // keine Kollisionen im Menü
        container.addChild(preview)

        // Name unter dem Fisch
        let nameLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        nameLabel.text = info.displayName
        nameLabel.fontSize = 17
        nameLabel.fontColor = .white
        nameLabel.verticalAlignmentMode = .center
        nameLabel.position = CGPoint(x: 0, y: -size.height * 0.18)
        container.addChild(nameLabel)

        // Status-Label: AKTIV oder Tippen
        let statusLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        statusLabel.fontSize = 12
        statusLabel.verticalAlignmentMode = .center
        statusLabel.position = CGPoint(x: 0, y: -size.height * 0.30)
        statusLabel.text = isSelected ? "AKTIV" : "Tippen"
        statusLabel.fontColor = isSelected ? .yellow : .green
        container.addChild(statusLabel)

        return container
    }

    // MARK: - Spielen-Button

    private func setupPlayButton() {
        let buttonSize = CGSize(width: min(240, size.width - 60), height: 64)
        let bg = SKShapeNode(rectOf: buttonSize, cornerRadius: 18)
        bg.fillColor = SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
        bg.strokeColor = .white
        bg.lineWidth = 3
        bg.position = CGPoint(x: size.width / 2, y: 110)
        bg.zPosition = 10
        bg.name = "playButton"
        addChild(bg)

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = "SPIELEN"
        label.fontSize = 28
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.position = bg.position
        label.zPosition = 11
        label.name = "playButton"
        addChild(label)
    }

    // MARK: - Touch-Behandlung

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        // Erst prüfen ob button getroffen wurde
        if nodes.contains(where: { $0.name == "playButton" }) {
            startGame()
            return
        }

        // Sonst: welche Karte wurde angetippt?
        for (cardNode, info) in characterCards {
            if cardNode.calculateAccumulatedFrame().contains(location) {
                GameData.selectedCharacter = info.id
                rebuildCards()
                return
            }
        }
    }

    // Karten neu bauen (zeigt aktuelle Auswahl)
    private func rebuildCards() {
        characterCards.forEach { $0.node.removeFromParent() }
        characterCards.removeAll()
        setupCharacterCards()
    }

    private func startGame() {
        let scene = GameScene(size: size)
        scene.scaleMode = .resizeFill
        view?.presentScene(scene, transition: SKTransition.fade(withDuration: 0.5))
    }
}
