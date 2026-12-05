import SwiftUI

struct WelcomeView: View {
    var onGetStarted: () -> Void
    var onLogIn: () -> Void

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(W.signal.opacity(0.25 - Double(i) * 0.07), lineWidth: 2)
                        .frame(width: 150 + CGFloat(i) * 60, height: 150 + CGFloat(i) * 60)
                        .scaleEffect(pulse ? 1.06 : 0.94)
                        .animation(.easeInOut(duration: 1.6).repeatForever().delay(Double(i) * 0.2), value: pulse)
                }
                Circle()
                    .fill(W.signal.gradient)
                    .frame(width: 128, height: 128)
                    .shadow(color: W.signal.opacity(0.45), radius: 24, y: 12)
                    .overlay(
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 52, weight: .bold))
                            .foregroundStyle(.white)
                    )
            }
            .frame(height: 300)
            .onAppear { pulse = true }

            Text("walkie")
                .font(W.title(52))
                .foregroundStyle(W.ink)
                .padding(.top, 12)

            Text("Hold. Talk. Let go.\nInstant voice with your family & friends.")
                .font(W.text(18))
                .foregroundStyle(W.muted)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
                .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button("Get started", action: onGetStarted)
                    .buttonStyle(PrimaryButtonStyle())
                Button("I already have an account", action: onLogIn)
                    .buttonStyle(SecondaryButtonStyle())
                Text("By continuing you agree to receive an SMS code. Carrier rates may apply.")
                    .font(W.text(12))
                    .foregroundStyle(W.muted)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(W.bg.ignoresSafeArea())
        .toolbar(.hidden)
    }
}
