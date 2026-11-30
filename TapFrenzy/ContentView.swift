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
    private let backgroundColor = Color(red: 15 / 255, green: 17 / 255, blue: 20 / 255)
    private let scoreColor = Color(red: 90 / 255, green: 184 / 255, blue: 118 / 255)
    private let buttonColor = Color(red: 122 / 255, green: 199 / 255, blue: 146 / 255)
    private let amber = Color(red: 214 / 255, green: 162 / 255, blue: 76 / 255)

    @AppStorage("highScore") private var highScore = 0

    @State private var phase: GamePhase = .idle
    @State private var score = 0
    @State private var timeRemaining = 10
    @State private var roundEndsAt: ContinuousClock.Instant?
    @State private var lastTapAt: ContinuousClock.Instant?
    @State private var multiplier = 1
    @State private var buttonSize: CGFloat = 200

    var body: some View {
        VStack(spacing: 0) {
            Text("Tap Frenzy")
                .font(.system(size: 23, weight: .bold, design: .rounded))
                .fontWidth(.expanded)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 28)

            Text(phase == .over ? "FINAL SCORE" : "SCORE")
                .font(.caption.monospaced())
                .tracking(2)
                .foregroundStyle(.secondary)
            Text("\(score)")
                .font(.system(size: 72, weight: .black, design: .rounded))
                .fontWidth(.expanded)
                .monospacedDigit()
                .foregroundStyle(scoreColor)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    if phase == .playing && multiplier > 1 {
                        Text("x\(multiplier)!")
                            .font(.headline.monospaced())
                            .foregroundStyle(.yellow)
                            .accessibilityLabel("\(multiplier) times combo")
                    }
                }
                .padding(.bottom, 16)

            GeometryReader { geometry in
                let fraction = CGFloat(timeRemaining) / CGFloat(roundDuration)
                ZStack(alignment: .leading) {
                    Rectangle().fill(.white.opacity(0.06))
                    Rectangle()
                        .fill(timeRemaining <= 4 ? amber : scoreColor)
                        .frame(width: geometry.size.width * fraction)
                }
                .clipShape(Capsule())
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            .padding(.bottom, 16)
            Text("\(timeRemaining)s left")
                .font(.system(.subheadline, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityLabel("\(timeRemaining) seconds left")
                .padding(.bottom, 48)

            switch phase {
            case .idle, .playing:
                Button(action: tap) {
                    Text("TAP")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .fontWidth(.expanded)
                        .foregroundStyle(backgroundColor)
                        .frame(width: buttonSize, height: buttonSize)
                        .background {
                            Circle()
                                .fill(buttonColor)
                                .shadow(color: scoreColor.opacity(0.28), radius: 22)
                        }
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
                        .tint(buttonColor)
                        .foregroundStyle(backgroundColor)
                }
                .frame(height: initialButtonSize)
            }
        }
        .frame(maxWidth: 340)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundColor.ignoresSafeArea())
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
