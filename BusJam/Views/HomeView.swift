import SwiftUI

struct HomeView: View {
    let startingLevel: Int
    let onStart: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.55, blue: 0.85), Color(red: 0.55, green: 0.7, blue: 0.9)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                Image("LaunchLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 40))
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 6)

                Text("Arrow Match")
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundColor(.white)

                Spacer()
                Spacer()

                Button(action: onStart) {
                    Text(startingLevel > 1 ? "Devam Et — Level \(startingLevel)" : "Play")
                        .font(.title2.bold())
                        .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color.white))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 140)
            }
        }
    }
}
