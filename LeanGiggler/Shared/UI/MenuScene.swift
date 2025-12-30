import SpriteKit

class MenuScene: SKScene {

    // MARK: - Properties
    private var titleLabel: SKLabelNode!
    private var subtitleLabel: SKLabelNode!
    private var playButton: MenuButton!
    private var levelButtons: [MenuButton] = []
    private var highScoreLabel: SKLabelNode!
    private var starField: SKNode!

    private let gameManager = GameManager.shared

    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        backgroundColor = GameColors.background

        setupStarField()
        setupTitle()
        setupPlayButton()
        setupLevelSelector()
        setupHighScore()
        setupCredits()

        animateEntrance()
    }

    // MARK: - Setup
    private func setupStarField() {
        starField = SKNode()
        starField.zPosition = ZPosition.stars.rawValue
        addChild(starField)

        for _ in 0..<50 {
            let size = CGFloat.random(min: 1, max: 3)
            let star = SKSpriteNode(
                texture: PixelArtGenerator.shared.createStar(size: size, brightness: CGFloat.random(min: 0.3, max: 1.0))
            )
            star.position = CGPoint(
                x: CGFloat.random(min: 0, max: self.size.width),
                y: CGFloat.random(min: 0, max: self.size.height)
            )
            starField.addChild(star)
        }

        animateStars()
    }

    private func animateStars() {
        let twinkle = SKAction.run { [weak self] in
            self?.starField.children.randomElement()?.run(
                SKAction.sequence([
                    SKAction.fadeAlpha(to: 0.3, duration: 0.2),
                    SKAction.fadeAlpha(to: 1.0, duration: 0.2)
                ])
            )
        }

        run(SKAction.repeatForever(SKAction.sequence([twinkle, SKAction.wait(forDuration: 0.1)])))
    }

    private func setupTitle() {
        titleLabel = SKLabelNode(fontNamed: GameFonts.primary)
        titleLabel.text = "LEAN GIGGLER"
        titleLabel.fontSize = GameFonts.titleSize
        titleLabel.fontColor = .white
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height - 120)
        titleLabel.zPosition = ZPosition.hud.rawValue
        addChild(titleLabel)

        subtitleLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        subtitleLabel.text = "Six Sigma Green Belt Training"
        subtitleLabel.fontSize = GameFonts.bodySize
        subtitleLabel.fontColor = .gray
        subtitleLabel.position = CGPoint(x: size.width / 2, y: size.height - 160)
        subtitleLabel.zPosition = ZPosition.hud.rawValue
        addChild(subtitleLabel)

        // DMAIC subtitle colors
        let dmaicLabel = SKNode()
        dmaicLabel.position = CGPoint(x: size.width / 2, y: size.height - 200)
        dmaicLabel.zPosition = ZPosition.hud.rawValue

        let letters = ["D", "M", "A", "I", "C"]
        let colors = DMAICLevel.allCases.map { $0.color }
        let spacing: CGFloat = 30
        let startX = -CGFloat(letters.count - 1) * spacing / 2

        for (index, letter) in letters.enumerated() {
            let letterNode = SKLabelNode(fontNamed: GameFonts.primary)
            letterNode.text = letter
            letterNode.fontSize = GameFonts.headingSize
            letterNode.fontColor = colors[index]
            letterNode.position = CGPoint(x: startX + CGFloat(index) * spacing, y: 0)
            dmaicLabel.addChild(letterNode)
        }

        addChild(dmaicLabel)
    }

    private func setupPlayButton() {
        playButton = MenuButton(
            text: "START GAME",
            size: CGSize(width: 200, height: 50),
            color: DMAICLevel.define.color
        )
        playButton.position = CGPoint(x: size.width / 2, y: size.height / 2 + 50)
        playButton.action = { [weak self] in
            self?.startGame(level: .define)
        }
        addChild(playButton)
    }

    private func setupLevelSelector() {
        let labelNode = SKLabelNode(fontNamed: GameFonts.secondary)
        labelNode.text = "SELECT LEVEL"
        labelNode.fontSize = GameFonts.smallSize
        labelNode.fontColor = .gray
        labelNode.position = CGPoint(x: size.width / 2, y: size.height / 2 - 20)
        labelNode.zPosition = ZPosition.hud.rawValue
        addChild(labelNode)

        let buttonSize = CGSize(width: 60, height: 40)
        let spacing: CGFloat = 70
        let startX = size.width / 2 - CGFloat(DMAICLevel.allCases.count - 1) * spacing / 2
        let buttonY = size.height / 2 - 70

        for (index, level) in DMAICLevel.allCases.enumerated() {
            let isUnlocked = level.rawValue <= gameManager.unlockedLevels

            let button = MenuButton(
                text: String(level.name.prefix(1)),
                size: buttonSize,
                color: isUnlocked ? level.color : .darkGray
            )
            button.position = CGPoint(x: startX + CGFloat(index) * spacing, y: buttonY)
            button.isEnabled = isUnlocked

            if isUnlocked {
                button.action = { [weak self] in
                    self?.startGame(level: level)
                }
            }

            levelButtons.append(button)
            addChild(button)

            // Level name below button
            let nameLabel = SKLabelNode(fontNamed: GameFonts.secondary)
            nameLabel.text = level.name
            nameLabel.fontSize = 10
            nameLabel.fontColor = isUnlocked ? level.color : .darkGray
            nameLabel.position = CGPoint(x: button.position.x, y: buttonY - 30)
            nameLabel.zPosition = ZPosition.hud.rawValue
            addChild(nameLabel)

            // Lock icon for locked levels
            if !isUnlocked {
                let lockLabel = SKLabelNode(fontNamed: GameFonts.primary)
                lockLabel.text = "🔒"
                lockLabel.fontSize = 16
                lockLabel.position = CGPoint(x: button.position.x + 25, y: buttonY + 10)
                lockLabel.zPosition = ZPosition.hud.rawValue + 1
                addChild(lockLabel)
            }
        }
    }

    private func setupHighScore() {
        let highScore = gameManager.highScore

        highScoreLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        highScoreLabel.text = "HIGH SCORE: \(highScore.formattedWithCommas)"
        highScoreLabel.fontSize = GameFonts.bodySize
        highScoreLabel.fontColor = .yellow
        highScoreLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 140)
        highScoreLabel.zPosition = ZPosition.hud.rawValue
        addChild(highScoreLabel)
    }

    private func setupCredits() {
        let creditsLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        creditsLabel.text = "Blast defects, learn Six Sigma!"
        creditsLabel.fontSize = GameFonts.smallSize
        creditsLabel.fontColor = .gray
        creditsLabel.position = CGPoint(x: size.width / 2, y: 50)
        creditsLabel.zPosition = ZPosition.hud.rawValue
        addChild(creditsLabel)
    }

    // MARK: - Animations
    private func animateEntrance() {
        // Title slide in from top
        let titleTargetY = titleLabel.position.y
        titleLabel.position.y = size.height + 50
        titleLabel.run(SKAction.moveTo(y: titleTargetY, duration: 0.5))

        // Subtitle fade in
        subtitleLabel.alpha = 0
        subtitleLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.fadeIn(withDuration: 0.3)
        ]))

        // Play button scale in
        playButton.setScale(0)
        playButton.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))

        // Level buttons appear one by one
        for (index, button) in levelButtons.enumerated() {
            button.alpha = 0
            button.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.6 + Double(index) * 0.1),
                SKAction.fadeIn(withDuration: 0.2)
            ]))
        }
    }

    // MARK: - Navigation
    private func startGame(level: DMAICLevel) {
        SoundManager.shared.playSound(.buttonPress, on: self)

        let gameScene = GameScene(size: size)
        gameScene.scaleMode = scaleMode

        // Store selected level
        GameManager.shared.startGame(at: level)

        let transition = SKTransition.fade(withDuration: 0.5)
        view?.presentScene(gameScene, transition: transition)
    }
}

