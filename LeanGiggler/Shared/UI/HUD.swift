import SpriteKit

class HUD: SKNode {

    // MARK: - Properties
    private let sceneSize: CGSize

    private var scoreLabel: SKLabelNode!
    private var livesContainer: SKNode!
    private var questionLabel: SKLabelNode!
    private var levelLabel: SKLabelNode!
    private var progressBar: SKShapeNode!
    private var progressFill: SKShapeNode!
    private var comboLabel: SKLabelNode!

    var pauseButton: HUDButton!

    // MARK: - Initialization
    init(sceneSize: CGSize) {
        self.sceneSize = sceneSize
        super.init()

        setupScoreDisplay()
        setupLivesDisplay()
        setupQuestionDisplay()
        setupLevelDisplay()
        setupProgressBar()
        setupPauseButton()
        setupComboDisplay()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func setupScoreDisplay() {
        let scoreContainer = SKNode()
        scoreContainer.position = CGPoint(x: 20, y: sceneSize.height - 40)
        addChild(scoreContainer)

        let scoreTitleLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        scoreTitleLabel.text = "SCORE"
        scoreTitleLabel.fontSize = GameFonts.smallSize
        scoreTitleLabel.fontColor = .gray
        scoreTitleLabel.horizontalAlignmentMode = .left
        scoreTitleLabel.position = CGPoint(x: 0, y: 20)
        scoreContainer.addChild(scoreTitleLabel)

        scoreLabel = SKLabelNode(fontNamed: GameFonts.primary)
        scoreLabel.text = "0"
        scoreLabel.fontSize = GameFonts.headingSize
        scoreLabel.fontColor = GameColors.hudText
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = .zero
        scoreContainer.addChild(scoreLabel)
    }

    private func setupLivesDisplay() {
        livesContainer = SKNode()
        livesContainer.position = CGPoint(x: sceneSize.width - 20, y: sceneSize.height - 40)
        addChild(livesContainer)

        updateLivesDisplay(GameConstants.playerStartingLives)
    }

    private func updateLivesDisplay(_ lives: Int) {
        livesContainer.removeAllChildren()

        let heartSize = CGSize(width: 20, height: 20)
        let spacing: CGFloat = 25

        for i in 0..<GameConstants.playerStartingLives {
            let filled = i < lives
            let heartTexture = PixelArtGenerator.shared.createHeart(size: heartSize, filled: filled)
            let heart = SKSpriteNode(texture: heartTexture, size: heartSize)
            heart.position = CGPoint(x: -CGFloat(i) * spacing, y: 0)
            livesContainer.addChild(heart)
        }
    }

    private func setupQuestionDisplay() {
        let questionBackground = SKShapeNode(rectOf: CGSize(width: sceneSize.width - 40, height: 60), cornerRadius: 8)
        questionBackground.fillColor = SKColor.black.withAlphaComponent(0.7)
        questionBackground.strokeColor = GameColors.hudText.withAlphaComponent(0.3)
        questionBackground.lineWidth = 2
        questionBackground.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height - 120)
        addChild(questionBackground)

        questionLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        questionLabel.text = "Loading question..."
        questionLabel.fontSize = GameFonts.bodySize
        questionLabel.fontColor = GameColors.hudText
        questionLabel.horizontalAlignmentMode = .center
        questionLabel.verticalAlignmentMode = .center
        questionLabel.position = questionBackground.position
        questionLabel.preferredMaxLayoutWidth = sceneSize.width - 60
        questionLabel.numberOfLines = 2
        addChild(questionLabel)
    }

