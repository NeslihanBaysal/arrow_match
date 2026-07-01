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
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 10)
                .fill(bus.color.color)
                .frame(width: isFront ? 56 : 40, height: isFront ? 40 : 30)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white, lineWidth: isFront ? 3 : 1)
                )
                .shadow(radius: isFront ? 4 : 0)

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
