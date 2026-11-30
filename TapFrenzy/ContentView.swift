import SwiftUI

struct ContentView: View {
    @State private var score = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("Tap Frenzy")
                .font(.title.bold())
            Text("SCORE")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
            Text("\(score)")
                .font(.system(size: 80, weight: .heavy, design: .rounded))
            Text("10s left")
                .monospacedDigit()
            Button(action: { score += 1 }) {
                Text("TAP")
                    .font(.title.bold())
                    .foregroundStyle(.black)
                    .frame(width: 200, height: 200)
                    .background(.mint, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }
}
