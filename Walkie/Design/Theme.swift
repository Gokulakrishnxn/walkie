import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Walkie's design tokens: a premium monochrome base (Apple's system greys, near-black ink)
/// with one soft mint → lavender → pink "aurora" gradient as the accent.
enum W {
    static let bg     = Color.dynamic(light: 0xF2F2F7, dark: 0x000000)
    static let card   = Color.dynamic(light: 0xFFFFFF, dark: 0x1C1C1E)
    static let ink    = Color.dynamic(light: 0x0B0B0F, dark: 0xF5F5F7)
    static let muted  = Color.dynamic(light: 0x6E6E73, dark: 0x98989D)
    static let line   = Color.dynamic(light: 0xE5E5EA, dark: 0x2C2C2E)
    /// Primary action colour: near-black, like the references' pill buttons.
    static let signal = Color(hex: 0x111114)
    static let sky    = Color(hex: 0xA99BD9)
    static let night  = Color(hex: 0x000000)
    static let night2 = Color(hex: 0x16161A)

    static let mint     = Color(hex: 0xA6D8CC)
    static let lavender = Color(hex: 0xA99BD9)
    static let blush    = Color(hex: 0xE6B8D2)
    static let lime     = Color(hex: 0xDDF2B0)

    /// The aurora gradient used for hero headers and highlight cards.
    static let aurora = LinearGradient(colors: [mint, lavender, blush], startPoint: .topLeading, endPoint: .bottomTrailing)
    /// The glossy black of primary pill buttons.
    static let gloss = LinearGradient(colors: [Color(hex: 0x3A3A40), Color(hex: 0x0B0B0F)], startPoint: .top, endPoint: .bottom)
    static let live   = Color(hex: 0x23B26D)
    static let danger = Color(hex: 0xE5484D)

    static func title(_ size: CGFloat = 34) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func text(_ size: CGFloat = 17, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    static func mono(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .semibold, design: .monospaced) }

    /// Avatar colours a profile can pick; keys are stored in `profiles.color`.
    static let avatarPalette: [(key: String, color: Color)] = [
        ("signal", Color(hex: 0x2F80D1)),
        ("tangerine", Color(hex: 0xFF7A2F)),
        ("sky",    Color(hex: 0x2F80ED)),
        ("mint",   Color(hex: 0x23B26D)),
        ("grape",  Color(hex: 0x8E5CF7)),
        ("sun",    Color(hex: 0xF2B10C)),
        ("rose",   Color(hex: 0xE8477C)),
    ]

    static func avatarColor(_ key: String) -> Color {
        avatarPalette.first { $0.key == key }?.color ?? signal
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        #if canImport(UIKit)
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
        #else
        Color(hex: light)
        #endif
    }
}

#if canImport(UIKit)
extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
#endif
