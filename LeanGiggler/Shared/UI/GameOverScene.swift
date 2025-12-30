import SpriteKit

class GameOverScene: SKScene {

    // MARK: - Properties
    private let finalScore: Int
    private let gameManager = GameManager.shared
    private var isNewHighScore: Bool = false

    // MARK: - Initialization
    init(size: CGSize, finalScore: Int) {
        self.finalScore = finalScore
        self.isNewHighScore = finalScore > GameManager.shared.highScore
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        backgroundColor = GameColors.background

        setupStarField()
        setupContent()
        animateEntrance()

        SoundManager.shared.playSound(.gameOver, on: self)
    }

    // MARK: - Setup
    private func setupStarField() {
        let starField = SKNode()
        starField.zPosition = ZPosition.stars.rawValue
        addChild(starField)

        for _ in 0..<30 {
            let star = SKSpriteNode(
                texture: PixelArtGenerator.shared.createStar(
                    size: CGFloat.random(min: 1, max: 3),
                    brightness: CGFloat.random(min: 0.2, max: 0.6)
                )
            )
            star.position = CGPoint(
                x: CGFloat.random(min: 0, max: size.width),
                y: CGFloat.random(min: 0, max: size.height)
            )
            starField.addChild(star)
        }
    }

    private func setupContent() {
        // Game Over Title
        let gameOverLabel = SKLabelNode(fontNamed: GameFonts.primary)
        gameOverLabel.text = "GAME OVER"
        gameOverLabel.fontSize = GameFonts.titleSize
        gameOverLabel.fontColor = .red
        gameOverLabel.position = CGPoint(x: size.width / 2, y: size.height - 150)
        gameOverLabel.zPosition = ZPosition.hud.rawValue
        gameOverLabel.name = "gameOver"
        addChild(gameOverLabel)

        // Level reached
        let levelLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        levelLabel.text = "Level Reached: \(gameManager.currentLevel.name)"
        levelLabel.fontSize = GameFonts.bodySize
        levelLabel.fontColor = gameManager.currentLevel.color
        levelLabel.position = CGPoint(x: size.width / 2, y: size.height - 200)
        levelLabel.zPosition = ZPosition.hud.rawValue
        addChild(levelLabel)

        // Score display
        setupScoreDisplay()

        // New high score indicator
        if isNewHighScore {
            setupNewHighScoreIndicator()
        }

        // Statistics
        setupStatistics()

        // Buttons
        setupButtons()

        // Motivational message
        setupMotivationalMessage()
    }

    private func setupScoreDisplay() {
        let scoreTitleLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        scoreTitleLabel.text = "FINAL SCORE"
        scoreTitleLabel.fontSize = GameFonts.bodySize
        scoreTitleLabel.fontColor = .gray
        scoreTitleLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 80)
        scoreTitleLabel.zPosition = ZPosition.hud.rawValue
        addChild(scoreTitleLabel)

