import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: PuzzleViewModel

    var body: some View {
        ZStack {
            // Background gradient - friendly and engaging
            LinearGradient(
                colors: [Color(red: 0.4, green: 0.6, blue: 1.0),
                         Color(red: 0.6, green: 0.4, blue: 0.9)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar with stats (no timer shown to child!)
                topBar

                // Main puzzle area
                puzzleArea
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
            }

            // Celebration overlay
            if viewModel.showCelebration {
                CelebrationView()
                    .allowsHitTesting(false)
            }
        }
        .sheet(isPresented: $viewModel.showParentSettings) {
            ParentSettingsView()
                .environmentObject(viewModel)
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            // Streak indicator
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                    .font(.title2)
                Text("\(viewModel.stats.currentStreak)")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            // Score
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)
                Text("\(viewModel.stats.puzzlesCorrect)")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            // Puzzle count
            HStack(spacing: 6) {
                Image(systemName: "puzzlepiece.fill")
                    .foregroundColor(.green)
                    .font(.title2)
                Text("\(viewModel.stats.puzzlesAttempted)")
                    .font(.title2.bold())
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            // Hidden parent access: triple-tap on the gear
            Button {
                viewModel.showParentSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.trailing, 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    // MARK: - Puzzle Area

    private var puzzleArea: some View {
        Group {
            if let puzzle = viewModel.currentPuzzle {
                switch puzzle {
                case .pattern(let p):
                    PatternPuzzleView(puzzle: p)
                case .sequence(let p):
                    SequencePuzzleView(puzzle: p)
                case .mathLogic(let p):
                    MathPuzzleView(puzzle: p)
                case .spatial(let p):
                    SpatialPuzzleView(puzzle: p)
                case .oddOneOut(let p):
                    OddOneOutPuzzleView(puzzle: p)
                }
            } else {
                ProgressView()
                    .scaleEffect(2)
                    .tint(.white)
            }
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
        .id(viewModel.currentPuzzle?.id)
    }
}
