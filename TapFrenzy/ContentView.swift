import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 24) {
            Text("Tap Frenzy")
                .font(.title.bold())
            Text("SCORE")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
            Text("0")
                .font(.system(size: 80, weight: .heavy, design: .rounded))
            Text("10s left")
                .monospacedDigit()
            Button(action: {}) {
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