    private func setupLevelDisplay() {
        levelLabel = SKLabelNode(fontNamed: GameFonts.primary)
        levelLabel.text = "DEFINE"
        levelLabel.fontSize = GameFonts.hudSize
        levelLabel.fontColor = DMAICLevel.define.color
        levelLabel.horizontalAlignmentMode = .center
        levelLabel.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height - 160)
        addChild(levelLabel)
    }

    private func setupProgressBar() {
        let barWidth: CGFloat = 200
        let barHeight: CGFloat = 8

        progressBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 4)
        progressBar.fillColor = SKColor.darkGray
        progressBar.strokeColor = .clear
        progressBar.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height - 180)
        addChild(progressBar)

        progressFill = SKShapeNode(rectOf: CGSize(width: 0, height: barHeight - 2), cornerRadius: 3)
        progressFill.fillColor = DMAICLevel.define.color
        progressFill.strokeColor = .clear
        progressFill.position = CGPoint(x: -barWidth / 2 + 1, y: 0)
        progressBar.addChild(progressFill)
    }

    private func setupPauseButton() {
        pauseButton = HUDButton(
            text: "II",
            size: CGSize(width: 40, height: 40)
        )
        pauseButton.position = CGPoint(x: sceneSize.width - 30, y: sceneSize.height - 90)
        addChild(pauseButton)
    }

    private func setupComboDisplay() {
        comboLabel = SKLabelNode(fontNamed: GameFonts.primary)
        comboLabel.text = ""
        comboLabel.fontSize = GameFonts.headingSize
        comboLabel.fontColor = .yellow
        comboLabel.horizontalAlignmentMode = .center
        comboLabel.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        comboLabel.alpha = 0
        addChild(comboLabel)
    }

    // MARK: - Update Methods
    func updateScore(_ score: Int) {
        let oldScore = Int(scoreLabel.text ?? "0") ?? 0

        if score > oldScore {
            // Animate score increase
            scoreLabel.pulse(scale: 1.2, duration: 0.2)
        }

        scoreLabel.text = score.formattedWithCommas
    }

    func updateLives(_ lives: Int) {
        updateLivesDisplay(lives)

        // Shake on life lost
        if lives < GameConstants.playerStartingLives {
            livesContainer.shake(duration: 0.3, intensity: 3)
        }
    }

    func updateQuestion(_ text: String) {
        questionLabel.text = text

        // Fade in animation
        questionLabel.alpha = 0
        questionLabel.run(SKAction.fadeIn(withDuration: 0.3))
    }

    func updateLevel(_ level: DMAICLevel) {
        levelLabel.text = level.name
        levelLabel.fontColor = level.color

        // Update progress bar color
        progressFill.fillColor = level.color

        // Pulse animation
        levelLabel.pulse(scale: 1.3, duration: 0.3)
    }

    func updateProgress(_ progress: Double) {
        let barWidth: CGFloat = 200
        let fillWidth = CGFloat(progress) * (barWidth - 2)

        // Animate progress fill
        let newPath = CGPath(
            roundedRect: CGRect(x: 0, y: -3, width: max(fillWidth, 1), height: 6),
            cornerWidth: 3,
            cornerHeight: 3,
            transform: nil
        )

        progressFill.run(SKAction.customAction(withDuration: 0.3) { node, time in
            if let shape = node as? SKShapeNode {
                let progress = time / 0.3
                let currentWidth = CGFloat(progress) * fillWidth
                shape.path = CGPath(
                    roundedRect: CGRect(x: 0, y: -3, width: max(currentWidth, 1), height: 6),
                    cornerWidth: 3,
                    cornerHeight: 3,
                    transform: nil
                )
            }
        })
    }

    func showCombo(_ count: Int) {
        guard count > 1 else {
            comboLabel.alpha = 0
            return
        }

        comboLabel.text = "\(count)x COMBO!"
        comboLabel.alpha = 1

        let scaleUp = SKAction.scale(to: 1.5, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        let fadeOut = SKAction.fadeOut(withDuration: 0.5)
        let sequence = SKAction.sequence([scaleUp, scaleDown, SKAction.wait(forDuration: 0.3), fadeOut])

        comboLabel.run(sequence)
    }
}

// MARK: - HUD Button
class HUDButton: SKNode {

    private let background: SKSpriteNode
    private let label: SKLabelNode
    var action: (() -> Void)?

    init(text: String, size: CGSize) {
        let texture = PixelArtGenerator.shared.createButtonTexture(
            size: size,
            color: SKColor(red: 0.3, green: 0.3, blue: 0.4, alpha: 1.0)
        )

        background = SKSpriteNode(texture: texture, size: size)
        label = SKLabelNode(fontNamed: GameFonts.primary)
        label.text = text
        label.fontSize = GameFonts.hudSize
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center

        super.init()

        isUserInteractionEnabled = true

        addChild(background)
        addChild(label)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func contains(_ point: CGPoint) -> Bool {
        let localPoint = convert(point, from: parent!)
        return background.contains(localPoint)
    }

    #if os(iOS)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 0.7
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 1.0
        action?()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 1.0
    }
    #endif

    #if os(macOS)
    override func mouseDown(with event: NSEvent) {
        background.alpha = 0.7
    }

    override func mouseUp(with event: NSEvent) {
        background.alpha = 1.0
        action?()
    }
    #endif
}
