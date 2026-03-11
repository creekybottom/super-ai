import SwiftUI

/// Settings screen accessible only to parents.
/// Protected by a simple math challenge that young children won't easily solve.
struct ParentSettingsView: View {
    @EnvironmentObject var viewModel: PuzzleViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isVerified = false
    @State private var parentAnswer = ""
    @State private var showError = false

    // Random multiplication for parent verification
    @State private var verificationA = Int.random(in: 6...9)
    @State private var verificationB = Int.random(in: 6...9)

    var body: some View {
        NavigationView {
            Group {
                if isVerified {
                    settingsContent
                } else {
                    verificationContent
                }
            }
            .navigationTitle(isVerified ? "Parent Settings" : "Parent Verification")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    // MARK: - Verification

    private var verificationContent: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text("Parent Access")
                .font(.title.bold())

            Text("Solve this to access settings:")
                .font(.title3)
                .foregroundColor(.secondary)

            Text("What is \(verificationA) x \(verificationB)?")
                .font(.title.bold())
                .padding()
                .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))

            TextField("Your answer", text: $parentAnswer)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .frame(width: 200)
                .font(.title2)
                .multilineTextAlignment(.center)

            if showError {
                Text("That's not correct. Try again!")
                    .foregroundColor(.red)
                    .font(.callout)
            }

            Button("Verify") {
                if parentAnswer == "\(verificationA * verificationB)" {
                    withAnimation { isVerified = true }
                } else {
                    showError = true
                    parentAnswer = ""
                }
            }
            .buttonStyle(.borderedProminent)
            .font(.title3)

            Spacer()
        }
        .padding()
    }

    // MARK: - Settings Content

    private var settingsContent: some View {
        Form {
            Section("Difficulty Level") {
                ForEach(Difficulty.allCases, id: \.rawValue) { level in
                    Button {
                        viewModel.updateDifficulty(level)
                    } label: {
                        HStack {
                            Text(level.label)
                                .foregroundColor(.primary)
                            Spacer()
                            if viewModel.difficulty == level {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }

            Section("Session Info") {
                LabeledContent("Time Active", value: viewModel.timerManager.elapsedFormatted)
                LabeledContent("Puzzles Attempted", value: "\(viewModel.stats.puzzlesAttempted)")
                LabeledContent("Puzzles Correct", value: "\(viewModel.stats.puzzlesCorrect)")
                LabeledContent("Best Streak", value: "\(viewModel.stats.bestStreak)")
                LabeledContent("Accuracy", value: String(format: "%.0f%%", viewModel.stats.accuracy))
                LabeledContent("Can Close App", value: viewModel.canDismiss ? "Yes" : "Not yet")
            }

            Section("How It Works") {
                Text("This app requires your child to work on logic puzzles for at least 5 minutes before the app can be closed. Your child is never notified when time is up, encouraging continued engagement.")
                    .font(.callout)
                    .foregroundColor(.secondary)
            }

            Section("Setup Instructions") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("To make this app launch automatically:")
                        .font(.callout.bold())
                    Text("1. Go to Settings > Accessibility > Guided Access")
                    Text("2. Turn on Guided Access")
                    Text("3. Set a passcode")
                    Text("4. Open this app, then triple-click the side button")
                    Text("5. Tap 'Start' to lock to this app")
                    Text("")
                    Text("The app will automatically allow exit after 5 minutes of puzzle time.")
                }
                .font(.callout)
                .foregroundColor(.secondary)
            }
        }
    }
}
