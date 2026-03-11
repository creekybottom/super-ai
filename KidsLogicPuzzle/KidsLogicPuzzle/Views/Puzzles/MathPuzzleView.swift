import SwiftUI

struct MathPuzzleView: View {
    let puzzle: MathLogicPuzzle
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        VStack(spacing: 24) {
            // Big emoji
            Text(puzzle.emoji)
                .font(.system(size: 80))

            // Question
            Text(puzzle.question)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

            // Answer options in a 2x2 grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 20),
                GridItem(.flexible(), spacing: 20)
            ], spacing: 20) {
                ForEach(Array(puzzle.options.enumerated()), id: \.offset) { index, option in
                    Button {
                        viewModel.submitAnswer(index)
                    } label: {
                        Text(option)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 90)
                            .background(answerBackground(for: index))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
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
