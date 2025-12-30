import SpriteKit

// MARK: - Game Constants
enum GameConstants {
    // Screen & Layout
    static let designWidth: CGFloat = 414
    static let designHeight: CGFloat = 896

    // Player
    static let playerSpeed: CGFloat = 300
    static let playerFireRate: TimeInterval = 0.3
    static let playerStartingLives: Int = 3

    // Enemy
    static let enemySpeed: CGFloat = 80
    static let enemySpawnRate: TimeInterval = 2.0
    static let enemiesPerWave: Int = 4
    static let maxEnemiesOnScreen: Int = 4

    // Projectile
    static let projectileSpeed: CGFloat = 500

    // Scoring
    static let correctAnswerPoints: Int = 100
    static let wrongAnswerPenalty: Int = 25
    static let bonusTimeMultiplier: Double = 1.5

    // Levels
    static let questionsPerLevel: Int = 10
    static let totalLevels: Int = 5
}

// MARK: - Physics Categories
struct PhysicsCategory {
    static let none: UInt32 = 0
    static let player: UInt32 = 0x1 << 0
    static let enemy: UInt32 = 0x1 << 1
    static let projectile: UInt32 = 0x1 << 2
    static let wall: UInt32 = 0x1 << 3
}

// MARK: - Z Positions
enum ZPosition: CGFloat {
    case background = 0
    case stars = 1
    case enemies = 10
    case player = 20
    case projectiles = 25
    case particles = 30
    case hud = 100
    case pauseOverlay = 200
}

// MARK: - Node Names
enum NodeName {
    static let player = "player"
    static let enemy = "enemy"
    static let projectile = "projectile"
    static let answerLabel = "answerLabel"
    static let starField = "starField"
}

// MARK: - DMAIC Levels
enum DMAICLevel: Int, CaseIterable {
    case define = 1
    case measure = 2
    case analyze = 3
    case improve = 4
    case control = 5

    var name: String {
        switch self {
        case .define: return "DEFINE"
        case .measure: return "MEASURE"
        case .analyze: return "ANALYZE"
        case .improve: return "IMPROVE"
        case .control: return "CONTROL"
        }
    }

    var description: String {
        switch self {
        case .define: return "Define the problem and project goals"
        case .measure: return "Measure current process performance"
        case .analyze: return "Analyze root causes of problems"
        case .improve: return "Improve the process with solutions"
        case .control: return "Control and sustain improvements"
        }
    }

    var color: SKColor {
        switch self {
        case .define: return SKColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0)
        case .measure: return SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
        case .analyze: return SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)
        case .improve: return SKColor(red: 1.0, green: 0.5, blue: 0.2, alpha: 1.0)
        case .control: return SKColor(red: 0.8, green: 0.2, blue: 0.8, alpha: 1.0)
        }
    }

    var enemySpeedMultiplier: CGFloat {
        return 1.0 + (CGFloat(rawValue - 1) * 0.15)
    }
}

// MARK: - Colors
enum GameColors {
    static let background = SKColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 1.0)
    static let hudText = SKColor.white
    static let correctAnswer = SKColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0)
    static let wrongAnswer = SKColor(red: 0.9, green: 0.2, blue: 0.2, alpha: 1.0)
    static let playerLaser = SKColor(red: 0.3, green: 0.9, blue: 1.0, alpha: 1.0)
    static let starColors: [SKColor] = [
        .white,
        SKColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1.0),
        SKColor(red: 1.0, green: 0.9, blue: 0.7, alpha: 1.0)
    ]
}

// MARK: - Fonts
enum GameFonts {
    static let primary = "Menlo-Bold"
    static let secondary = "Menlo"
    static let pixel = "Menlo-Bold" // Fallback, would use custom pixel font

    static let titleSize: CGFloat = 48
    static let headingSize: CGFloat = 32
    static let bodySize: CGFloat = 20
    static let smallSize: CGFloat = 16
    static let hudSize: CGFloat = 18
}

// MARK: - User Defaults Keys
enum UserDefaultsKeys {
    static let highScore = "highScore"
    static let soundEnabled = "soundEnabled"
    static let musicEnabled = "musicEnabled"
    static let currentLevel = "currentLevel"
    static let unlockedLevels = "unlockedLevels"
}
