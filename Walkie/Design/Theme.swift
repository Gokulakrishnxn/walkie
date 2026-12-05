import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Walkie's design tokens: clean white, deep navy ink and a single sky-blue "signal" accent.
enum W {
    static let bg     = Color.dynamic(light: 0xF3F7FB, dark: 0x0B1420)
    static let card   = Color.dynamic(light: 0xFFFFFF, dark: 0x14202E)
    static let ink    = Color.dynamic(light: 0x0E1B2B, dark: 0xEEF4FA)
    static let muted  = Color.dynamic(light: 0x6B7A8C, dark: 0x8FA0B3)
    static let line   = Color.dynamic(light: 0xDCE5EF, dark: 0x22303F)
    static let signal = Color(hex: 0x2F80D1)
    static let sky    = Color(hex: 0x4A97CF)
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
