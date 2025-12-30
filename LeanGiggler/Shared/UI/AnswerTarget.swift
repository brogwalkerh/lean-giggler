import SpriteKit

// MARK: - Answer Target
// Visual representation of an answer attached to an enemy
class AnswerTarget: SKNode {

    // MARK: - Properties
    let answer: String
    let isCorrect: Bool

    private var background: SKShapeNode!
    private var label: SKLabelNode!
    private var glowEffect: SKEffectNode?

    // MARK: - Initialization
    init(answer: String, isCorrect: Bool, level: DMAICLevel) {
        self.answer = answer
        self.isCorrect = isCorrect

        super.init()

        setupBackground(level: level)
        setupLabel()
        setupAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupBackground(level: DMAICLevel) {
        let padding: CGFloat = 12
        let minWidth: CGFloat = 80
        let estimatedWidth = max(CGFloat(answer.count) * 10 + padding * 2, minWidth)
        let height: CGFloat = 32

        background = SKShapeNode(rectOf: CGSize(width: estimatedWidth, height: height), cornerRadius: 6)

        // Color based on whether it's correct (but don't reveal this to player!)
        // Use level color for all answers
        background.fillColor = SKColor.black.withAlphaComponent(0.8)
        background.strokeColor = level.color
        background.lineWidth = 2
        background.glowWidth = 1

        addChild(background)
    }

    private func setupLabel() {
        label = SKLabelNode(fontNamed: GameFonts.pixel)
        label.text = answer
        label.fontSize = GameFonts.smallSize
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center

        addChild(label)
    }

    private func setupAnimation() {
        // Subtle pulsing glow
        let pulseGlow = SKAction.sequence([
            SKAction.run { [weak self] in
                self?.background.glowWidth = 2
            },
            SKAction.wait(forDuration: 0.5),
            SKAction.run { [weak self] in
                self?.background.glowWidth = 1
            },
            SKAction.wait(forDuration: 0.5)
        ])

        run(SKAction.repeatForever(pulseGlow))
    }

    // MARK: - Feedback
    func showCorrectFeedback() {
        background.fillColor = GameColors.correctAnswer.withAlphaComponent(0.8)
        background.strokeColor = GameColors.correctAnswer

        let flash = SKAction.sequence([
            SKAction.fadeAlpha(to: 1.5, duration: 0.1),
            SKAction.fadeAlpha(to: 1.0, duration: 0.1)
        ])

        run(SKAction.repeat(flash, count: 3))
    }

    func showWrongFeedback() {
        background.fillColor = GameColors.wrongAnswer.withAlphaComponent(0.8)
        background.strokeColor = GameColors.wrongAnswer

        shake(duration: 0.3, intensity: 5)
    }

    // MARK: - Highlight
    func highlight() {
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.2)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.2)

        run(SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown])), withKey: "highlight")
    }

    func removeHighlight() {
        removeAction(forKey: "highlight")
        run(SKAction.scale(to: 1.0, duration: 0.1))
    }
}

// MARK: - Answer Selection Indicator
class AnswerSelectionIndicator: SKNode {

    private var arrow: SKSpriteNode!

    override init() {
        super.init()
        setupArrow()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupArrow() {
        // Create a simple arrow indicator
        arrow = SKSpriteNode(color: .yellow, size: CGSize(width: 10, height: 20))

        // Add bouncing animation
        let bounce = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 5, duration: 0.3),
            SKAction.moveBy(x: 0, y: -5, duration: 0.3)
        ])

        arrow.run(SKAction.repeatForever(bounce))
        addChild(arrow)
    }

    func pointTo(_ node: SKNode) {
        guard let parent = parent, let nodeParent = node.parent else { return }

        let targetPosition = parent.convert(node.position, from: nodeParent)
        position = CGPoint(x: targetPosition.x, y: targetPosition.y + 40)
    }
}

// MARK: - Power-Up Indicator
class PowerUpIndicator: SKNode {

    enum PowerUpType {
        case extraLife
        case doublePoints
        case shield
        case slowMotion
    }

    let type: PowerUpType
    private var icon: SKSpriteNode!
    private var label: SKLabelNode!

    init(type: PowerUpType) {
        self.type = type
        super.init()
        setupIcon()
        setupLabel()
        animate()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupIcon() {
        let size = CGSize(width: 24, height: 24)
        let color: SKColor

        switch type {
        case .extraLife:
            color = .red
        case .doublePoints:
            color = .yellow
        case .shield:
            color = .cyan
        case .slowMotion:
            color = .purple
        }

        icon = SKSpriteNode(color: color, size: size)
        icon.zPosition = 1
        addChild(icon)
    }

    private func setupLabel() {
        label = SKLabelNode(fontNamed: GameFonts.pixel)

        switch type {
        case .extraLife:
            label.text = "+1"
        case .doublePoints:
            label.text = "x2"
        case .shield:
            label.text = "SH"
        case .slowMotion:
            label.text = "SL"
        }

        label.fontSize = GameFonts.smallSize
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 2
        addChild(label)
    }

    private func animate() {
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 2)
        icon.run(SKAction.repeatForever(rotate))

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        run(SKAction.repeatForever(pulse))
    }
}
