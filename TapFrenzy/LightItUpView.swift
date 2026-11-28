import SwiftUI

private struct Card: Identifiable, Hashable {
    let id: Int
}

private enum Level: Int, CaseIterable {
    case L1, L2, L3, L4

    var gridCount: Int {
        switch self {
        case .L1: return 3
        case .L2: return 4
        case .L3: return 6
        case .L4: return 9
        }
    }

    var columns: Int {
        switch self {
        case .L1: return 3
        case .L2: return 4
        case .L3: return 3
        case .L4: return 3 
        }
    }

    var litWindow: Double {
        switch self {
        case .L1: return 1.5
        case .L2: return 1.2
        case .L3: return 1.0
        case .L4: return 0.8
        }
    }
    
    var color: Color {
        switch self {
        case .L1: return .green
        case .L2: return .yellow
        case .L3: return .orange
        case .L4: return .red
        }
    }
}

struct LightItUpView: View {
    @State private var cards: [Card] = (0..<3).map { Card(id: $0) }
    @State private var litIndices: Set<Int> = []
    @State private var score: Int = 0
    @State private var timeRemaining: Int = 60
    @State private var isRunning: Bool = false
    @State private var currentLevel: Level = .L1
    @State private var feedbackColor: Color? = nil
    @State private var showLevelUp: Bool = false
    @State private var lastAnnouncedLevel: Level = .L1

    @AppStorage("lightItUpBest") private var bestScore: Int = 0

    @State private var showResult: Bool = false

