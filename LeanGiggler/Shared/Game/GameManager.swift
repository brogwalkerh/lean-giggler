import SpriteKit

// MARK: - Game State
enum GameState {
    case menu
    case playing
    case paused
    case levelComplete
    case gameOver
}

// MARK: - Game Manager Delegate
protocol GameManagerDelegate: AnyObject {
    func gameManager(_ manager: GameManager, didUpdateScore score: Int)
    func gameManager(_ manager: GameManager, didUpdateLives lives: Int)
    func gameManager(_ manager: GameManager, didChangeState state: GameState)
    func gameManager(_ manager: GameManager, didCompleteLevel level: DMAICLevel)
    func gameManager(_ manager: GameManager, didShowQuestion question: Question)
    func gameManagerDidGameOver(_ manager: GameManager)
}

// MARK: - Game Manager
class GameManager {

    // MARK: - Singleton
    static let shared = GameManager()

    // MARK: - Properties
    weak var delegate: GameManagerDelegate?

    private(set) var currentState: GameState = .menu {
        didSet {
            delegate?.gameManager(self, didChangeState: currentState)
        }
    }

    private(set) var currentLevel: DMAICLevel = .define
    private(set) var score: Int = 0 {
        didSet {
            delegate?.gameManager(self, didUpdateScore: score)
        }
    }

    private(set) var lives: Int = GameConstants.playerStartingLives {
        didSet {
            delegate?.gameManager(self, didUpdateLives: lives)
        }
    }

    private(set) var currentQuestion: Question?
    private(set) var questionsAnswered: Int = 0
    private(set) var correctAnswers: Int = 0
    private(set) var combo: Int = 0

    private var questionBank: QuestionBank
    private var usedQuestions: Set<String> = []

    var highScore: Int {
        get { UserDefaults.standard.integer(forKey: UserDefaultsKeys.highScore) }
        set { UserDefaults.standard.set(newValue, forKey: UserDefaultsKeys.highScore) }
    }

    var unlockedLevels: Int {
        get {
            let saved = UserDefaults.standard.integer(forKey: UserDefaultsKeys.unlockedLevels)
            return saved > 0 ? saved : 1
        }
        set { UserDefaults.standard.set(newValue, forKey: UserDefaultsKeys.unlockedLevels) }
    }

    // MARK: - Initialization
    private init() {
        questionBank = QuestionBank()
    }

    // MARK: - Game Flow
    func startGame(at level: DMAICLevel = .define) {
        currentLevel = level
        score = 0
        lives = GameConstants.playerStartingLives
        questionsAnswered = 0
        correctAnswers = 0
        combo = 0
        usedQuestions.removeAll()

        currentState = .playing
        nextQuestion()
    }

    func pauseGame() {
        guard currentState == .playing else { return }
        currentState = .paused
    }

    func resumeGame() {
        guard currentState == .paused else { return }
        currentState = .playing
    }

    func endGame() {
        currentState = .gameOver

        // Update high score
        if score > highScore {
            highScore = score
        }

        delegate?.gameManagerDidGameOver(self)
    }

    func returnToMenu() {
        currentState = .menu
        reset()
    }

    private func reset() {
        score = 0
        lives = GameConstants.playerStartingLives
        questionsAnswered = 0
        correctAnswers = 0
        combo = 0
        currentQuestion = nil
        usedQuestions.removeAll()
    }

    // MARK: - Level Management
    func completeLevel() {
        currentState = .levelComplete

        // Unlock next level
        if currentLevel.rawValue < GameConstants.totalLevels {
            unlockedLevels = max(unlockedLevels, currentLevel.rawValue + 1)
        }

        delegate?.gameManager(self, didCompleteLevel: currentLevel)
    }

    func advanceToNextLevel() {
        guard let nextLevel = DMAICLevel(rawValue: currentLevel.rawValue + 1) else {
            // Game complete!
            endGame()
            return
        }

        currentLevel = nextLevel
        questionsAnswered = 0
        correctAnswers = 0
        usedQuestions.removeAll()
        currentState = .playing
        nextQuestion()
    }

    func isLevelComplete() -> Bool {
        return questionsAnswered >= GameConstants.questionsPerLevel
    }

    // MARK: - Question Management
    func nextQuestion() {
        var question = questionBank.getQuestion(for: currentLevel)

        // Try to avoid repeating questions
        var attempts = 0
        while usedQuestions.contains(question.id) && attempts < 10 {
            question = questionBank.getQuestion(for: currentLevel)
            attempts += 1
        }

        usedQuestions.insert(question.id)
        currentQuestion = question

        delegate?.gameManager(self, didShowQuestion: question)
    }

    func answerQuestion(correct: Bool) {
        questionsAnswered += 1

        if correct {
            correctAnswers += 1
            combo += 1

            // Calculate score with combo bonus
            let comboMultiplier = min(combo, 5)
            let points = GameConstants.correctAnswerPoints * comboMultiplier
            score += points

            // Bonus points for level difficulty
            score += currentLevel.rawValue * 10

        } else {
            combo = 0
            score = max(0, score - GameConstants.wrongAnswerPenalty)
        }
    }

    func loseLife() -> Bool {
        lives -= 1

        if lives <= 0 {
            endGame()
            return true
        }

        return false
    }

    func gainLife() {
        lives = min(lives + 1, GameConstants.playerStartingLives)
    }

    // MARK: - Statistics
    func getAccuracy() -> Double {
        guard questionsAnswered > 0 else { return 0 }
        return Double(correctAnswers) / Double(questionsAnswered) * 100
    }

    func getLevelProgress() -> Double {
        return Double(questionsAnswered) / Double(GameConstants.questionsPerLevel)
    }

    // MARK: - Persistence
    func saveProgress() {
        UserDefaults.standard.set(currentLevel.rawValue, forKey: UserDefaultsKeys.currentLevel)
        UserDefaults.standard.synchronize()
    }

    func loadProgress() {
        let savedLevel = UserDefaults.standard.integer(forKey: UserDefaultsKeys.currentLevel)
        if savedLevel > 0, let level = DMAICLevel(rawValue: savedLevel) {
            currentLevel = level
        }
    }
}

// MARK: - Default Delegate Implementation
extension GameManagerDelegate {
    func gameManager(_ manager: GameManager, didUpdateScore score: Int) {}
    func gameManager(_ manager: GameManager, didUpdateLives lives: Int) {}
    func gameManager(_ manager: GameManager, didChangeState state: GameState) {}
    func gameManager(_ manager: GameManager, didCompleteLevel level: DMAICLevel) {}
    func gameManager(_ manager: GameManager, didShowQuestion question: Question) {}
    func gameManagerDidGameOver(_ manager: GameManager) {}
}
