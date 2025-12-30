import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Properties
    private var player: Player!
    private var hud: HUD!
    private var currentEnemies: [Enemy] = []
    private var projectiles: [Projectile] = []
    private var starField: SKNode!

    private var lastUpdateTime: TimeInterval = 0
    private var gameManager = GameManager.shared

    private var isGameActive: Bool = false
    private var touchStartPosition: CGPoint?

    #if os(macOS)
    private var keysPressed: Set<UInt16> = []
    #endif

    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        setupScene()
        setupPhysics()
        setupStarField()
        setupPlayer()
        setupHUD()

        gameManager.delegate = self
        startGame()
    }

    // MARK: - Setup
    private func setupScene() {
        backgroundColor = GameColors.background
        anchorPoint = CGPoint(x: 0, y: 0)
    }

    private func setupPhysics() {
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        // Create boundary
        let boundary = SKPhysicsBody(edgeLoopFrom: frame)
        boundary.categoryBitMask = PhysicsCategory.wall
        physicsBody = boundary
    }

    private func setupStarField() {
        starField = SKNode()
        starField.name = NodeName.starField
        starField.zPosition = ZPosition.stars.rawValue
        addChild(starField)

        // Create multiple layers of stars for parallax
        createStarLayer(count: 30, speedMultiplier: 0.5, brightness: 0.3, size: 1)
        createStarLayer(count: 20, speedMultiplier: 1.0, brightness: 0.6, size: 2)
        createStarLayer(count: 10, speedMultiplier: 1.5, brightness: 1.0, size: 3)

        animateStarField()
    }

    private func createStarLayer(count: Int, speedMultiplier: CGFloat, brightness: CGFloat, size: CGFloat) {
        for _ in 0..<count {
            let star = SKSpriteNode(texture: PixelArtGenerator.shared.createStar(size: size, brightness: brightness))
            star.position = CGPoint(
                x: CGFloat.random(min: 0, max: self.size.width),
                y: CGFloat.random(min: 0, max: self.size.height)
            )
            star.userData = ["speed": speedMultiplier]
            starField.addChild(star)
        }
    }

    private func animateStarField() {
        let moveStars = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.starField.children.forEach { star in
                guard let speed = star.userData?["speed"] as? CGFloat else { return }
                star.position.y -= speed

                if star.position.y < 0 {
                    star.position.y = self.size.height
                    star.position.x = CGFloat.random(min: 0, max: self.size.width)
                }
            }
        }

        let wait = SKAction.wait(forDuration: 0.016) // ~60fps
        run(SKAction.repeatForever(SKAction.sequence([moveStars, wait])))
    }

    private func setupPlayer() {
        player = Player()
        player.position = CGPoint(x: size.width / 2, y: size.height * 0.15)
        addChild(player)
    }

    private func setupHUD() {
        hud = HUD(sceneSize: size)
        hud.zPosition = ZPosition.hud.rawValue
        hud.pauseButton.action = { [weak self] in
            self?.togglePause()
        }
        addChild(hud)
    }

    // MARK: - Game Flow
    private func startGame() {
        gameManager.startGame(at: .define)
        isGameActive = true
    }

    private func spawnEnemyWave(for question: Question) {
        // Clear existing enemies
        currentEnemies.forEach { $0.removeFromParent() }
        currentEnemies.removeAll()

        // Create new wave
        let formations: [EnemyWave.Formation] = [.horizontal, .vShape, .diagonal, .random]
        let formation = formations.randomElement() ?? .horizontal

        let wave = EnemyWave(
            question: question,
            level: gameManager.currentLevel,
            formation: formation
        )

        wave.positionEnemies(in: size)

        for enemy in wave.enemies {
            addChild(enemy)
            currentEnemies.append(enemy)
            enemy.startMoving()
        }
    }

    private func togglePause() {
        if gameManager.currentState == .playing {
            gameManager.pauseGame()
            isPaused = true
            showPauseOverlay()
        } else if gameManager.currentState == .paused {
            gameManager.resumeGame()
            isPaused = false
            hidePauseOverlay()
        }
    }

    private func showPauseOverlay() {
        let overlay = SKSpriteNode(color: SKColor.black.withAlphaComponent(0.7), size: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = ZPosition.pauseOverlay.rawValue
        overlay.name = "pauseOverlay"
        addChild(overlay)

        let pauseLabel = SKLabelNode(fontNamed: GameFonts.primary)
        pauseLabel.text = "PAUSED"
        pauseLabel.fontSize = GameFonts.titleSize
        pauseLabel.fontColor = .white
        pauseLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 50)
        pauseLabel.zPosition = ZPosition.pauseOverlay.rawValue + 1
        pauseLabel.name = "pauseLabel"
        addChild(pauseLabel)

        let resumeLabel = SKLabelNode(fontNamed: GameFonts.secondary)
        resumeLabel.text = "Tap to Resume"
        resumeLabel.fontSize = GameFonts.bodySize
        resumeLabel.fontColor = .gray
        resumeLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 30)
        resumeLabel.zPosition = ZPosition.pauseOverlay.rawValue + 1
        resumeLabel.name = "pauseLabel"
        addChild(resumeLabel)
    }

    private func hidePauseOverlay() {
        childNode(withName: "pauseOverlay")?.removeFromParent()
        enumerateChildNodes(withName: "pauseLabel") { node, _ in
            node.removeFromParent()
        }
    }

    // MARK: - Update Loop
    override func update(_ currentTime: TimeInterval) {
        guard isGameActive && gameManager.currentState == .playing else { return }

        let deltaTime = lastUpdateTime > 0 ? currentTime - lastUpdateTime : 0
        lastUpdateTime = currentTime

        updatePlayer(deltaTime: deltaTime, currentTime: currentTime)
        updateProjectiles(deltaTime: deltaTime)
        updateEnemies(deltaTime: deltaTime)
        checkEnemyBoundary()
    }

    private func updatePlayer(deltaTime: TimeInterval, currentTime: TimeInterval) {
        #if os(macOS)
        handleKeyboardInput(deltaTime: deltaTime, currentTime: currentTime)
        #endif
    }

    private func updateProjectiles(deltaTime: TimeInterval) {
        projectiles.removeAll { $0.parent == nil }
        projectiles.forEach { $0.update(deltaTime: deltaTime) }
    }

    private func updateEnemies(deltaTime: TimeInterval) {
        currentEnemies.removeAll { $0.parent == nil }
    }

    private func checkEnemyBoundary() {
        for enemy in currentEnemies where enemy.position.y < player.position.y {
            // Enemy passed the player - this counts as a wrong answer
            handleEnemyPassedPlayer(enemy)
        }
    }

    private func handleEnemyPassedPlayer(_ enemy: Enemy) {
        if enemy.isCorrect {
            // Missed the correct answer!
            gameManager.answerQuestion(correct: false)
            let gameOver = gameManager.loseLife()

            if !gameOver {
                proceedToNextQuestion()
            }
        }

        enemy.removeFromParent()
    }

    // MARK: - Physics
    func didBegin(_ contact: SKPhysicsContact) {
        let collision = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if collision == PhysicsCategory.projectile | PhysicsCategory.enemy {
            handleProjectileEnemyCollision(contact)
        } else if collision == PhysicsCategory.player | PhysicsCategory.enemy {
            handlePlayerEnemyCollision(contact)
        }
    }

    private func handleProjectileEnemyCollision(_ contact: SKPhysicsContact) {
        let projectileNode = contact.bodyA.categoryBitMask == PhysicsCategory.projectile ?
            contact.bodyA.node : contact.bodyB.node
        let enemyNode = contact.bodyA.categoryBitMask == PhysicsCategory.enemy ?
            contact.bodyA.node : contact.bodyB.node

        guard let projectile = projectileNode as? Projectile,
              let enemy = enemyNode as? Enemy else { return }

        // Remove projectile
        projectile.impact()

        // Handle answer
        gameManager.answerQuestion(correct: enemy.isCorrect)

        // Play appropriate sound
        if enemy.isCorrect {
            SoundManager.shared.playSound(.correct, on: self)
        } else {
            SoundManager.shared.playSound(.wrong, on: self)
            _ = gameManager.loseLife()
        }

        // Explode enemy
        enemy.explode(in: self)

        // Clear all enemies and proceed to next question
        clearRemainingEnemies()

        if gameManager.currentState == .playing {
            proceedToNextQuestion()
        }
    }

    private func handlePlayerEnemyCollision(_ contact: SKPhysicsContact) {
        guard let enemy = (contact.bodyA.node as? Enemy) ?? (contact.bodyB.node as? Enemy) else { return }

        gameManager.answerQuestion(correct: enemy.isCorrect)

        if !enemy.isCorrect {
            _ = gameManager.loseLife()
        }

        enemy.explode(in: self)
        clearRemainingEnemies()

        if gameManager.currentState == .playing {
            proceedToNextQuestion()
        }
    }

    private func clearRemainingEnemies() {
        currentEnemies.forEach { enemy in
            let fadeOut = SKAction.fadeOut(withDuration: 0.2)
            let remove = SKAction.removeFromParent()
            enemy.run(SKAction.sequence([fadeOut, remove]))
        }
        currentEnemies.removeAll()
    }

    private func proceedToNextQuestion() {
        if gameManager.isLevelComplete() {
            gameManager.completeLevel()
        } else {
            gameManager.nextQuestion()
        }
    }

    // MARK: - Touch Handling (iOS)
    #if os(iOS)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        if gameManager.currentState == .paused {
            togglePause()
            return
        }

        touchStartPosition = location

        // Check if pause button was touched
        if hud.pauseButton.contains(location) {
            togglePause()
            return
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              gameManager.currentState == .playing else { return }

        let location = touch.location(in: self)
        player.move(to: CGPoint(x: location.x, y: player.position.y), in: size)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard gameManager.currentState == .playing else { return }

        // Fire on touch release
        if let projectile = player.fire(currentTime: lastUpdateTime) {
            addChild(projectile)
            projectiles.append(projectile)
            SoundManager.shared.playSound(.laser, on: self)
        }

        touchStartPosition = nil
    }
    #endif

    // MARK: - Keyboard Handling (macOS)
    #if os(macOS)
    override func keyDown(with event: NSEvent) {
        keysPressed.insert(event.keyCode)

        // Handle special keys
        switch event.keyCode {
        case 49: // Space - fire
            if gameManager.currentState == .playing {
                fireProjectile()
            }
        case 35: // P - pause
            togglePause()
        case 53: // Escape
            if gameManager.currentState == .paused {
                togglePause()
            } else if gameManager.currentState == .playing {
                togglePause()
            }
        default:
            break
        }
    }

    override func keyUp(with event: NSEvent) {
        keysPressed.remove(event.keyCode)
    }

    private func handleKeyboardInput(deltaTime: TimeInterval, currentTime: TimeInterval) {
        let moveSpeed = GameConstants.playerSpeed * CGFloat(deltaTime)

        // Left arrow (123) or A (0)
        if keysPressed.contains(123) || keysPressed.contains(0) {
            player.moveHorizontally(by: -moveSpeed, in: size)
        }

        // Right arrow (124) or D (2)
        if keysPressed.contains(124) || keysPressed.contains(2) {
            player.moveHorizontally(by: moveSpeed, in: size)
        }
    }

    private func fireProjectile() {
        if let projectile = player.fire(currentTime: lastUpdateTime) {
            addChild(projectile)
            projectiles.append(projectile)
            SoundManager.shared.playSound(.laser, on: self)
        }
    }
    #endif
}

