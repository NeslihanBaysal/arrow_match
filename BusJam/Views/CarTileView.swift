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
