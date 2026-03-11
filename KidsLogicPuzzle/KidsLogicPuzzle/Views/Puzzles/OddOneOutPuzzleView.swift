import SwiftUI

struct OddOneOutPuzzleView: View {
    let puzzle: OddOneOutPuzzle
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        VStack(spacing: 24) {
            // Title
            Text(puzzle.question)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            // Items in a 2x2 grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 24),
                GridItem(.flexible(), spacing: 24)
            ], spacing: 24) {
                ForEach(Array(puzzle.items.enumerated()), id: \.element.id) { index, item in
                    Button {
                        viewModel.submitAnswer(index)
                    } label: {
                        VStack(spacing: 8) {
                            Text(item.emoji)
                                .font(.system(size: 60))
                            Text(item.label)
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 160)
                        .background(answerBackground(for: index))
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(answerBorder(for: index), lineWidth: 3)
                        )
                    }
                    .disabled(viewModel.selectedAnswer != nil)
                    .scaleEffect(viewModel.selectedAnswer == index ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3), value: viewModel.selectedAnswer)
                }
            }
            .padding(.horizontal, 60)

            // Explanation when wrong
            if viewModel.showExplanation {
                Text(puzzle.explanation)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.orange.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func answerBackground(for index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else {
            return .white.opacity(0.2)
        }
        if index == selected {
            return (viewModel.isCorrect == true) ? .green.opacity(0.4) : .red.opacity(0.4)
        }
        if index == puzzle.correctIndex && viewModel.isCorrect == false {
            return .green.opacity(0.4)
        }
        return .white.opacity(0.1)
    }

    private func answerBorder(for index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else {
            return .white.opacity(0.3)
        }
        if index == selected {
            return (viewModel.isCorrect == true) ? .green : .red
        }
        if index == puzzle.correctIndex && viewModel.isCorrect == false {
            return .green
        }
        return .clear
    }
}
