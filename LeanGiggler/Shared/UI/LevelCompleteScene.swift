import SpriteKit

class LevelCompleteScene: SKScene {

    // MARK: - Properties
    private let completedLevel: DMAICLevel
    private let gameManager = GameManager.shared
    private var starField: SKNode!

    // MARK: - Initialization
    init(size: CGSize, completedLevel: DMAICLevel) {
        self.completedLevel = completedLevel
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

        SoundManager.shared.playSound(.levelUp, on: self)
    }

    // MARK: - Setup
    private func setupStarField() {
        starField = SKNode()
        starField.zPosition = ZPosition.stars.rawValue
        addChild(starField)

        for _ in 0..<30 {
            let star = SKSpriteNode(
                texture: PixelArtGenerator.shared.createStar(
                    size: CGFloat.random(min: 2, max: 4),
                    brightness: 1.0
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
        // Level Complete Banner
        let bannerNode = SKLabelNode(fontNamed: GameFonts.primary)
        bannerNode.text = "LEVEL COMPLETE!"
        bannerNode.fontSize = GameFonts.titleSize
        bannerNode.fontColor = completedLevel.color
        bannerNode.position = CGPoint(x: size.width / 2, y: size.height - 150)
        bannerNode.zPosition = ZPosition.hud.rawValue
        bannerNode.name = "banner"
        addChild(bannerNode)

        // Level Name
        let levelNameLabel = SKLabelNode(fontNamed: GameFonts.primary)
        levelNameLabel.text = completedLevel.name
        levelNameLabel.fontSize = GameFonts.headingSize
        levelNameLabel.fontColor = completedLevel.color
        levelNameLabel.position = CGPoint(x: size.width / 2, y: size.height - 200)
        levelNameLabel.zPosition = ZPosition.hud.rawValue
        addChild(levelNameLabel)

        // Level Description
        let descLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        descLabel.text = completedLevel.description
        descLabel.fontSize = GameFonts.bodySize
        descLabel.fontColor = .gray
        descLabel.position = CGPoint(x: size.width / 2, y: size.height - 240)
        descLabel.zPosition = ZPosition.hud.rawValue
        descLabel.preferredMaxLayoutWidth = size.width - 60
        descLabel.numberOfLines = 2
        addChild(descLabel)

        // Stats
        setupStats()

        // Buttons
        setupButtons()
    }

    private func setupStats() {
        let statsY = size.height / 2 + 20
        let spacing: CGFloat = 80

        // Score
        createStatLabel(title: "SCORE", value: gameManager.score.formattedWithCommas, x: size.width / 2 - spacing, y: statsY)

        // Accuracy
        let accuracy = String(format: "%.0f%%", gameManager.getAccuracy())
        createStatLabel(title: "ACCURACY", value: accuracy, x: size.width / 2 + spacing, y: statsY)

        // Stars earned (based on accuracy)
        let starsEarned = calculateStars()
        setupStarsDisplay(stars: starsEarned, y: statsY - 80)
    }

    private func createStatLabel(title: String, value: String, x: CGFloat, y: CGFloat) {
        let titleLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        titleLabel.text = title
        titleLabel.fontSize = GameFonts.smallSize
        titleLabel.fontColor = .gray
        titleLabel.position = CGPoint(x: x, y: y + 20)
        titleLabel.zPosition = ZPosition.hud.rawValue
        addChild(titleLabel)

        let valueLabel = SKLabelNode(fontNamed: GameFonts.primary)
        valueLabel.text = value
        valueLabel.fontSize = GameFonts.headingSize
        valueLabel.fontColor = .white
        valueLabel.position = CGPoint(x: x, y: y - 10)
        valueLabel.zPosition = ZPosition.hud.rawValue
        addChild(valueLabel)
    }

    private func calculateStars() -> Int {
        let accuracy = gameManager.getAccuracy()
        if accuracy >= 90 { return 3 }
        if accuracy >= 70 { return 2 }
        if accuracy >= 50 { return 1 }
        return 0
    }

    private func setupStarsDisplay(stars: Int, y: CGFloat) {
        let starSpacing: CGFloat = 40
        let startX = size.width / 2 - CGFloat(2) * starSpacing / 2

        for i in 0..<3 {
            let starLabel = SKLabelNode(fontNamed: GameFonts.primary)
            starLabel.text = i < stars ? "★" : "☆"
            starLabel.fontSize = 40
            starLabel.fontColor = i < stars ? .yellow : .gray
            starLabel.position = CGPoint(x: startX + CGFloat(i) * starSpacing, y: y)
            starLabel.zPosition = ZPosition.hud.rawValue
            starLabel.name = "star_\(i)"
            addChild(starLabel)
        }
    }

    private func setupButtons() {
        let buttonY = size.height / 2 - 150

        // Check if there's a next level
        if let nextLevel = DMAICLevel(rawValue: completedLevel.rawValue + 1) {
            // Continue button
            let continueButton = MenuButton(
                text: "NEXT: \(nextLevel.name)",
                size: CGSize(width: 200, height: 50),
                color: nextLevel.color
            )
            continueButton.position = CGPoint(x: size.width / 2, y: buttonY)
            continueButton.action = { [weak self] in
                self?.continueToNextLevel()
            }
            addChild(continueButton)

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
        } else {
            // Game complete - only menu button
            let completeLabel = SKLabelNode(fontNamed: GameFonts.primary)
            completeLabel.text = "ALL LEVELS COMPLETE!"
            completeLabel.fontSize = GameFonts.bodySize
            completeLabel.fontColor = .yellow
            completeLabel.position = CGPoint(x: size.width / 2, y: buttonY + 30)
            completeLabel.zPosition = ZPosition.hud.rawValue
            addChild(completeLabel)

            let menuButton = MenuButton(
                text: "RETURN TO MENU",
                size: CGSize(width: 200, height: 50),
                color: DMAICLevel.control.color
            )
            menuButton.position = CGPoint(x: size.width / 2, y: buttonY - 30)
            menuButton.action = { [weak self] in
                self?.returnToMenu()
            }
            addChild(menuButton)
        }
    }

    // MARK: - Animations
    private func animateEntrance() {
        // Banner animation
        if let banner = childNode(withName: "banner") {
            banner.setScale(0)
            banner.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.2),
                SKAction.scale(to: 1.2, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.1)
            ]))
        }

