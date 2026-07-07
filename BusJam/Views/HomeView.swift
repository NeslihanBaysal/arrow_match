import SwiftUI

struct HomeView: View {
    let startingLevel: Int
    let onStart: () -> Void
    let onShowLevels: () -> Void

    @State private var goldBalance: Int = WalletStore.load()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.55, blue: 0.85), Color(red: 0.55, green: 0.7, blue: 0.9)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    GoldBadge(amount: goldBalance)
                }
                Spacer()
            }
            .padding()
            .padding(.top, 8)

            VStack(spacing: 22) {
                Spacer()

                Image("LaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 40))
                    .shadow(color: .black.opacity(0.25), radius: 14, y: 8)

                Text("Arrow Match")
                    .font(.system(size: 42, weight: .heavy))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.15), radius: 4, y: 2)

                VStack(spacing: 12) {
                    Button(action: onStart) {
                        Text(startingLevel > 1 ? "Devam Et — Level \(startingLevel)" : "Play")
                            .font(.title2.bold())
                            .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.75))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Capsule().fill(Color.white))
                            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    }
                    .padding(.horizontal, 40)

                    Button(action: onShowLevels) {
                        Text("All Levels")
                            .font(.subheadline.bold())
                            .foregroundColor(.white.opacity(0.9))
                            .underline()
                    }
                }
                .padding(.top, 10)

                Spacer()
                Spacer()
            }
        }
        .onAppear { goldBalance = WalletStore.load() }
    }
}
