import SpriteKit

class Player: SKNode {

    var currentLane: Int
    private let body: SKLabelNode
    let character: CharacterInfo
    private let lanePositions: [CGFloat]
    var isSlowed: Bool = false

    // MARK: - Initialisierung

    init(character: CharacterInfo, lanePositions: [CGFloat], startLane: Int = 1) {
        self.character = character
        self.lanePositions = lanePositions
        self.currentLane = startLane

        // Emoji als label-node
        self.body = SKLabelNode(text: Player.emoji(for: character.id))
        self.body.fontSize = 70
        self.body.verticalAlignmentMode = .center
        self.body.horizontalAlignmentMode = .center

        super.init()
        addChild(body)

        // In Startbahn platzieren
        position = CGPoint(x: lanePositions[startLane], y: 0)

        configurePhysicsBody()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) wird nicht unterstützt")
    }

    private func configurePhysicsBody() {
        // Hitbox kleiner als das Emoji
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 55, height: 40))
        body.isDynamic = true
        body.affectedByGravity = false
        body.allowsRotation = false
        // eigene Kategorie und bei welchen anderen Kategorien soll Kollisionen gemeldet werden
        body.categoryBitMask = PhysicsCategory.player
        body.contactTestBitMask = PhysicsCategory.deadly
            | PhysicsCategory.slowing
            | PhysicsCategory.shell
        body.collisionBitMask = PhysicsCategory.none   // keine Kollosion mit Objekten
        self.physicsBody = body
    }

    // MARK: - Bahnwechsel

    func moveLeft() {
        guard currentLane > 0 else { return }   // schon ganz links
        currentLane -= 1
        animateLaneSwitch()
    }

    func moveRight() {
        guard currentLane < lanePositions.count - 1 else { return }   // schon ganz rechts
        currentLane += 1
        animateLaneSwitch()
    }

    private func animateLaneSwitch() {
        // sanft Bahnen wechseln
        let targetX = lanePositions[currentLane]
        let move = SKAction.moveTo(x: targetX, duration: GameConfig.laneSwitchDuration)
        move.timingMode = .easeOut
        run(move, withKey: "laneSwitch")
    }

    // ausgelöst wenn man Seegras /Koralle berührt
    func applySlowdown() {
        guard !isSlowed else { return }
        isSlowed = true

        let wait = SKAction.wait(forDuration: GameConfig.slowdownDuration)
        let reset = SKAction.run { self.isSlowed = false }
        run(SKAction.sequence([wait, reset]), withKey: "slowdown")
    }


    // Emoji pro charakter
    private static func emoji(for id: String) -> String {
        switch id {
        case "john":   return "🐠"
        case "paul":   return "🐟"
        case "george": return "🐡"
        case "ringo":  return "🦐"
        default:       return "🐠"
        }
    }
}