        // Star animations
        for i in 0..<3 {
            if let star = childNode(withName: "star_\(i)") {
                star.setScale(0)
                star.run(SKAction.sequence([
                    SKAction.wait(forDuration: 0.5 + Double(i) * 0.2),
                    SKAction.scale(to: 1.5, duration: 0.2),
                    SKAction.scale(to: 1.0, duration: 0.1)
                ]))
            }
        }

        // Celebration particles
        createCelebrationParticles()
    }

    private func createCelebrationParticles() {
        let colors: [SKColor] = [.yellow, .cyan, .magenta, .green, .orange]

        for _ in 0..<20 {
            let particle = SKSpriteNode(color: colors.randomElement()!, size: CGSize(width: 8, height: 8))
            particle.position = CGPoint(x: size.width / 2, y: size.height / 2)
            particle.zPosition = ZPosition.particles.rawValue
            addChild(particle)

            let angle = CGFloat.random(min: 0, max: .pi * 2)
            let distance = CGFloat.random(min: 100, max: 200)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 1.0)
            let fade = SKAction.fadeOut(withDuration: 1.0)
            let rotate = SKAction.rotate(byAngle: .pi * 4, duration: 1.0)
            let group = SKAction.group([move, fade, rotate])
            let remove = SKAction.removeFromParent()

            move.timingMode = .easeOut

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    // MARK: - Navigation
    private func continueToNextLevel() {
        SoundManager.shared.playSound(.buttonPress, on: self)

        gameManager.advanceToNextLevel()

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
