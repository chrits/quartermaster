import SwiftUI

extension Color {
    // MARK: - Brand Colors

    /// Deep Navy - Primary brand color
    /// Hex: #1E3A5F
    static let navyPrimary = Color("NavyPrimary")

    /// Aged Brass - Accent color
    /// Hex: #C9A227
    static let brassAccent = Color("BrassAccent")

    /// Dark Navy - For headers and emphasis
    /// Hex: #0F1E2F
    static let navyDark = Color("NavyDark")

    /// Light Navy - For secondary elements
    /// Hex: #2D4A6F
    static let navyLight = Color("NavyLight")

    // MARK: - Semantic Colors

    /// Overdue status - Red
    /// Hex: #C54B4B
    static let statusOverdue = Color("StatusOverdue")

    /// Due Soon status - Amber
    /// Hex: #D4A84B
    static let statusDueSoon = Color("StatusDueSoon")

    /// OK status - Green
    /// Hex: #4A8C5E
    static let statusOK = Color("StatusOK")

    // MARK: - Background Colors

    /// Primary background - Off-white with warm tint
    /// Hex: #F8F6F3
    static let backgroundPrimary = Color("BackgroundPrimary")

    /// Secondary background - Slightly darker
    /// Hex: #EFECEA
    static let backgroundSecondary = Color("BackgroundSecondary")

    /// Card background
    /// Hex: #FFFFFF
    static let backgroundCard = Color("BackgroundCard")

    // MARK: - Text Colors

    /// Primary text - Near black
    /// Hex: #1A1A1A
    static let textPrimary = Color("TextPrimary")

    /// Secondary text - Gray
    /// Hex: #6B6B6B
    static let textSecondary = Color("TextSecondary")

    /// Inverse text - For dark backgrounds
    /// Hex: #FFFFFF
    static let textInverse = Color("TextInverse")
}

// MARK: - Hex Color Initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
