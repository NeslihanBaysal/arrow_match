import SwiftUI

/// First-run tutorial shown once before the player ever sees the home screen. Walks
/// through the core mechanics one screen at a time; skippable at any point via the
/// "Geç" button, or advanceable a step at a time by tapping anywhere on the screen.
struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var stepIndex = 0

    private let steps = OnboardingStep.all

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.35, green: 0.55, blue: 0.85), Color(red: 0.55, green: 0.7, blue: 0.9)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture(perform: advance)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Geç", action: finish)
                        .font(.subheadline.bold())
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.black.opacity(0.2)))
                }
                .padding()

                Spacer()

                steps[stepIndex].illustration
                    .id(stepIndex)
                    .frame(height: 110)
                    .padding(.bottom, 32)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))

                Text(steps[stepIndex].title)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                Text(steps[stepIndex].message)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .padding(.top, 10)

                Spacer()
                Spacer()

                HStack(spacing: 8) {
                    ForEach(steps.indices, id: \.self) { index in
                        Capsule()
                            .fill(Color.white.opacity(index == stepIndex ? 0.95 : 0.35))
                            .frame(width: index == stepIndex ? 22 : 8, height: 8)
                    }
                }
                .padding(.bottom, 18)

                Button(action: advance) {
                    Text(stepIndex == steps.count - 1 ? "Oynamaya Başla" : "İleri")
                        .font(.title3.bold())
                        .foregroundColor(Color(red: 0.2, green: 0.4, blue: 0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color.white))
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 36)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: stepIndex)
    }

    private func advance() {
        if stepIndex < steps.count - 1 {
            stepIndex += 1
        } else {
            finish()
        }
    }

    private func finish() {
        OnboardingStore.markCompleted()
        onFinish()
    }
}

private struct OnboardingStep {
    let title: String
    let message: String
    let illustration: AnyView

    static let all: [OnboardingStep] = [
        OnboardingStep(
            title: "Arrow Match'e Hoş Geldin!",
            message: "Amacın basit: renkli arabaları doğru otobüslere bindirip meydanı tamamen boşaltmak.",
            illustration: AnyView(WelcomeIllustration())
        ),
        OnboardingStep(
            title: "Dokun, Ok Yönünde Kaysın",
            message: "Bir arabaya dokun. Üzerindeki ok hangi yöne bakıyorsa o yöne kayar — ama yolu açık olmalı, önünde başka araba varsa kayamaz.",
            illustration: AnyView(TapMoveIllustration())
        ),
        OnboardingStep(
            title: "Bekleme Alanı",
            message: "Meydandan çıkan arabalar alttaki bekleme alanına park eder. Alan dolarsa yeni araba çıkaramazsın, renkleri iyi planla.",
            illustration: AnyView(BayIllustration())
        ),
        OnboardingStep(
            title: "Otobüsleri Doldur",
            message: "Bekleyen bir araba, en öndeki otobüsle aynı renkteyse otobüse biner. Otobüs dolunca yola çıkar, sıradaki otobüs öne gelir.",
            illustration: AnyView(BusIllustration())
        ),
        OnboardingStep(
            title: "Dikkat: Alan Dolarsa Kaybedersin",
            message: "Bekleme alanı tamamen dolduğunda meydanda hâlâ araba varsa oyunu kaybedersin. Renkleri düşünerek ilerle!",
            illustration: AnyView(LoseWarningIllustration())
        ),
        OnboardingStep(
            title: "Takılırsan Yardım Al",
            message: "Karıştır ile arabaları yeniden diz, Geri Al ile son hamleni geri çevir. İkisini de altın harcayarak ya da reklam izleyerek kullanabilirsin.",
            illustration: AnyView(BoostersIllustration())
        ),
    ]
}

// MARK: - Illustrations

private struct WelcomeIllustration: View {
    @State private var bounce = false

    var body: some View {
        Image("LaunchLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
            .scaleEffect(bounce ? 1.06 : 0.94)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
    }
}

private struct TapMoveIllustration: View {
    @State private var slide = false
    @State private var tap = false
    private let tile = CarTile(color: .blue, direction: .right, row: 0, col: 0)

    var body: some View {
        ZStack {
            HStack(spacing: 14) {
                ForEach(0..<2, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 46, height: 46)
                }
            }
            .offset(x: 66)

            CarTileView(tile: tile, size: 56)
                .offset(x: slide ? 110 : 0)
                .opacity(slide ? 0 : 1)

            Image(systemName: "hand.tap.fill")
                .font(.system(size: 24))
                .foregroundColor(.white.opacity(0.9))
                .scaleEffect(tap ? 1.25 : 0.9)
                .opacity(tap ? 0.4 : 0.9)
                .offset(y: 34)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.0).repeatForever(autoreverses: false)) {
                slide = true
            }
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                tap = true
            }
        }
    }
}

private struct BayIllustration: View {
    private let sample: [CarColor?] = [.red, .yellow, nil, nil]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(sample.enumerated()), id: \.offset) { _, color in
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 46, height: 46)
                    .overlay(
                        Group {
                            if let color {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(color.color)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.25), lineWidth: 1.5))
                                    .padding(5)
                            }
                        }
                    )
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.15)))
    }
}

private struct BusIllustration: View {
    @State private var boarded = false

    var body: some View {
        HStack(spacing: 22) {
            CarTileView(tile: CarTile(color: .green, direction: .right, row: 0, col: 0), size: 44)
                .opacity(boarded ? 0 : 1)
                .offset(x: boarded ? 50 : 0)

            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [CarColor.green.color.opacity(0.92), CarColor.green.color],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 70, height: 52)
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.white.opacity(0.95), lineWidth: 2.5))
                    .shadow(color: CarColor.green.color.opacity(0.55), radius: 7, y: 3)

                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { seat in
                        Circle()
                            .fill(seat < (boarded ? 1 : 0) ? Color.white : Color.white.opacity(0.3))
                            .frame(width: 7, height: 7)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).delay(0.3).repeatForever(autoreverses: true)) {
                boarded = true
            }
        }
    }
}

private struct LoseWarningIllustration: View {
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach([CarColor.red, .blue, .yellow, .pink], id: \.self) { color in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.color)
                        .frame(width: 32, height: 32)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.25), lineWidth: 1.5))
                }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.black.opacity(0.15)))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.red.opacity(pulse ? 0.9 : 0.3), lineWidth: 3)
            )
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

private struct BoostersIllustration: View {
    var body: some View {
        HStack(spacing: 22) {
            boosterIcon("shuffle", "Karıştır")
            boosterIcon("arrow.uturn.backward", "Geri Al")
        }
    }

    private func boosterIcon(_ icon: String, _ label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title.bold())
            Text(label)
                .font(.caption.bold())
        }
        .foregroundColor(.white)
        .frame(width: 84, height: 64)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.black.opacity(0.25)))
    }
}
