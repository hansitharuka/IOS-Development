import Combine
import Foundation
import SwiftUI

struct LightItUpView: View {
    private let clock = ContinuousClock()
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    private let charcoal = Color(red: 15 / 255, green: 17 / 255, blue: 20 / 255)
    private let blue = Color(red: 87 / 255, green: 154 / 255, blue: 246 / 255)

    @AppStorage("lightItUpBest") private var bestScore = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var round = LightItUpRound()
    @State private var startedAt: ContinuousClock.Instant?

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                VStack(spacing: 20) {
                    board
                    Text(feedbackText)
                        .font(.footnote.monospaced())
                        .foregroundStyle(feedbackColor ?? .secondary)
                    if round.phase == .ready {
                        roundButton("Start Round")
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .opacity(round.phase == .over ? 0.22 : 1)
            .accessibilityHidden(round.phase == .over)

            if round.phase == .over {
                results
            }
        }
        .frame(maxWidth: 340)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(charcoal.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onReceive(timer) { _ in
            guard round.phase == .playing, let startedAt else { return }
            round.advance(to: startedAt.duration(to: clock.now))
        }
        .onChange(of: round.phase) { _, phase in
            if phase == .over && round.score > bestScore {
                bestScore = round.score
            }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Text("Light It Up")
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .fontWidth(.expanded)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 8)

            HStack {
                stat("Score", value: round.score)
                stat("Level", value: round.level.rawValue, color: blue)
                stat("Best", value: bestScore)
            }

            ProgressView(value: Double(round.secondsRemaining), total: Double(LightItUpRound.length))
                .tint(blue)
                .accessibilityHidden(true)
            Text("\(round.secondsRemaining)s left")
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityLabel("\(round.secondsRemaining) seconds left")
        }
    }

    private func stat(_ label: String, value: Int, color: Color = .white) -> some View {
        VStack(spacing: 5) {
            Text(label.uppercased())
                .font(.caption2.monospaced())
                .tracking(1.5)
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .monospacedDigit()
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value)")
    }

    private var board: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: round.level.columns)
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(round.cards) { card in
                tile(for: card)
            }
        }
        .frame(maxWidth: 282)
        .disabled(round.phase != .playing)
    }

    private func tile(for card: LightItUpRound.Card) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12)
        let flash = round.feedback?.cardID == card.id ? feedbackColor : nil
        let glow = levelColor

        return Button {
            guard let startedAt else { return }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.12)) {
                round.tap(cardID: card.id, at: startedAt.duration(to: clock.now))
            }
        } label: {
            shape
                .fill(card.isLit ? glow : flash?.opacity(0.45) ?? .white.opacity(0.045))
                .overlay(shape.strokeBorder(card.isLit ? glow : .white.opacity(0.1)))
                .shadow(color: card.isLit ? glow.opacity(0.42) : .clear, radius: 12)
                .aspectRatio(1, contentMode: .fit)
                .scaleEffect(card.isLit && !reduceMotion ? 1.08 : 1)
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.12), value: card.isLit)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.12), value: flash)
        .accessibilityLabel("Card \(card.id + 1)")
        .accessibilityValue(card.isLit ? "Lit" : "Dark")
    }

    private var results: some View {
        VStack(spacing: 12) {
            Text("Round Over")
                .font(.system(.title, design: .rounded, weight: .heavy))
                .accessibilityAddTraits(.isHeader)
            Text("FINAL SCORE")
                .font(.caption.monospaced())
                .tracking(2)
                .foregroundStyle(.secondary)
            Text("\(round.score)")
                .font(.system(size: 64, weight: .black, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(blue)
            Text("Best: \(bestScore)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
            roundButton("Play Again")
        }
        .padding(24)
        .frame(maxWidth: 282)
        .background(charcoal, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.12)))
    }

    private func roundButton(_ title: String) -> some View {
        Button {
            startedAt = clock.now
            round.start()
        } label: {
            Text(title)
                .font(.headline)
                .padding(.horizontal, 22)
                .frame(minHeight: 46)
                .foregroundStyle(charcoal)
                .background(blue, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var feedbackText: String {
        switch round.feedback?.kind {
        case .hit: "+1 point"
        case .wrong: "Wrong card"
        case .missed: "Missed the light"
        case .levelUp: "Level \(round.level.rawValue)!"
        case nil: "Tap the lit cards"
        }
    }

    private var feedbackColor: Color? {
        switch round.feedback?.kind {
        case .hit: .green
        case .wrong, .missed: .red
        case .levelUp: levelColor
        case nil: nil
        }
    }

    private var levelColor: Color {
        switch round.level {
        case .one: blue
        case .two: Color(red: 214 / 255, green: 162 / 255, blue: 76 / 255)
        case .three: .mint
        case .four: .purple
        }
    }
}
