import SpriteKit

class Enemy: SKSpriteNode {

    // MARK: - Properties
    let answer: String
    let isCorrect: Bool
    private var answerLabel: SKLabelNode?
    private var answerBackground: SKShapeNode?
    private let baseSpeed: CGFloat

    var speed: CGFloat {
        baseSpeed
    }

    // MARK: - Initialization
    init(answer: String, isCorrect: Bool, level: DMAICLevel) {
        self.answer = answer
        self.isCorrect = isCorrect
        self.baseSpeed = GameConstants.enemySpeed * level.enemySpeedMultiplier

        let enemyColor = isCorrect ? level.color : SKColor(red: 0.7, green: 0.2, blue: 0.2, alpha: 1.0)
        let texture = PixelArtGenerator.shared.createEnemy(color: enemyColor)

        super.init(texture: texture, color: .clear, size: CGSize(width: 40, height: 40))

        name = NodeName.enemy
        zPosition = ZPosition.enemies.rawValue

        setupPhysics()
        setupAnswerLabel()
        setupAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = true
        physicsBody?.categoryBitMask = PhysicsCategory.enemy
        physicsBody?.contactTestBitMask = PhysicsCategory.projectile | PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.affectedByGravity = false
    }

    private func setupAnswerLabel() {
        // Create background for answer
        let padding: CGFloat = 8
        let labelWidth = max(CGFloat(answer.count) * 12 + padding * 2, 60)

        answerBackground = SKShapeNode(rectOf: CGSize(width: labelWidth, height: 24), cornerRadius: 4)
        answerBackground?.fillColor = SKColor.black.withAlphaComponent(0.7)
        answerBackground?.strokeColor = .white
        answerBackground?.lineWidth = 1
        answerBackground?.position = CGPoint(x: 0, y: size.height / 2 + 16)
        answerBackground?.zPosition = 1

        if let bg = answerBackground {
            addChild(bg)
        }

        // Create answer label
        answerLabel = SKLabelNode(fontNamed: GameFonts.pixel)
        answerLabel?.text = answer
        answerLabel?.fontSize = GameFonts.smallSize
        answerLabel?.fontColor = .white
        answerLabel?.verticalAlignmentMode = .center
        answerLabel?.horizontalAlignmentMode = .center
        answerLabel?.position = CGPoint(x: 0, y: size.height / 2 + 16)
        answerLabel?.zPosition = 2
        answerLabel?.name = NodeName.answerLabel

        if let label = answerLabel {
            addChild(label)
        }
    }

    private func setupAnimation() {
        // Bobbing animation
        let moveUp = SKAction.moveBy(x: 0, y: 5, duration: 0.5)
        let moveDown = SKAction.moveBy(x: 0, y: -5, duration: 0.5)
        moveUp.timingMode = .easeInEaseOut
        moveDown.timingMode = .easeInEaseOut
        let bob = SKAction.sequence([moveUp, moveDown])
        run(SKAction.repeatForever(bob))

        // Slight rotation
        let rotateLeft = SKAction.rotate(byAngle: 0.1, duration: 0.3)
        let rotateRight = SKAction.rotate(byAngle: -0.1, duration: 0.3)
        let wiggle = SKAction.sequence([rotateLeft, rotateRight, rotateRight, rotateLeft])
        run(SKAction.repeatForever(wiggle))
    }

    // MARK: - Movement
    func startMoving() {
        // Move downward
        let moveAction = SKAction.moveBy(x: 0, y: -1, duration: 1 / Double(speed))
        run(SKAction.repeatForever(moveAction), withKey: "movement")
    }

    func stopMoving() {
        removeAction(forKey: "movement")
    }

    // MARK: - Destruction
    func explode(in scene: SKScene) {
        // Stop all actions
        removeAllActions()

        // Create explosion effect
        SoundManager.shared.createVisualFeedback(for: .explosion, at: position, in: scene)

        // Show correct/wrong indicator
        if isCorrect {
            SoundManager.shared.createVisualFeedback(for: .correct, at: position, in: scene)
        } else {
            SoundManager.shared.createVisualFeedback(for: .wrong, at: position, in: scene)
        }

        // Fade out and remove
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let scaleDown = SKAction.scale(to: 0.1, duration: 0.2)
        let group = SKAction.group([fadeOut, scaleDown])
        let remove = SKAction.removeFromParent()

        run(SKAction.sequence([group, remove]))
    }

    // MARK: - Highlight
    func highlight() {
        let glow = SKSpriteNode(color: isCorrect ? .green : .red, size: size * 1.3)
        glow.alpha = 0.3
        glow.zPosition = -1
        insertChild(glow, at: 0)

        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.5, duration: 0.2),
            SKAction.fadeAlpha(to: 0.3, duration: 0.2)
        ])
        glow.run(SKAction.repeatForever(pulse))
    }
}

// MARK: - Enemy Wave
class EnemyWave {
    let enemies: [Enemy]
    let formation: Formation

    enum Formation {
        case horizontal
        case vShape
        case random
        case diagonal
    }

    init(question: Question, level: DMAICLevel, formation: Formation = .horizontal) {
        self.formation = formation

        var allAnswers = question.wrongAnswers
        allAnswers.append(question.correctAnswer)
        allAnswers.shuffle()

        self.enemies = allAnswers.map { answer in
            Enemy(
                answer: answer,
                isCorrect: answer == question.correctAnswer,
                level: level
            )
        }
    }

    func positionEnemies(in sceneSize: CGSize) {
        let topY = sceneSize.height - 100
        let spacing = sceneSize.width / CGFloat(enemies.count + 1)

        switch formation {
        case .horizontal:
            for (index, enemy) in enemies.enumerated() {
                enemy.position = CGPoint(
                    x: spacing * CGFloat(index + 1),
                    y: topY
                )
            }

        case .vShape:
            let centerX = sceneSize.width / 2
            for (index, enemy) in enemies.enumerated() {
                let offset = CGFloat(index) - CGFloat(enemies.count - 1) / 2
                enemy.position = CGPoint(
                    x: centerX + offset * spacing * 0.8,
                    y: topY - abs(offset) * 30
                )
            }

        case .random:
            for enemy in enemies {
                enemy.position = CGPoint(
                    x: CGFloat.random(min: 50, max: sceneSize.width - 50),
                    y: CGFloat.random(min: topY - 50, max: topY)
                )
            }

        case .diagonal:
            for (index, enemy) in enemies.enumerated() {
                enemy.position = CGPoint(
                    x: spacing * CGFloat(index + 1),
                    y: topY - CGFloat(index) * 20
                )
            }
        }
    }

    func startMoving() {
        enemies.forEach { $0.startMoving() }
    }
}
