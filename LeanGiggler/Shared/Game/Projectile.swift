import SpriteKit

class Projectile: SKSpriteNode {

    // MARK: - Properties
    private let velocity: CGVector

    // MARK: - Initialization
    init(position: CGPoint, velocity: CGVector) {
        self.velocity = velocity

        let texture = PixelArtGenerator.shared.createLaser()
        super.init(texture: texture, color: .clear, size: CGSize(width: 8, height: 24))

        self.position = position
        self.name = NodeName.projectile
        self.zPosition = ZPosition.projectiles.rawValue

        setupPhysics()
        setupTrail()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = true
        physicsBody?.categoryBitMask = PhysicsCategory.projectile
        physicsBody?.contactTestBitMask = PhysicsCategory.enemy
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.affectedByGravity = false
        physicsBody?.velocity = velocity
    }

    private func setupTrail() {
        // Create a simple trail effect
        let trailAction = SKAction.run { [weak self] in
            guard let self = self, let parent = self.parent else { return }

            let trail = SKSpriteNode(color: GameColors.playerLaser.withAlphaComponent(0.5), size: CGSize(width: 4, height: 8))
            trail.position = self.position
            trail.zPosition = self.zPosition - 1
            parent.addChild(trail)

            let fadeOut = SKAction.fadeOut(withDuration: 0.1)
            let remove = SKAction.removeFromParent()
            trail.run(SKAction.sequence([fadeOut, remove]))
        }

        let wait = SKAction.wait(forDuration: 0.02)
        let sequence = SKAction.sequence([trailAction, wait])
        run(SKAction.repeatForever(sequence), withKey: "trail")
    }

    // MARK: - Update
    func update(deltaTime: TimeInterval) {
        // Check if off screen
        if let scene = scene {
            if position.y > scene.size.height + 50 ||
               position.y < -50 ||
               position.x < -50 ||
               position.x > scene.size.width + 50 {
                removeFromParent()
            }
        }
    }

    // MARK: - Impact
    func impact() {
        removeAction(forKey: "trail")

        // Create impact effect
        if let parent = parent {
            createImpactEffect(in: parent)
        }

        // Quick fade and remove
        let fadeOut = SKAction.fadeOut(withDuration: 0.1)
        let remove = SKAction.removeFromParent()
        run(SKAction.sequence([fadeOut, remove]))
    }

    private func createImpactEffect(in parent: SKNode) {
        // Spark particles
        for _ in 0..<4 {
            let spark = SKSpriteNode(color: GameColors.playerLaser, size: CGSize(width: 4, height: 4))
            spark.position = position
            spark.zPosition = zPosition
            parent.addChild(spark)

            let angle = CGFloat.random(min: 0, max: .pi * 2)
            let distance: CGFloat = CGFloat.random(min: 10, max: 25)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.15)
            let fade = SKAction.fadeOut(withDuration: 0.15)
            let group = SKAction.group([move, fade])
            let remove = SKAction.removeFromParent()

            spark.run(SKAction.sequence([group, remove]))
        }

        // Flash
        let flash = SKSpriteNode(color: .white, size: CGSize(width: 16, height: 16))
        flash.position = position
        flash.zPosition = zPosition
        parent.addChild(flash)

        let expand = SKAction.scale(to: 2.0, duration: 0.05)
        let fade = SKAction.fadeOut(withDuration: 0.1)
        let remove = SKAction.removeFromParent()
        flash.run(SKAction.sequence([expand, fade, remove]))
    }
}

// MARK: - Power-Up Projectile (for future expansion)
class PowerUpProjectile: Projectile {

    enum PowerUpType {
        case spread
        case piercing
        case rapid
    }

    let powerUpType: PowerUpType

    init(position: CGPoint, velocity: CGVector, type: PowerUpType) {
        self.powerUpType = type
        super.init(position: position, velocity: velocity)

        // Modify appearance based on type
        switch type {
        case .spread:
            color = .yellow
        case .piercing:
            color = .purple
        case .rapid:
            color = .green
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
