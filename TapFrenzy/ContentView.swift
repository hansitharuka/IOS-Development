import Combine
import Foundation
import SwiftUI

struct ContentView: View {
    private enum GamePhase {
        case idle, playing, over
    }

    private let roundDuration = 10
    private let comboWindow = Duration.milliseconds(300)
    private let maximumMultiplier = 3
    private let initialButtonSize: CGFloat = 200
    private let minimumButtonSize: CGFloat = 88
    private let clock = ContinuousClock()
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    @AppStorage("highScore") private var highScore = 0

    @State private var phase: GamePhase = .idle
    @State private var score = 0
    @State private var timeRemaining = 10
    @State private var roundEndsAt: ContinuousClock.Instant?
    @State private var lastTapAt: ContinuousClock.Instant?
    @State private var multiplier = 1
    @State private var buttonSize: CGFloat = 200

    var body: some View {
        VStack(spacing: 20) {
            Text("Tap Frenzy")
                .font(.title.bold())
                .accessibilityAddTraits(.isHeader)

            Text(phase == .over ? "FINAL SCORE" : "SCORE")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
            Text("\(score)")
                .font(.system(size: 80, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.mint)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    if phase == .playing && multiplier > 1 {
                        Text("x\(multiplier)!")
                            .font(.headline.monospaced())
                            .foregroundStyle(.yellow)
                            .accessibilityLabel("\(multiplier) times combo")
                    }
                }

            ProgressView(value: Double(timeRemaining), total: Double(roundDuration))
                .tint(timeRemaining <= 4 ? .orange : .mint)
                .accessibilityHidden(true)
            Text("\(timeRemaining)s left")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityLabel("\(timeRemaining) seconds left")

            switch phase {
            case .idle, .playing:
                Button(action: tap) {
                    Text("TAP")
                        .font(.title.bold())
                        .foregroundStyle(.black)
                        .frame(width: buttonSize, height: buttonSize)
                        .background(.mint, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(height: initialButtonSize)
            case .over:
                VStack(spacing: 16) {
                    Text("Time's up!")
                        .font(.title2.bold())
                    Text("Best: \(highScore)")
                        .monospacedDigit()
                    Button("Play Again", action: resetRound)
                        .buttonStyle(.borderedProminent)
                        .tint(.mint)
                        .foregroundStyle(.black)
                }
                .frame(height: initialButtonSize)
            }
        }
        .frame(maxWidth: 340)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.06, green: 0.07, blue: 0.08).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onReceive(timer) { _ in updateCountdown(at: clock.now) }
    }

    private func tap() {
        let now = clock.now
        if phase == .idle {
            roundEndsAt = now.advanced(by: .seconds(roundDuration))
            phase = .playing
        }
        updateCountdown(at: now)
        guard phase == .playing else { return }
        if let lastTapAt, lastTapAt.duration(to: now) <= comboWindow {
            multiplier = min(multiplier + 1, maximumMultiplier)
        } else {
            multiplier = 1
        }
        score += multiplier
        lastTapAt = now
        buttonSize = max(minimumButtonSize, buttonSize - 3)
    }

    private func updateCountdown(at now: ContinuousClock.Instant) {
        guard phase == .playing, let roundEndsAt else { return }
        let remaining = now.duration(to: roundEndsAt)
        if remaining <= .zero {
            highScore = max(highScore, score)
            timeRemaining = 0
            phase = .over
            return
        }
        let components = remaining.components
        timeRemaining = Int(components.seconds) + (components.attoseconds > 0 ? 1 : 0)
        if let lastTapAt, lastTapAt.duration(to: now) > comboWindow {
            multiplier = 1
        }
    }

    private func resetRound() {
        score = 0
        timeRemaining = roundDuration
        roundEndsAt = nil
        lastTapAt = nil
        multiplier = 1
        buttonSize = initialButtonSize
        phase = .idle
    }
}