// MARK: - Menu Button
class MenuButton: SKNode {

    private let background: SKSpriteNode
    private let label: SKLabelNode
    var action: (() -> Void)?
    var isEnabled: Bool = true {
        didSet {
            alpha = isEnabled ? 1.0 : 0.5
        }
    }

    init(text: String, size: CGSize, color: SKColor) {
        let texture = PixelArtGenerator.shared.createButtonTexture(size: size, color: color)

        background = SKSpriteNode(texture: texture, size: size)
        label = SKLabelNode(fontNamed: GameFonts.primary)
        label.text = text
        label.fontSize = GameFonts.bodySize
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center

        super.init()

        isUserInteractionEnabled = true
        zPosition = ZPosition.hud.rawValue

        addChild(background)
        addChild(label)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    #if os(iOS)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        background.alpha = 0.7
        run(SKAction.scale(to: 0.95, duration: 0.1))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        background.alpha = 1.0
        run(SKAction.scale(to: 1.0, duration: 0.1))
        action?()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 1.0
        run(SKAction.scale(to: 1.0, duration: 0.1))
    }
    #endif

    #if os(macOS)
    override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        background.alpha = 0.7
        run(SKAction.scale(to: 0.95, duration: 0.1))
    }

    override func mouseUp(with event: NSEvent) {
        guard isEnabled else { return }
        background.alpha = 1.0
        run(SKAction.scale(to: 1.0, duration: 0.1))
        action?()
    }
    #endif
}
