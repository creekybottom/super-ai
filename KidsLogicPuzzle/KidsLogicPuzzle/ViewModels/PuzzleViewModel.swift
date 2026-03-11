import SwiftUI
import Combine

@MainActor
final class PuzzleViewModel: ObservableObject {
    // MARK: - Published State

    @Published var currentPuzzle: Puzzle?
    @Published var stats = SessionStats()
    @Published var showCelebration = false
    @Published var showExplanation = false
    @Published var selectedAnswer: Int? = nil
    @Published var isCorrect: Bool? = nil
    @Published var showParentSettings = false
    @Published var difficulty: Difficulty = .easy

    // MARK: - Dependencies

    let timerManager = TimerManager(requiredMinutes: 5)
    private let engine = PuzzleEngine()

    // MARK: - Computed

    /// Whether the child can close the app. This is intentionally
    /// NOT surfaced in the UI - no countdown, no notification.
    var canDismiss: Bool {
        timerManager.minimumTimeMet
    }

    // MARK: - Init

    init() {
        nextPuzzle()
    }

    // MARK: - Puzzle Flow

    func nextPuzzle() {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedAnswer = nil
            isCorrect = nil
            showExplanation = false
            showCelebration = false
            currentPuzzle = engine.generatePuzzle(difficulty: difficulty)
        }
    }

    func submitAnswer(_ index: Int) {
        guard selectedAnswer == nil else { return } // Prevent double-tap

        selectedAnswer = index
        stats.puzzlesAttempted += 1

        let correct: Bool
        switch currentPuzzle {
        case .pattern(let p):
            correct = index == p.correctIndex
        case .sequence(let p):
            correct = index == p.correctIndex
        case .mathLogic(let p):
            correct = index == p.correctIndex
        case .spatial(let p):
            correct = index == p.correctIndex
        case .oddOneOut(let p):
            correct = index == p.correctIndex
        case .none:
            return
        }

        isCorrect = correct

        if correct {
            stats.puzzlesCorrect += 1
            stats.currentStreak += 1
            if stats.currentStreak > stats.bestStreak {
                stats.bestStreak = stats.currentStreak
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                showCelebration = true
            }
        } else {
            stats.currentStreak = 0
            showExplanation = true
        }

        // Auto-advance after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 2.0 : 3.5)) { [weak self] in
            self?.nextPuzzle()
        }
    }

    // MARK: - Parent Access

    /// Parent settings are behind a simple math problem to prevent
    /// children from accessing them.
    func verifyParentAccess(answer: String) -> Bool {
        // Simple verification: answer a multiplication problem
        return answer == "42"
    }

    func updateDifficulty(_ newDifficulty: Difficulty) {
        difficulty = newDifficulty
        nextPuzzle()
    }

    func updateRequiredMinutes(_ minutes: Int) {
        // In a production app, this would recreate the timer manager
        // For now, the timer runs from app launch
    }
}
