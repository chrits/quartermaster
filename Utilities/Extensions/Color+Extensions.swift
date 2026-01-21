import SwiftUI

extension Color {
    func lighter(by percentage: Double = 0.2) -> Color {
        adjust(by: abs(percentage))
    }

    func darker(by percentage: Double = 0.2) -> Color {
        adjust(by: -abs(percentage))
    }

    private func adjust(by percentage: Double) -> Color {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        return Color(
            red: min(max(red + percentage, 0), 1),
            green: min(max(green + percentage, 0), 1),
            blue: min(max(blue + percentage, 0), 1),
            opacity: alpha
        )
    }
}