        let scoreLabel = SKLabelNode(fontNamed: GameFonts.primary)
        scoreLabel.text = finalScore.formattedWithCommas
        scoreLabel.fontSize = 60
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 30)
        scoreLabel.zPosition = ZPosition.hud.rawValue
        scoreLabel.name = "score"
        addChild(scoreLabel)
    }

    private func setupNewHighScoreIndicator() {
        let highScoreLabel = SKLabelNode(fontNamed: GameFonts.primary)
        highScoreLabel.text = "★ NEW HIGH SCORE! ★"
        highScoreLabel.fontSize = GameFonts.headingSize
        highScoreLabel.fontColor = .yellow
        highScoreLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 20)
        highScoreLabel.zPosition = ZPosition.hud.rawValue
        highScoreLabel.name = "newHighScore"
        addChild(highScoreLabel)

        // Pulsing animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        highScoreLabel.run(SKAction.repeatForever(pulse))
    }

    private func setupStatistics() {
        let statsY = size.height / 2 - 80
        let spacing: CGFloat = 100

        // Questions answered
        let questionsLabel = createStatNode(
            title: "QUESTIONS",
            value: "\(gameManager.questionsAnswered)"
        )
        questionsLabel.position = CGPoint(x: size.width / 2 - spacing, y: statsY)
        addChild(questionsLabel)

        // Accuracy
        let accuracy = String(format: "%.0f%%", gameManager.getAccuracy())
        let accuracyLabel = createStatNode(
            title: "ACCURACY",
            value: accuracy
        )
        accuracyLabel.position = CGPoint(x: size.width / 2 + spacing, y: statsY)
        addChild(accuracyLabel)
    }

    private func createStatNode(title: String, value: String) -> SKNode {
        let container = SKNode()
        container.zPosition = ZPosition.hud.rawValue

        let titleLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        titleLabel.text = title
        titleLabel.fontSize = GameFonts.smallSize
        titleLabel.fontColor = .gray
        titleLabel.position = CGPoint(x: 0, y: 15)
        container.addChild(titleLabel)

        let valueLabel = SKLabelNode(fontNamed: GameFonts.primary)
        valueLabel.text = value
        valueLabel.fontSize = GameFonts.headingSize
        valueLabel.fontColor = .white
        valueLabel.position = CGPoint(x: 0, y: -15)
        container.addChild(valueLabel)

        return container
    }

    private func setupButtons() {
        let buttonY = size.height / 2 - 180

        // Try Again button
        let retryButton = MenuButton(
            text: "TRY AGAIN",
            size: CGSize(width: 180, height: 50),
            color: DMAICLevel.define.color
        )
        retryButton.position = CGPoint(x: size.width / 2, y: buttonY)
        retryButton.action = { [weak self] in
            self?.retryGame()
        }
        addChild(retryButton)

        // Menu button
        let menuButton = MenuButton(
            text: "MENU",
            size: CGSize(width: 120, height: 40),
            color: .gray
        )
        menuButton.position = CGPoint(x: size.width / 2, y: buttonY - 60)
        menuButton.action = { [weak self] in
            self?.returnToMenu()
        }
        addChild(menuButton)
    }

    private func setupMotivationalMessage() {
        let messages: [String]

        let accuracy = gameManager.getAccuracy()
        if accuracy >= 80 {
            messages = [
                "Great knowledge of Six Sigma!",
                "You're on your way to certification!",
                "Excellent process thinking!"
            ]
        } else if accuracy >= 60 {
            messages = [
                "Good effort! Keep practicing!",
                "You're learning the DMAIC way!",
                "Practice makes perfect!"
            ]
        } else {
            messages = [
                "Don't give up! Review the concepts.",
                "Every expert was once a beginner.",
                "Focus on one phase at a time."
            ]
        }

        let messageLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        messageLabel.text = messages.randomElement() ?? messages[0]
        messageLabel.fontSize = GameFonts.bodySize
        messageLabel.fontColor = .cyan
        messageLabel.position = CGPoint(x: size.width / 2, y: 80)
        messageLabel.zPosition = ZPosition.hud.rawValue
        messageLabel.preferredMaxLayoutWidth = size.width - 40
        messageLabel.numberOfLines = 2
        addChild(messageLabel)
    }

    // MARK: - Animations
    private func animateEntrance() {
        // Game Over shake
        if let gameOverNode = childNode(withName: "gameOver") {
            gameOverNode.shake(duration: 0.5, intensity: 10)
        }

        // Score count up animation
        if let scoreNode = childNode(withName: "score") as? SKLabelNode {
            animateScoreCountUp(label: scoreNode, to: finalScore)
        }

        // High score glow
        if isNewHighScore, let highScoreNode = childNode(withName: "newHighScore") {
            highScoreNode.alpha = 0
            highScoreNode.run(SKAction.sequence([
                SKAction.wait(forDuration: 1.0),
                SKAction.fadeIn(withDuration: 0.5)
            ]))

            // Celebration particles
            run(SKAction.sequence([
                SKAction.wait(forDuration: 1.0),
                SKAction.run { [weak self] in
                    self?.createCelebrationParticles()
                }
            ]))
        }
    }

    private func animateScoreCountUp(label: SKLabelNode, to target: Int) {
        let duration: TimeInterval = 1.0
        let steps = 20
        let increment = target / steps
        var currentValue = 0

        let countAction = SKAction.repeat(SKAction.sequence([
            SKAction.run {
                currentValue = min(currentValue + increment, target)
                label.text = currentValue.formattedWithCommas
            },
            SKAction.wait(forDuration: duration / Double(steps))
        ]), count: steps)

        let finalizeAction = SKAction.run {
            label.text = target.formattedWithCommas
        }

        label.run(SKAction.sequence([countAction, finalizeAction]))
    }

    private func createCelebrationParticles() {
        let colors: [SKColor] = [.yellow, .orange, .red, .magenta]

        for _ in 0..<15 {
            let particle = SKSpriteNode(color: colors.randomElement()!, size: CGSize(width: 6, height: 6))
            particle.position = CGPoint(x: size.width / 2, y: size.height / 2)
            particle.zPosition = ZPosition.particles.rawValue
            addChild(particle)

            let angle = CGFloat.random(min: 0, max: .pi * 2)
            let distance = CGFloat.random(min: 80, max: 150)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.8)
            let fade = SKAction.fadeOut(withDuration: 0.8)
            let group = SKAction.group([move, fade])
            let remove = SKAction.removeFromParent()

            move.timingMode = .easeOut

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    // MARK: - Navigation
    private func retryGame() {
        SoundManager.shared.playSound(.buttonPress, on: self)

        gameManager.startGame(at: gameManager.currentLevel)

        let gameScene = GameScene(size: size)
        gameScene.scaleMode = scaleMode

        let transition = SKTransition.fade(withDuration: 0.5)
        view?.presentScene(gameScene, transition: transition)
    }

    private func returnToMenu() {
        SoundManager.shared.playSound(.buttonPress, on: self)

        gameManager.returnToMenu()

        let menuScene = MenuScene(size: size)
        menuScene.scaleMode = scaleMode

        let transition = SKTransition.fade(withDuration: 0.5)
        view?.presentScene(menuScene, transition: transition)
    }
}
