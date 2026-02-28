import SwiftUI

enum AppTheme {
    // MARK: - Adaptive Colors (auto-switch light/dark)
    static let primary = Color("PrimaryColor", bundle: nil)
    static let primaryContainer = Color("PrimaryContainerColor", bundle: nil)

    // Fallback adaptive colors using SwiftUI
    static var adaptivePrimary: Color {
        Color(light: Color(hex: "006A6A"), dark: Color(hex: "4DDADA"))
    }
    static var adaptivePrimaryContainer: Color {
        Color(light: Color(hex: "6FF7F7"), dark: Color(hex: "004F4F"))
    }
    static var adaptiveBackground: Color {
        Color(light: Color(hex: "F5F3F0"), dark: Color(hex: "191C1C"))
    }
    static var adaptiveSurface: Color {
        Color(light: .white, dark: Color(hex: "1E2121"))
    }
    static var adaptiveSurfaceVariant: Color {
        Color(light: Color(hex: "F0EDE8"), dark: Color(hex: "3F4949"))
    }

    // Static colors for non-adaptive contexts
    static let secondary = Color(hex: "4A6363")
    static let tertiary = Color(hex: "4B607C")
    static let error = Color(hex: "BA1A1A")
    static let background = Color(hex: "F5F3F0")
    static let surface = Color.white
    static let surfaceVariant = Color(hex: "F0EDE8")

    // Category colors
    static let lifeColor = Color(hex: "006A6A")
    static let workColor = Color(hex: "4B607C")
    static let waterColor = Color.blue

    // Debt colors
    static let debtRed = Color.red.opacity(0.1)
    static let debtGreen = Color.green.opacity(0.1)

    // MARK: - Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    // MARK: - Padding
    enum Padding {
        static let page: CGFloat = 12
        static let card: CGFloat = 14
        static let header: CGFloat = 16
        static let headerVertical: CGFloat = 12
    }

    // MARK: - Radius
    enum Radius {
        static let small: CGFloat = 4
        static let medium: CGFloat = 8
        static let large: CGFloat = 12
        static let xl: CGFloat = 16
    }
}

// MARK: - Color hex initializer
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

    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traitCollection in
            switch traitCollection.userInterfaceStyle {
            case .dark:
                return UIColor(dark)
            default:
                return UIColor(light)
            }
        })
    }
}
