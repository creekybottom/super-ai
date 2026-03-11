import Foundation

// MARK: - Puzzle Types

enum PuzzleType: CaseIterable {
    case pattern
    case sequence
    case mathLogic
    case spatial
    case oddOneOut
}

enum Difficulty: Int, CaseIterable {
    case easy = 1
    case medium = 2
    case hard = 3

    var label: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
}

// MARK: - Pattern Puzzle

/// "What comes next?" with shapes/colors
struct PatternPuzzle: Identifiable {
    let id = UUID()
    let sequence: [PatternItem]
    let options: [PatternItem]
    let correctIndex: Int
    let explanation: String
}

struct PatternItem: Identifiable, Equatable {
    let id = UUID()
    let shape: PuzzleShape
    let color: PuzzleColor

    static func == (lhs: PatternItem, rhs: PatternItem) -> Bool {
        lhs.shape == rhs.shape && lhs.color == rhs.color
    }
}

enum PuzzleShape: String, CaseIterable {
    case circle, square, triangle, star, diamond, hexagon

    var sfSymbol: String {
        switch self {
        case .circle: return "circle.fill"
        case .square: return "square.fill"
        case .triangle: return "triangle.fill"
        case .star: return "star.fill"
        case .diamond: return "diamond.fill"
        case .hexagon: return "hexagon.fill"
        }
    }
}

enum PuzzleColor: String, CaseIterable {
    case red, blue, green, yellow, purple, orange

    var displayColor: String {
        rawValue
    }
}

// MARK: - Sequence Puzzle

/// "What number comes next?"
struct SequencePuzzle: Identifiable {
    let id = UUID()
    let numbers: [Int]
    let options: [Int]
    let correctIndex: Int
    let explanation: String
}

// MARK: - Math Logic Puzzle

/// Simple word problems and equations with missing values
struct MathLogicPuzzle: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctIndex: Int
    let explanation: String
    let emoji: String
}

// MARK: - Spatial Puzzle

/// Rotation and mirror matching
struct SpatialPuzzle: Identifiable {
    let id = UUID()
    let question: String
    let gridPattern: [[Bool]]
    let options: [[[Bool]]]
    let correctIndex: Int
    let explanation: String
}

// MARK: - Odd One Out Puzzle

/// Which item doesn't belong?
struct OddOneOutPuzzle: Identifiable {
    let id = UUID()
    let question: String
    let items: [OddOneOutItem]
    let correctIndex: Int
    let explanation: String
}

struct OddOneOutItem: Identifiable {
    let id = UUID()
    let emoji: String
    let label: String
}

// MARK: - Generic Puzzle Wrapper

enum Puzzle: Identifiable {
    case pattern(PatternPuzzle)
    case sequence(SequencePuzzle)
    case mathLogic(MathLogicPuzzle)
    case spatial(SpatialPuzzle)
    case oddOneOut(OddOneOutPuzzle)

    var id: UUID {
        switch self {
        case .pattern(let p): return p.id
        case .sequence(let p): return p.id
        case .mathLogic(let p): return p.id
        case .spatial(let p): return p.id
        case .oddOneOut(let p): return p.id
        }
    }

    var type: PuzzleType {
        switch self {
        case .pattern: return .pattern
        case .sequence: return .sequence
        case .mathLogic: return .mathLogic
        case .spatial: return .spatial
        case .oddOneOut: return .oddOneOut
        }
    }
}

// MARK: - Session Stats

struct SessionStats {
    var puzzlesAttempted: Int = 0
    var puzzlesCorrect: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    var startTime: Date = Date()

    var accuracy: Double {
        guard puzzlesAttempted > 0 else { return 0 }
        return Double(puzzlesCorrect) / Double(puzzlesAttempted) * 100
    }

    var elapsedTime: TimeInterval {
        Date().timeIntervalSince(startTime)
    }
}
