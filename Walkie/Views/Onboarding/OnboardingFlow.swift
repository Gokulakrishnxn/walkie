import SwiftUI

/// Sign up:  Welcome → Country + phone → Name → OTP
/// Log in:   Welcome → Phone → OTP
struct OnboardingFlow: View {
    enum Route: Hashable { case phone, name, otp }

    @State private var path: [Route] = []
    @State private var form = OnboardingForm()

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(
                onGetStarted: { form.isSignUp = true; path = [.phone] },
                onLogIn: { form.isSignUp = false; path = [.phone] }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .phone: PhoneEntryView(form: form) { path.append(form.isSignUp ? .name : .otp) }
                case .name:  NameEntryView(form: form) { path.append(.otp) }
                case .otp:   OTPView(form: form)
                }
            }
        }
        .tint(W.ink)
    }
}

@MainActor @Observable
final class OnboardingForm {
    var isSignUp = true
    var country = Country.current
    var localNumber = ""
    var name = ""

    var phone: String { country.e164(localNumber) }
    var isPhoneValid: Bool { (6...14).contains(localNumber.filter(\.isNumber).count) }
    var isNameValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && name.count <= 40 }

    /// "+91 98765 43210" style, for showing the number back to the user.
    var displayPhone: String { "\(country.dial) \(localNumber.filter(\.isNumber))" }
}
