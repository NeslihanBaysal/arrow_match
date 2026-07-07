import SwiftUI
import UIKit

/// Near-full-screen card announcing a newly reached themed level group. Flips onto the
/// board like the win/lose overlays block it, so closing it just dismisses the card —
/// gameplay underneath was never actually running and simply continues.
struct ThemeUnlockOverlay: View {
    let theme: LevelTheme
    let onClose: () -> Void

    @State private var appeared = false
    @State private var badgePulse = false

    var body: some View {
        ZStack {
            Color.black.opacity(appeared ? 0.65 : 0)
                .ignoresSafeArea()

            card
                .rotation3DEffect(
                    .degrees(appeared ? 0 : 110),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
                .scaleEffect(appeared ? 1 : 0.75)
                .opacity(appeared ? 1 : 0)
                .padding(.horizontal, 18)
                .padding(.vertical, 44)
        }
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.75)) {
                appeared = true
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                badgePulse = true
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                closeButton
            }

            Spacer(minLength: 0)

            badge
                .padding(.bottom, 26)

            VStack(spacing: 14) {
                Text("Yeni Tema\nAçıldı!")
                    .font(.system(size: 50, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 0, x: 2, y: 2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity)

                themePill
            }

            iconRow
                .padding(.top, 34)

            Spacer(minLength: 0)

            ctaButton
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 36)
                .strokeBorder(Color.white.opacity(0.3), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.35), radius: 30, y: 14)
    }

    private var closeButton: some View {
        Button(action: close) {
            Image(systemName: "xmark")
                .font(.headline.bold())
                .foregroundColor(.white)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.white.opacity(0.16)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.3), lineWidth: 1))
        }
    }

    private var badge: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.35), .clear],
                        center: .center, startRadius: 4, endRadius: 90
                    )
                )
                .frame(width: 180, height: 180)
                .scaleEffect(badgePulse ? 1.08 : 0.92)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1.0, green: 0.85, blue: 0.35), Color(red: 1.0, green: 0.62, blue: 0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 108, height: 108)
                .shadow(color: Color(red: 1.0, green: 0.62, blue: 0.15).opacity(0.55), radius: 18, y: 8)

            Circle()
                .strokeBorder(Color.white.opacity(0.75), lineWidth: 3)
                .frame(width: 108, height: 108)

            Image(systemName: "sparkles")
                .font(.system(size: 46, weight: .bold))
                .foregroundColor(.white)
                .rotationEffect(.degrees(badgePulse ? 8 : -8))
        }
    }

    private var themePill: some View {
        Text(theme.name)
            .font(.title3.bold())
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.2)))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
    }

    private var iconRow: some View {
        HStack(spacing: 10) {
            ForEach(theme.icons.indices, id: \.self) { index in
                Text(theme.icons[index])
                    .font(.system(size: 30))
                    .frame(width: 54, height: 54)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.95)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Color.white.opacity(0.6), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 3)
            }
        }
    }

    private var ctaButton: some View {
        Button(action: close) {
            HStack(spacing: 8) {
                Text("Harika!")
                    .font(.headline)
                Image(systemName: "checkmark")
                    .font(.headline.bold())
            }
            .foregroundColor(Color(red: 0.15, green: 0.35, blue: 0.6))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Capsule().fill(Color.white))
            .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
    }

    private var cardBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.32, green: 0.52, blue: 0.86), Color(red: 0.58, green: 0.74, blue: 0.94)],
                        startPoint: .top, endPoint: .bottom
                    )
                )

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 260, height: 260)
                .offset(x: -140, y: -260)

            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 220, height: 220)
                .offset(x: 150, y: 300)
        }
        .clipShape(RoundedRectangle(cornerRadius: 36))
    }

    private func close() {
        withAnimation(.easeIn(duration: 0.2)) {
            appeared = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            onClose()
        }
    }
}
