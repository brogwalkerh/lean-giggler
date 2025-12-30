import SpriteKit
import AVFoundation

// MARK: - Sound Effects
enum SoundEffect: String {
    case laser = "laser"
    case explosion = "explosion"
    case correct = "correct"
    case wrong = "wrong"
    case levelUp = "levelUp"
    case gameOver = "gameOver"
    case buttonPress = "button"
    case powerUp = "powerUp"
}

// MARK: - Sound Manager
class SoundManager {
    static let shared = SoundManager()

    private var soundEnabled: Bool = true
    private var musicEnabled: Bool = true
    private var soundActions: [SoundEffect: SKAction] = [:]

    private init() {
        loadSettings()
        generateChiptuneSounds()
    }

    // MARK: - Settings
    private func loadSettings() {
        soundEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.soundEnabled)
        musicEnabled = UserDefaults.standard.bool(forKey: UserDefaultsKeys.musicEnabled)

        // Default to enabled if not set
        if !UserDefaults.standard.bool(forKey: "settingsInitialized") {
            soundEnabled = true
            musicEnabled = true
            UserDefaults.standard.set(true, forKey: UserDefaultsKeys.soundEnabled)
            UserDefaults.standard.set(true, forKey: UserDefaultsKeys.musicEnabled)
            UserDefaults.standard.set(true, forKey: "settingsInitialized")
        }
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: UserDefaultsKeys.soundEnabled)
    }

    func setMusicEnabled(_ enabled: Bool) {
        musicEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: UserDefaultsKeys.musicEnabled)
    }

    var isSoundEnabled: Bool { soundEnabled }
    var isMusicEnabled: Bool { musicEnabled }

    // MARK: - Generate Chiptune Sounds
    private func generateChiptuneSounds() {
        // Since we can't easily generate audio programmatically,
        // we'll create placeholder actions that can be replaced with real sounds
        // For now, use wait actions as placeholders

        soundActions[.laser] = SKAction.wait(forDuration: 0.1)
        soundActions[.explosion] = SKAction.wait(forDuration: 0.3)
        soundActions[.correct] = SKAction.wait(forDuration: 0.2)
        soundActions[.wrong] = SKAction.wait(forDuration: 0.2)
        soundActions[.levelUp] = SKAction.wait(forDuration: 0.5)
        soundActions[.gameOver] = SKAction.wait(forDuration: 1.0)
        soundActions[.buttonPress] = SKAction.wait(forDuration: 0.05)
        soundActions[.powerUp] = SKAction.wait(forDuration: 0.3)
    }

    // MARK: - Play Sound
    func playSound(_ effect: SoundEffect, on node: SKNode) {
        guard soundEnabled else { return }

        if let action = soundActions[effect] {
            node.run(action)
        }
    }

    // MARK: - Visual Feedback (when sound not available)
    func createVisualFeedback(for effect: SoundEffect, at position: CGPoint, in scene: SKScene) {
        switch effect {
        case .laser:
            createLaserFlash(at: position, in: scene)
        case .explosion:
            createExplosionEffect(at: position, in: scene)
        case .correct:
            createCorrectEffect(at: position, in: scene)
        case .wrong:
            createWrongEffect(at: position, in: scene)
        default:
            break
        }
    }

    private func createLaserFlash(at position: CGPoint, in scene: SKScene) {
        let flash = SKSpriteNode(color: GameColors.playerLaser, size: CGSize(width: 20, height: 4))
        flash.position = position
        flash.zPosition = ZPosition.particles.rawValue
        scene.addChild(flash)

        let fadeOut = SKAction.fadeOut(withDuration: 0.1)
        let remove = SKAction.removeFromParent()
        flash.run(SKAction.sequence([fadeOut, remove]))
    }

    private func createExplosionEffect(at position: CGPoint, in scene: SKScene) {
        let particleCount = 8
        for i in 0..<particleCount {
            let particle = SKSpriteNode(color: .orange, size: CGSize(width: 8, height: 8))
            particle.position = position
            particle.zPosition = ZPosition.particles.rawValue
            scene.addChild(particle)

            let angle = (CGFloat(i) / CGFloat(particleCount)) * .pi * 2
            let distance: CGFloat = 50
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.3)
            let fade = SKAction.fadeOut(withDuration: 0.3)
            let scale = SKAction.scale(to: 0.1, duration: 0.3)
            let group = SKAction.group([move, fade, scale])
            let remove = SKAction.removeFromParent()

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    private func createCorrectEffect(at position: CGPoint, in scene: SKScene) {
        let checkmark = SKLabelNode(fontNamed: GameFonts.primary)
        checkmark.text = "✓"
        checkmark.fontSize = 40
        checkmark.fontColor = GameColors.correctAnswer
        checkmark.position = position
        checkmark.zPosition = ZPosition.particles.rawValue
        scene.addChild(checkmark)

        let moveUp = SKAction.moveBy(x: 0, y: 30, duration: 0.5)
        let fade = SKAction.fadeOut(withDuration: 0.5)
        let group = SKAction.group([moveUp, fade])
        let remove = SKAction.removeFromParent()

        checkmark.run(SKAction.sequence([group, remove]))
    }

    private func createWrongEffect(at position: CGPoint, in scene: SKScene) {
        let cross = SKLabelNode(fontNamed: GameFonts.primary)
        cross.text = "✗"
        cross.fontSize = 40
        cross.fontColor = GameColors.wrongAnswer
        cross.position = position
        cross.zPosition = ZPosition.particles.rawValue
        scene.addChild(cross)

        cross.shake(duration: 0.3, intensity: 3)

        let fade = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()

        cross.run(SKAction.sequence([SKAction.wait(forDuration: 0.3), fade, remove]))
    }
}
