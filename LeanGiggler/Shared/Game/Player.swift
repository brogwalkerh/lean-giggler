import SpriteKit

class Player: SKSpriteNode {

    // MARK: - Properties
    private var lives: Int = GameConstants.playerStartingLives
    private var lastFireTime: TimeInterval = 0
    private var isInvulnerable: Bool = false
    private var engineFlame: SKSpriteNode?

    var currentLives: Int { lives }
    var canFire: Bool { true }

    // MARK: - Initialization
    init() {
        let texture = PixelArtGenerator.shared.createPlayerShip()
        super.init(texture: texture, color: .clear, size: CGSize(width: 48, height: 48))

        name = NodeName.player
        zPosition = ZPosition.player.rawValue

        setupPhysics()
        setupEngineFlame()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: size.width * 0.6, height: size.height * 0.8))
        physicsBody?.isDynamic = true
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.contactTestBitMask = PhysicsCategory.enemy
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
    }

    private func setupEngineFlame() {
        // Create animated engine flame
        engineFlame = SKSpriteNode(color: .orange, size: CGSize(width: 12, height: 16))
        engineFlame?.position = CGPoint(x: 0, y: -size.height / 2 - 8)
        engineFlame?.zPosition = -1

        if let flame = engineFlame {
            addChild(flame)
            animateEngineFlame()
        }
    }

    private func animateEngineFlame() {
        guard let flame = engineFlame else { return }

        let flicker = SKAction.sequence([
            SKAction.run { [weak flame] in
                flame?.color = .orange
                flame?.size.height = CGFloat.random(min: 12, max: 20)
            },
            SKAction.wait(forDuration: 0.05),
            SKAction.run { [weak flame] in
                flame?.color = .yellow
                flame?.size.height = CGFloat.random(min: 12, max: 20)
            },
            SKAction.wait(forDuration: 0.05)
        ])

        flame.run(SKAction.repeatForever(flicker))
    }

    // MARK: - Movement
    func move(to position: CGPoint, in sceneSize: CGSize) {
        let margin: CGFloat = size.width / 2
        let clampedX = position.x.clamped(to: margin...(sceneSize.width - margin))
        let clampedY = position.y.clamped(to: margin...(sceneSize.height * 0.4))

        self.position = CGPoint(x: clampedX, y: clampedY)
    }

    func moveHorizontally(by delta: CGFloat, in sceneSize: CGSize) {
        let margin: CGFloat = size.width / 2
        let newX = (position.x + delta).clamped(to: margin...(sceneSize.width - margin))
        position.x = newX
    }

    // MARK: - Firing
    func fire(currentTime: TimeInterval) -> Projectile? {
        guard currentTime - lastFireTime >= GameConstants.playerFireRate else { return nil }

        lastFireTime = currentTime

        let projectile = Projectile(
            position: CGPoint(x: position.x, y: position.y + size.height / 2),
            velocity: CGVector(dx: 0, dy: GameConstants.projectileSpeed)
        )

        // Firing animation
        pulse(scale: 1.1, duration: 0.1)

        return projectile
    }

    // MARK: - Damage
    func takeDamage() -> Bool {
        guard !isInvulnerable else { return false }

        lives -= 1

        // Start invulnerability period
        isInvulnerable = true

        // Flash effect
        let flashAction = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.1),
            SKAction.fadeAlpha(to: 1.0, duration: 0.1)
        ])
        let repeatFlash = SKAction.repeat(flashAction, count: 5)

        run(repeatFlash) { [weak self] in
            self?.isInvulnerable = false
        }

        shake(duration: 0.3, intensity: 5)

        return lives <= 0
    }

    func heal() {
        lives = min(lives + 1, GameConstants.playerStartingLives)
    }

    func reset() {
        lives = GameConstants.playerStartingLives
        isInvulnerable = false
        alpha = 1.0
        removeAllActions()
        setupEngineFlame()
    }

    // MARK: - Effects
    func showPowerUpEffect() {
        let glow = SKSpriteNode(color: .cyan, size: size * 1.5)
        glow.alpha = 0.5
        glow.zPosition = -1
        addChild(glow)

        let fadeOut = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()
        glow.run(SKAction.sequence([fadeOut, remove]))
    }
}
