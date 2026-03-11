import Foundation
import Combine

/// Manages the required puzzle time before the app can be dismissed.
/// The child is never notified when the time is up - they can simply
/// close the app once the minimum time has elapsed.
final class TimerManager: ObservableObject {
    /// Whether the minimum required time has passed
    @Published private(set) var minimumTimeMet: Bool = false

    /// Elapsed seconds since the session started
    @Published private(set) var elapsedSeconds: Int = 0

    /// The required duration in seconds (default: 5 minutes)
    let requiredSeconds: Int

    private var timer: AnyCancellable?
    private let startDate: Date

    init(requiredMinutes: Int = 5) {
        self.requiredSeconds = requiredMinutes * 60
        self.startDate = Date()
        startTimer()
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.elapsedSeconds = Int(Date().timeIntervalSince(self.startDate))
                if self.elapsedSeconds >= self.requiredSeconds && !self.minimumTimeMet {
                    self.minimumTimeMet = true
                }
            }
    }

    /// Formatted string showing elapsed time (MM:SS)
    var elapsedFormatted: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// Progress from 0.0 to 1.0 toward the required time.
    /// This is used internally - never shown in a way that reveals
    /// the unlock moment to the child.
    var progress: Double {
        min(1.0, Double(elapsedSeconds) / Double(requiredSeconds))
    }

    deinit {
        timer?.cancel()
    }
}
