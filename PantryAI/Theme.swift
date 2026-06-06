import SwiftUI

enum AppTheme {
    // Primary gradient - vibrant teal to mint
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "38C7D8"), Color(hex: "5FE3A1")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Secondary gradient - soft coral to pink
    static let secondaryGradient = LinearGradient(
        colors: [Color(hex: "FF8A9B"), Color(hex: "FFB199")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Accent gradient - purple to blue
    static let accentGradient = LinearGradient(
        colors: [Color(hex: "8B7BF7"), Color(hex: "5DADEC")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Background colors - adaptive for dark mode
    static let backgroundPrimary = Color("BackgroundPrimary")
    static let backgroundCard = Color("BackgroundCard")

    // Primary colors
    static let primary = Color(hex: "38C7D8")
    static let primaryLight = Color(hex: "5FE3A1")
    static let secondary = Color(hex: "FF8A9B")
    static let accent = Color(hex: "8B7BF7")

    // Text colors - adaptive for dark mode
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let textMuted = Color("TextMuted")

    // Chip colors
    static let chipColors: [Color] = [
        Color(hex: "38C7D8"),
        Color(hex: "5FE3A1"),
        Color(hex: "FF8A9B"),
        Color(hex: "8B7BF7"),
        Color(hex: "FFB199"),
        Color(hex: "5DADEC")
    ]

    static func chipColor(for index: Int) -> Color {
        chipColors[index % chipColors.count]
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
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
