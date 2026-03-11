import SwiftUI

struct SequencePuzzleView: View {
    let puzzle: SequencePuzzle
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        VStack(spacing: 24) {
            // Title
            Text("What number comes next?")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            // Number sequence
            HStack(spacing: 12) {
                ForEach(Array(puzzle.numbers.enumerated()), id: \.offset) { _, number in
                    Text("\(number)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.2))
                        )
                }

                // Arrow
                Image(systemName: "arrow.right")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.7))

                // Question mark
                Text("?")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .strokeBorder(style: StrokeStyle(lineWidth: 3, dash: [8]))
                            .foregroundColor(.white.opacity(0.5))
                    )
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

            // Answer options
            HStack(spacing: 20) {
                ForEach(Array(puzzle.options.enumerated()), id: \.offset) { index, number in
                    Button {
                        viewModel.submitAnswer(index)
                    } label: {
                        Text("\(number)")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 100, height: 100)
                            .background(answerBackground(for: index))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .strokeBorder(answerBorder(for: index), lineWidth: 3)
                            )
                    }
                    .disabled(viewModel.selectedAnswer != nil)
                    .scaleEffect(viewModel.selectedAnswer == index ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3), value: viewModel.selectedAnswer)
                }
            }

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