    // Publishers
    @State private var tickInterval: Double = Level.L1.litWindow
    @State private var tickTimer: Timer? = nil
    @State private var roundTimer: Timer? = nil

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                header
                grid
                footer
            }
            .padding(20)
            
            if showLevelUp {
                Text("Level \(currentLevel.rawValue + 1)!")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(
                        Capsule().stroke(currentLevel.color.opacity(0.8), lineWidth: 2)
                    )
                    .foregroundStyle(.white)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationTitle("Light It Up")
        .toolbar { toolbarContent }
        .sheet(isPresented: $showResult, onDismiss: resetForNextRound) {
            resultSheet
                .presentationDetents([.fraction(0.35)])
                .presentationDragIndicator(.visible)
                .presentationBackground(.ultraThinMaterial)
        }
        .onDisappear { stopAllTimers() }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("SCORE")
                .font(.headline.smallCaps())
                .foregroundStyle(.white.opacity(0.6))
            Text("\(score)")
                .font(.system(size: 48, weight: .heavy, design: .rounded))
                .foregroundStyle(currentLevel.color)
                .monospacedDigit()

            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08)).frame(height: 10)
                GeometryReader { geo in
                    let width = geo.size.width
                    let progress = CGFloat(timeRemaining) / 60.0
                    Capsule()
                        .fill(currentLevel.color)
                        .frame(width: max(0, width * progress), height: 10)
                        .animation(.easeInOut(duration: 0.2), value: timeRemaining)
                }
                .frame(height: 10)
            }
            Text(isRunning ? "\(timeRemaining)s left" : (score == 0 ? "tap Start to play" : "round over — tap Play Again"))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .monospacedDigit()
        }
    }

    private var grid: some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 12), count: currentLevel.columns)
        return LazyVGrid(columns: cols, spacing: 12) {
            ForEach(Array(cards.enumerated()), id: \.0) { index, card in
                let isLit = litIndices.contains(index)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isLit ? currentLevel.color.opacity(0.9) : Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(isLit ? Color.white.opacity(0.9) : Color.white.opacity(0.15), lineWidth: isLit ? 2 : 1)
                    )
                    .aspectRatio(1, contentMode: .fit)
                    .scaleEffect(isLit ? 1.08 : 1.0)
                    .animation(.easeInOut(duration: 0.15), value: isLit)
                    .overlay(alignment: .center) {
                        if let feedbackColor, isLit == false {
                            Circle().fill(feedbackColor.opacity(0.15)).padding(6)
                                .transition(.opacity)
                        }
                    }
                    .onTapGesture { handleTap(index: index, isLit: isLit) }
                    .accessibilityLabel(isLit ? "Lit card" : "Card")
            }
        }
    }

    private var footer: some View {
        HStack {
            Text("Best: \(bestScore)")
                .foregroundStyle(.white.opacity(0.7))
                .font(.footnote)
            Spacer()
            Button(action: toggleGame) {
                Text(isRunning ? "Stop" : "Start")
                    .font(.headline)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(isRunning ? Color.red : currentLevel.color, in: Capsule())
                    .foregroundStyle(.black)
            }
            .accessibilityLabel(isRunning ? "Stop game" : "Start game")
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: resetForNextRound) {
                Image(systemName: "arrow.counterclockwise")
            }
            .disabled(isRunning)
        }
    }

    private var resultSheet: some View {
        VStack(spacing: 16) {
            Capsule().fill(Color.white.opacity(0.2)).frame(width: 40, height: 5).padding(.top, 8)
            Text("Round Over")
                .font(.title.bold())
            HStack(spacing: 24) {
                VStack {
                    Text("SCORE").font(.caption.smallCaps()).foregroundStyle(.secondary)
                    Text("\(score)").font(.system(size: 40, weight: .heavy, design: .rounded)).monospacedDigit()
                }
                VStack {
                    Text("BEST").font(.caption.smallCaps()).foregroundStyle(.secondary)
                    Text("\(bestScore)").font(.system(size: 40, weight: .heavy, design: .rounded)).monospacedDigit()
                }
            }
            Button(action: { showResult = false; startGame() }) {
                Text("Play Again")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .foregroundStyle(.black)
            }
            .padding(.top, 8)
        }
        .padding(24)
    }

    private func toggleGame() {
        if isRunning { endGame() } else { startGame() }
    }

    private func startGame() {
        score = 0
        timeRemaining = 60
        isRunning = true
        currentLevel = .L1
        lastAnnouncedLevel = .L1
        showLevelUp = false
        tickInterval = currentLevel.litWindow
        feedbackColor = nil
        litIndices.removeAll()
        regenerateCards(for: currentLevel)

        stopAllTimers()
        // Round countdown timer
        roundTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            guard isRunning else { return }
            timeRemaining -= 1
            updateLevel()
            if timeRemaining <= 0 { endGame() }
        }
        RunLoop.main.add(roundTimer!, forMode: .common)

        // Tick timer for lighting
        scheduleTickTimer()
    }

    private func scheduleTickTimer() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { _ in
            guard isRunning else { return }
            lightRandomCards()
        }
        if let tickTimer { RunLoop.main.add(tickTimer, forMode: .common) }
    }

    private func endGame() {
        isRunning = false
        stopAllTimers()
        litIndices.removeAll()
        if score > bestScore { bestScore = score }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { showResult = true }
    }

    private func stopAllTimers() {
        tickTimer?.invalidate(); tickTimer = nil
        roundTimer?.invalidate(); roundTimer = nil
    }

    private func resetForNextRound() {
        isRunning = false
        timeRemaining = 60
        currentLevel = .L1
        lastAnnouncedLevel = .L1
        showLevelUp = false
        tickInterval = currentLevel.litWindow
        litIndices.removeAll()
        feedbackColor = nil
        regenerateCards(for: currentLevel)
        stopAllTimers()
    }

    private func updateLevel() {
        let elapsed = 60 - timeRemaining
        let newLevel: Level
        switch elapsed {
        case 0..<15: newLevel = .L1
        case 15..<30: newLevel = .L2
        case 30..<45: newLevel = .L3
        default: newLevel = .L4
        }
        if newLevel != currentLevel {
            currentLevel = newLevel
            tickInterval = newLevel.litWindow
            regenerateCards(for: newLevel)
            scheduleTickTimer()
            
            if lastAnnouncedLevel != newLevel {
                lastAnnouncedLevel = newLevel
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { showLevelUp = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    withAnimation(.easeInOut(duration: 0.2)) { showLevelUp = false }
                }
            }
        }
    }

    private func regenerateCards(for level: Level) {
        cards = (0..<level.gridCount).map { Card(id: $0) }
        litIndices = []
    }

    private func handleTap(index: Int, isLit: Bool) {
        guard isRunning else { return }
        if isLit {
            score += 1
            litIndices.remove(index)
            flash(.green)
        } else {
            if score > 0 { score -= 1 }
            flash(.red)
        }
    }

    private func flash(_ color: Color) {
        withAnimation(.easeInOut(duration: 0.15)) { feedbackColor = color }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeInOut(duration: 0.15)) { feedbackColor = nil }
        }
    }

    private func lightRandomCards() {
        litIndices.removeAll()
        let count = cards.count
        guard count > 0 else { return }
        var indices = Array(0..<count)
        indices.shuffle()
        let lights = currentLevel == .L4 ? min(2, count) : 1
        let chosen = indices.prefix(lights)
        for idx in chosen { litIndices.insert(idx) }

        let window = currentLevel.litWindow
        DispatchQueue.main.asyncAfter(deadline: .now() + window) {
            // If still the same lit set, turn off (prevents clearing taps that already changed state)
            litIndices.removeAll()
        }
    }
}

#Preview {
    LightItUpView()
}
