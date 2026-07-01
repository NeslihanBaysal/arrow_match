import SwiftUI

enum CarColor: String, CaseIterable, Codable {
    case red, blue, yellow, green, pink, orange, cyan

    var color: Color {
        switch self {
        case .red: return Color(red: 0.90, green: 0.25, blue: 0.25)
        case .blue: return Color(red: 0.20, green: 0.45, blue: 0.85)
        case .yellow: return Color(red: 0.98, green: 0.80, blue: 0.20)
        case .green: return Color(red: 0.35, green: 0.75, blue: 0.35)
        case .pink: return Color(red: 0.90, green: 0.35, blue: 0.75)
        case .orange: return Color(red: 0.95, green: 0.55, blue: 0.20)
        case .cyan: return Color(red: 0.30, green: 0.80, blue: 0.90)
        }
    }

    static func palette(count: Int) -> [CarColor] {
        Array(CarColor.allCases.prefix(max(2, min(count, CarColor.allCases.count))))
    }
}
