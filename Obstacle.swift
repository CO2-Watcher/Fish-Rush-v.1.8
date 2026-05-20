import SpriteKit
import UIKit

class Obstacle: SKNode {

    let type: ObstacleType
    let lane: Int

    init(type: ObstacleType, lane: Int) {
        self.type = type
        self.lane = lane
        super.init()

        buildVisual()
        configurePhysics()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) wird nicht unterstützt")
    }

    // MARK: - Visuelles

    // Sprite aus dem asset-katalog laden
    private func buildVisual() {
        let size = type.size

        let texture = SKTexture(imageNamed: type.assetName)
        texture.filteringMode = .linear   // hochskalieren

        let sprite = SKSpriteNode(texture: texture)
        sprite.size = size
        addChild(sprite)
    }

    // MARK: - Physik

    private func configurePhysics() {
        // Hitbox 70% von der Sprite-größe
        let hitboxSize = CGSize(
            width:  type.size.width  * 0.7,
            height: type.size.height * 0.7
        )
        let body = SKPhysicsBody(rectangleOf: hitboxSize)
        body.isDynamic = false
        body.affectedByGravity = false
        // tödlich oder bremsend —> kategorie kommt aus dem ObstacleType-enum
        body.categoryBitMask = type.isDeadly ? PhysicsCategory.deadly : PhysicsCategory.slowing
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        self.physicsBody = body
    }
}
