import Foundation

// MARK: - Question Model
struct Question {
    let id: String
    let text: String
    let correctAnswer: String
    let wrongAnswers: [String]
    let level: DMAICLevel
    let difficulty: Difficulty
    let explanation: String?

    enum Difficulty: Int {
        case easy = 1
        case medium = 2
        case hard = 3
    }

    init(
        text: String,
        correctAnswer: String,
        wrongAnswers: [String],
        level: DMAICLevel,
        difficulty: Difficulty = .medium,
        explanation: String? = nil
    ) {
        self.id = UUID().uuidString
        self.text = text
        self.correctAnswer = correctAnswer
        self.wrongAnswers = Array(wrongAnswers.prefix(3)) // Max 3 wrong answers
        self.level = level
        self.difficulty = difficulty
        self.explanation = explanation
    }

    var allAnswers: [String] {
        var answers = wrongAnswers
        answers.append(correctAnswer)
        return answers.shuffled()
    }
}

// MARK: - Question Categories
enum QuestionCategory: String, CaseIterable {
    case general = "General"
    case tools = "Tools & Techniques"
    case statistics = "Statistics"
    case process = "Process"
    case leadership = "Leadership"

    var icon: String {
        switch self {
        case .general: return "?"
        case .tools: return "T"
        case .statistics: return "S"
        case .process: return "P"
        case .leadership: return "L"
        }
    }
}
