import SwiftUI

struct Theme {
    // MARK: - Colors
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "6366F1"), Color(hex: "8B5CF6")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let secondaryGradient = LinearGradient(
        colors: [Color(hex: "EC4899"), Color(hex: "EF4444")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardBackground = Color(UIColor.systemBackground)
    static let cardBackgroundSecondary = Color(UIColor.secondarySystemBackground)
    
    // Game-specific colors
    static let powerballRed = Color(hex: "FF0000")
    static let megaMillionsGold = Color(hex: "FFD700")
    static let cashForLifeGreen = Color(hex: "00A86B")
    static let luckyForLifeBlue = Color(hex: "0066CC")
    
    // MARK: - Shadows
    static let cardShadow = Color.black.opacity(0.1)
    
    // MARK: - Corner Radius
    static let cornerRadius: CGFloat = 16
    static let smallCornerRadius: CGFloat = 8
    
    // MARK: - Spacing
    static let spacing: CGFloat = 16
    static let smallSpacing: CGFloat = 8
}

// MARK: - Color Extension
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
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Game Theme
extension LotteryGameType {
    var themeColor: Color {
        switch self {
        case .powerball:
            return Theme.powerballRed
        case .megaMillions:
            return Theme.megaMillionsGold
        case .cashForLife:
            return Theme.cashForLifeGreen
        case .pick3, .pick4:
            return Color.purple
        }
    }
    
    var iconName: String {
        switch self {
        case .powerball, .megaMillions:
            return "star.circle.fill"
        case .cashForLife:
            return "dollarsign.circle.fill"
        case .pick3, .pick4:
            return "number.circle.fill"
        }
    }
}