// MARK: - GameManagerDelegate
extension GameScene: GameManagerDelegate {
    func gameManager(_ manager: GameManager, didUpdateScore score: Int) {
        hud.updateScore(score)
    }

    func gameManager(_ manager: GameManager, didUpdateLives lives: Int) {
        hud.updateLives(lives)
    }

    func gameManager(_ manager: GameManager, didChangeState state: GameState) {
        switch state {
        case .gameOver:
            isGameActive = false
            showGameOver()
        case .playing:
            isGameActive = true
        case .paused:
            isGameActive = false
        case .levelComplete:
            isGameActive = false
        default:
            break
        }
    }

    func gameManager(_ manager: GameManager, didCompleteLevel level: DMAICLevel) {
        showLevelComplete(level: level)
    }

    func gameManager(_ manager: GameManager, didShowQuestion question: Question) {
        hud.updateQuestion(question.text)
        hud.updateLevel(manager.currentLevel)
        hud.updateProgress(manager.getLevelProgress())

        // Wait a moment then spawn enemies
        run(SKAction.wait(forDuration: 0.5)) { [weak self] in
            self?.spawnEnemyWave(for: question)
        }
    }

    func gameManagerDidGameOver(_ manager: GameManager) {
        showGameOver()
    }

    private func showLevelComplete(level: DMAICLevel) {
        let levelCompleteScene = LevelCompleteScene(size: size, completedLevel: level)
        levelCompleteScene.scaleMode = scaleMode
        view?.presentScene(levelCompleteScene, transition: SKTransition.fade(withDuration: 0.5))
    }

    private func showGameOver() {
        let gameOverScene = GameOverScene(size: size, finalScore: gameManager.score)
        gameOverScene.scaleMode = scaleMode
        view?.presentScene(gameOverScene, transition: SKTransition.fade(withDuration: 0.5))
    }
}
