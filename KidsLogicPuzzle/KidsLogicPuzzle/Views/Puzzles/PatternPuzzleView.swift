import SwiftUI

struct PatternPuzzleView: View {
    let puzzle: PatternPuzzle
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        VStack(spacing: 24) {
            // Title
            Text("What comes next?")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            // Pattern sequence
            HStack(spacing: 16) {
                ForEach(puzzle.sequence) { item in
                    shapeView(for: item)
                        .frame(width: 70, height: 70)
                }

                // Question mark placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(style: StrokeStyle(lineWidth: 3, dash: [8]))
                        .foregroundColor(.white.opacity(0.6))
                    Text("?")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .frame(width: 70, height: 70)
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

            // Answer options
            HStack(spacing: 20) {
                ForEach(Array(puzzle.options.enumerated()), id: \.element.id) { index, item in
                    Button {
                        viewModel.submitAnswer(index)
                    } label: {
                        shapeView(for: item)
                            .frame(width: 90, height: 90)
                            .padding(12)
                            .background(answerBackground(for: index))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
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

    @ViewBuilder
    private func shapeView(for item: PatternItem) -> some View {
        Image(systemName: item.shape.sfSymbol)
            .resizable()
            .scaledToFit()
            .foregroundColor(colorForPuzzleColor(item.color))
            .shadow(color: colorForPuzzleColor(item.color).opacity(0.5), radius: 4)
    }

    private func colorForPuzzleColor(_ color: PuzzleColor) -> Color {
        switch color {
        case .red: return .red
        case .blue: return .blue
        case .green: return .green
        case .yellow: return .yellow
        case .purple: return .purple
        case .orange: return .orange
        }
    }

    private func answerBackground(for index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else {
            return .white.opacity(0.2)
        }
        if index == selected {
            return (viewModel.isCorrect == true) ? .green.opacity(0.3) : .red.opacity(0.3)
        }
        if index == puzzle.correctIndex && viewModel.isCorrect == false {
            return .green.opacity(0.3)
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
