import SwiftUI

struct NameEntryView: View {
    @Bindable var form: OnboardingForm
    var onContinue: () -> Void

    @Environment(AppSession.self) private var session
    @State private var isSending = false
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        StepScaffold(
            title: "What should friends call you?",
            subtitle: "This is the name your family and friends see when you talk.",
            error: error
        ) {
            VStack(alignment: .leading, spacing: 16) {
                FieldBox {
                    TextField("Your name", text: $form.name)
                        .font(W.text(20, .semibold))
                        .foregroundStyle(W.ink)
                        .nameInput()
                        .focused($focused)
                        .submitLabel(.continue)
                        .onSubmit(next)
                }
                HStack(spacing: 12) {
                    AvatarView(name: form.name.isEmpty ? "?" : form.name, size: 44)
                    Text("Your number \(form.displayPhone)")
                        .font(W.text(15))
                        .foregroundStyle(W.muted)
                }
            }
        } footer: {
            LoadingButton(title: "Send code", isLoading: isSending, action: next)
                .disabled(!form.isNameValid)
        }
        .onAppear { focused = true }
    }

    private func next() {
        guard form.isNameValid, !isSending else { return }
        error = nil
        isSending = true
        Task {
            defer { isSending = false }
            do {
                session.pendingName = form.name
                try await session.sendCode(to: form.phone, isSignUp: true)
                onContinue()
            } catch {
                self.error = error.friendly
            }
        }
    }
}
