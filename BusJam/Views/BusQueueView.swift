import SwiftUI

struct BusQueueView: View {
    let buses: [Bus]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(buses.prefix(5).enumerated()), id: \.element.id) { index, bus in
                busCard(bus, isFront: index == 0)
            }
            if buses.isEmpty {
                Text("Tüm otobüsler yolda 🚌")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    private func busCard(_ bus: Bus, isFront: Bool) -> some View {
        let width: CGFloat = isFront ? 58 : 42
        let height: CGFloat = isFront ? 44 : 32

        return VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [bus.color.color.opacity(0.92), bus.color.color],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.white.opacity(isFront ? 0.95 : 0.45), lineWidth: isFront ? 2.5 : 1)
                )
                .overlay(
                    Image(systemName: "bus.fill")
                        .font(.system(size: height * 0.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                )
                .shadow(color: bus.color.color.opacity(isFront ? 0.55 : 0), radius: isFront ? 7 : 0, y: 3)

            if isFront {
                HStack(spacing: 3) {
                    ForEach(0..<bus.capacity, id: \.self) { seat in
                        Circle()
                            .fill(seat < bus.filled ? Color.white : Color.white.opacity(0.3))
                            .frame(width: 6, height: 6)
                    }
                }
            }
        }
    }
}
