import SwiftUI

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    var tint: Color = W.signal
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(W.text(18, .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(tint.opacity(isEnabled ? 1 : 0.35), in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(W.text(17, .semibold))
            .foregroundStyle(W.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().strokeBorder(W.line, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Primary button that shows a spinner while `isLoading`.
struct LoadingButton: View {
    let title: String
    var isLoading: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title).opacity(isLoading ? 0 : 1)
                if isLoading { ProgressView().tint(.white) }
            }
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(isLoading)
    }
}

// MARK: - Avatar

struct AvatarView: View {
    let name: String
    var color: String = "signal"
    var size: CGFloat = 48
    var isLive = false

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }

    var body: some View {
        Circle()
            .fill(W.avatarColor(color).gradient)
            .frame(width: size, height: size)
            .overlay(
                Text(initials)
                    .font(.system(size: size * 0.38, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            )
            .overlay(alignment: .bottomTrailing) {
                if isLive {
                    Circle().fill(W.live)
                        .frame(width: size * 0.28, height: size * 0.28)
                        .overlay(Circle().stroke(W.bg, lineWidth: 3))
                }
            }
    }
}

// MARK: - Field container

struct FieldBox<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: 12) { content }
            .padding(.horizontal, 18)
            .frame(minHeight: 60)
            .background(W.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(W.line, lineWidth: 1))
    }
}

// MARK: - Onboarding scaffold

/// Shared layout for the sign-up / login steps: title, subtitle, content, and a pinned bottom action.
struct StepScaffold<Content: View, Footer: View>: View {
    let title: String
    let subtitle: String
    var error: String?
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(W.title(32)).foregroundStyle(W.ink)
                .padding(.top, 12)
            Text(subtitle).font(W.text(17)).foregroundStyle(W.muted)
                .padding(.top, 8)
            content.padding(.top, 28)
            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(W.text(15))
                    .foregroundStyle(W.danger)
                    .padding(.top, 14)
            }
            Spacer(minLength: 16)
            footer
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(W.bg.ignoresSafeArea())
    }
}

// MARK: - Misc

struct Pill: View {
    let text: String
    var color: Color = W.live

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(W.text(13, .bold))
        }
        .foregroundStyle(W.ink)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(W.card, in: Capsule())
        .overlay(Capsule().strokeBorder(W.line))
    }
}

/// Decorative level bars, seeded so a clip always draws the same shape.
struct WaveBars: View {
    let seed: String
    var count = 22
    var color: Color = W.ink
    var progress: Double = 1

    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(Double(i) / Double(count) < progress ? color : color.opacity(0.3))
                    .frame(width: 3, height: height(i))
            }
        }
        .frame(height: 28)
    }

    private func height(_ i: Int) -> CGFloat {
        var h: UInt64 = 1469598103934665603
        for b in (seed + "\(i)").utf8 { h = (h ^ UInt64(b)) &* 1099511628211 }
        return 6 + CGFloat(h % 22)
    }
}
