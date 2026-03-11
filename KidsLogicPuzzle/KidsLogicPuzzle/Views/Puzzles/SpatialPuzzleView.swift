import SwiftUI

struct SpatialPuzzleView: View {
    let puzzle: SpatialPuzzle
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text(puzzle.question)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            // Original shape
            gridView(for: puzzle.gridPattern, cellSize: 40, fillColor: .yellow)
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

            // Arrow
            Image(systemName: "arrow.down")
                .font(.title)
                .foregroundColor(.white.opacity(0.7))

            // Answer options
            HStack(spacing: 20) {
                ForEach(Array(puzzle.options.enumerated()), id: \.offset) { index, grid in
                    Button {
                        viewModel.submitAnswer(index)
                    } label: {
                        gridView(for: grid, cellSize: 30, fillColor: .cyan)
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
    private func gridView(for grid: [[Bool]], cellSize: CGFloat, fillColor: Color) -> some View {
        VStack(spacing: 3) {
            ForEach(Array(grid.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: 3) {
                    ForEach(Array(row.enumerated()), id: \.offset) { colIndex, filled in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(filled ? fillColor : Color.white.opacity(0.1))
                            .frame(width: cellSize, height: cellSize)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
            }
        }
    }

    private func answerBackground(for index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else {
            return .white.opacity(0.15)
        }
        if index == selected {
            return (viewModel.isCorrect == true) ? .green.opacity(0.3) : .red.opacity(0.3)
        }
        if index == puzzle.correctIndex && viewModel.isCorrect == false {
            return .green.opacity(0.3)
        }
        return .white.opacity(0.05)
    }

    private func answerBorder(for index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else {
            return .white.opacity(0.2)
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
