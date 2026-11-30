import SwiftUI

struct HomeView: View {
    @AppStorage("highScore") private var tapFrenzyBest = 0
    @AppStorage("lightItUpBest") private var lightItUpBest = 0

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("Arcade Lab")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                    .accessibilityAddTraits(.isHeader)
                Text("Choose a game")
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 12)

                NavigationLink {
                    ContentView()
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar(.visible, for: .navigationBar)
                } label: {
                    modeLabel("Tap Frenzy", detail: "Tap as fast as you can in 10 seconds.",
                              best: tapFrenzyBest, icon: "bolt.fill", color: .mint)
                }
                NavigationLink {
                    LightItUpView()
                } label: {
                    modeLabel("Light It Up", detail: "Catch the lit cards as the grid grows.",
                              best: lightItUpBest, icon: "square.grid.2x2.fill", color: .blue)
                }
            }
            .buttonStyle(.plain)
            .frame(maxWidth: 360)
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 15 / 255, green: 17 / 255, blue: 20 / 255).ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private func modeLabel(_ title: String, detail: String, best: Int, icon: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3.bold())
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Best: \(best)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(color)
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.footnote.bold())
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.white.opacity(0.09)))
        .contentShape(RoundedRectangle(cornerRadius: 18))
    }
}
