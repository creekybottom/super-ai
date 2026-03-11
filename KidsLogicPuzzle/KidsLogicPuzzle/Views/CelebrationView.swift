import SwiftUI

/// A fun visual celebration when the child gets a correct answer.
/// Uses animated shapes and particles to reward correct answers.
struct CelebrationView: View {
    @State private var particles: [Particle] = []
    @State private var showCheckmark = false

    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        let emoji: String
        let size: CGFloat
        var opacity: Double
    }

    var body: some View {
        ZStack {
            // Emoji particles
            ForEach(particles) { particle in
                Text(particle.emoji)
                    .font(.system(size: particle.size))
                    .position(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
            }

            // Central checkmark
            if showCheckmark {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.green)
                    .shadow(color: .green.opacity(0.5), radius: 20)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            spawnParticles()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                showCheckmark = true
            }
            // Fade out
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.easeOut(duration: 0.5)) {
                    showCheckmark = false
                }
            }
        }
    }

    private func spawnParticles() {
        let emojis = ["🌟", "✨", "🎉", "💫", "⭐", "🎊", "👏", "🏆"]
        let screenWidth: CGFloat = 1024
        let screenHeight: CGFloat = 768

        for i in 0..<20 {
            let delay = Double(i) * 0.05
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                var particle = Particle(
                    x: CGFloat.random(in: 100...(screenWidth - 100)),
                    y: screenHeight + 50,
                    emoji: emojis.randomElement()!,
                    size: CGFloat.random(in: 24...48),
                    opacity: 1.0
                )
                particles.append(particle)

                let particleIndex = particles.count - 1
                withAnimation(.easeOut(duration: Double.random(in: 1.0...1.8))) {
                    if particleIndex < particles.count {
                        particles[particleIndex].y = CGFloat.random(in: 50...(screenHeight * 0.6))
                        particles[particleIndex].x += CGFloat.random(in: -100...100)
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        if particleIndex < particles.count {
                            particles[particleIndex].opacity = 0
                        }
                    }
                }
            }
        }
    }
}
