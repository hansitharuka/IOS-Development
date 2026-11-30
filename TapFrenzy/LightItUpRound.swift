struct LightItUpRound {
    static let length = 60

    enum Phase: Equatable {
        case ready, playing, over
    }

    struct Card: Identifiable {
        let id: Int
        var isLit = false
    }

    enum Level: Int {
        case one = 1

        var gridCount: Int { 3 }
        var columns: Int { 3 }
        var litWindow: Duration { .milliseconds(1500) }
        var cadence: Duration { .milliseconds(1875) }
    }

    struct Feedback: Equatable {
        enum Kind {
            case hit, wrong, missed
        }

        let kind: Kind
        let cardID: Int?
        let endsAt: Duration
    }

    private(set) var phase: Phase = .ready
    private(set) var level: Level = .one
    private(set) var cards = (0..<Level.one.gridCount).map { Card(id: $0) }
    private(set) var score = 0
    private(set) var secondsRemaining = length
    private(set) var feedback: Feedback?
    private var litUntil: Duration?
    private var nextLightAt: Duration = .zero

    mutating func start() {
        self = Self()
        phase = .playing
        advance(to: .zero)
    }

    mutating func advance(to elapsed: Duration) {
        refresh(at: elapsed)
        guard phase == .playing, elapsed >= nextLightAt,
              elapsed + level.litWindow <= .seconds(Self.length) else { return }

        if let index = cards.indices.randomElement() {
            cards[index].isLit = true
        }
        litUntil = elapsed + level.litWindow
        nextLightAt = elapsed + level.cadence
    }

    mutating func tap(cardID: Int, at elapsed: Duration) {
        refresh(at: elapsed)
        guard phase == .playing, litUntil != nil,
              let index = cards.firstIndex(where: { $0.id == cardID }) else { return }

        if cards[index].isLit {
            score += 1
            cards[index].isLit = false
            if !cards.contains(where: \.isLit) { litUntil = nil }
            flash(.hit, cardID: cardID, at: elapsed)
        } else {
            penalize(.wrong, cardID: cardID, at: elapsed)
        }
    }

    private mutating func refresh(at elapsed: Duration) {
        guard phase == .playing else { return }
        secondsRemaining = max(0, Self.length - Int(elapsed.components.seconds))
        if let feedback, elapsed >= feedback.endsAt { self.feedback = nil }

        if let litUntil, elapsed >= litUntil {
            let missedCardID = cards.first(where: \.isLit)?.id
            clearLights()
            penalize(.missed, cardID: missedCardID, at: elapsed)
        }

        if secondsRemaining == 0 {
            phase = .over
            clearLights()
        }
    }

    private mutating func clearLights() {
        for index in cards.indices { cards[index].isLit = false }
        litUntil = nil
    }

    private mutating func penalize(_ kind: Feedback.Kind, cardID: Int?, at elapsed: Duration) {
        score = max(0, score - 1)
        flash(kind, cardID: cardID, at: elapsed)
    }

    private mutating func flash(_ kind: Feedback.Kind, cardID: Int?, at elapsed: Duration) {
        feedback = Feedback(kind: kind, cardID: cardID, endsAt: elapsed + .milliseconds(350))
    }
}
