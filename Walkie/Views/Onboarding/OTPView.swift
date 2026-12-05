import Combine
import SwiftUI

struct OTPView: View {
    @Bindable var form: OnboardingForm

    @Environment(AppSession.self) private var session
    @State private var code = ""
    @State private var isVerifying = false
    @State private var error: String?
    @State private var resendIn = 30
    @FocusState private var focused: Bool

    private let length = 6
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        StepScaffold(
            title: "Enter the code",
            subtitle: "We texted a 6-digit code to \(form.displayPhone).",
            error: error
        ) {
            VStack(alignment: .leading, spacing: 20) {
                ZStack {
                    TextField("", text: $code)
                        .oneTimeCodeInput()
                        .focused($focused)
                        .opacity(0.01)
                        .onChange(of: code) { _, new in
                            let digits = String(new.filter(\.isNumber).prefix(length))
                            if digits != new { code = digits }
                            if digits.count == length { verify() }
                        }
                    HStack(spacing: 10) {
                        ForEach(0..<length, id: \.self) { i in box(i) }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { focused = true }
                }

                Button {
                    resend()
                } label: {
                    Text(resendIn > 0 ? "Resend code in \(resendIn)s" : "Resend code")
                        .font(W.text(16, .semibold))
                        .foregroundStyle(resendIn > 0 ? W.muted : W.signal)
                }
                .disabled(resendIn > 0)
            }
        } footer: {
            LoadingButton(title: form.isSignUp ? "Create account" : "Log in", isLoading: isVerifying, action: verify)
                .disabled(code.count < length)
        }
        .onAppear { focused = true }
        .onReceive(timer) { _ in if resendIn > 0 { resendIn -= 1 } }
    }

    private func box(_ i: Int) -> some View {
        let chars = Array(code)
        let char = i < chars.count ? String(chars[i]) : ""
        let isActive = focused && i == min(chars.count, length - 1)
        return Text(char)
            .font(W.title(28))
            .foregroundStyle(W.ink)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(W.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isActive ? W.signal : (error != nil ? W.danger : W.line), lineWidth: isActive ? 2 : 1)
            )
    }

    private func verify() {
        guard code.count == length, !isVerifying else { return }
        error = nil
        isVerifying = true
        Task {
            defer { isVerifying = false }
            do {
                try await session.verify(phone: form.phone, code: code)
            } catch {
                self.error = error.friendly
                code = ""
            }
        }
    }

    private func resend() {
        error = nil
        resendIn = 30
        Task {
            do { try await session.sendCode(to: form.phone, isSignUp: form.isSignUp) }
            catch { self.error = error.friendly }
        }
    }
}
