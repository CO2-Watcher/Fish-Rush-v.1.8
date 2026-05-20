import SpriteKit

// Muscheln
class Shell: SKNode {

    let lane: Int

    init(lane: Int) {
        self.lane = lane
        super.init()
        buildVisual()
        configurePhysics()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) wird nicht unterstützt")
    }

    private func buildVisual() {
        // Muschel Emoji
        let label = SKLabelNode(text: "🐚")
        label.fontSize = 44
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        addChild(label)
    }

    private func configurePhysics() {
        // Hitbox der Muschel
        let body = SKPhysicsBody(circleOfRadius: 22)
        body.isDynamic = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsCategory.shell
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none   // soll nicht abprallen sondern eingesammelt werden
        self.physicsBody = body
    }
}
