import SwiftUI

struct CarTileView: View {
    let tile: CarTile
    var isBlocked: Bool = false
    var size: CGFloat = 40

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.28)
            .fill(tile.color.color)
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.28)
                    .stroke(Color.black.opacity(0.25), lineWidth: 1.5)
            )
            .overlay(
                Image(systemName: tile.direction.symbolName)
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(.white)
            )
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.2), radius: 2, y: 2)
            .modifier(ShakeEffect(animatableData: isBlocked ? 1 : 0))
    }
}

struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = 6 * sin(animatableData * .pi * 4)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

/// Renders a tile that just left the grid, sliding it off in its arrow direction and
/// fading it out instead of letting it vanish instantly.
struct ExitingTileView: View {
    let tile: CarTile
    let size: CGFloat
    @State private var animate = false

    var body: some View {
        CarTileView(tile: tile, size: size)
            .offset(
                x: animate ? CGFloat(tile.direction.colDelta) * size * 3 : 0,
                y: animate ? CGFloat(tile.direction.rowDelta) * size * 3 : 0
            )
            .opacity(animate ? 0 : 1)
            .scaleEffect(animate ? 0.7 : 1)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeIn(duration: GameViewModel.exitAnimationDuration)) {
                    animate = true
                }
            }
    }
}

/// Renders an undone tile flying back in from the direction it originally left, settling
/// into its restored grid cell instead of just popping back into place.
struct ReturningTileView: View {
    let tile: CarTile
    let size: CGFloat
    @State private var animate = false

    var body: some View {
        CarTileView(tile: tile, size: size)
            .offset(
                x: animate ? 0 : CGFloat(tile.direction.colDelta) * size * 3,
                y: animate ? 0 : CGFloat(tile.direction.rowDelta) * size * 3
            )
            .opacity(animate ? 1 : 0)
            .scaleEffect(animate ? 1 : 0.7)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: GameViewModel.exitAnimationDuration)) {
                    animate = true
                }
            }
    }
}
