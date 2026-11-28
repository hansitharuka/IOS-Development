import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 28) {
                    VStack(spacing: 8) {
                        Text("Arcade Lab")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(.white.opacity(0.95))
                        Text("Pick a mode")
                            .font(.headline.smallCaps())
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(.top, 24)

                    NavigationLink {
                        ContentView()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Tap Frenzy")
                                    .font(.title2.weight(.bold))
                                Text("60s round · tap as fast as you can")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            Spacer()
                            Image(systemName: "bolt.fill")
                                .font(.title)
                        }
                        .foregroundStyle(.black)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    NavigationLink {
                        LightItUpView()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Light It Up")
                                    .font(.title2.weight(.bold))
                                Text("Tap the lit card · ramps up over time")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            Spacer()
                            Image(systemName: "sparkles")
                                .font(.title)
                        }
                        .foregroundStyle(.black)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    HomeView()
}
