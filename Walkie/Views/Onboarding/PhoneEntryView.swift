import SwiftUI

struct PhoneEntryView: View {
    @Bindable var form: OnboardingForm
    var onContinue: () -> Void

    @Environment(AppSession.self) private var session
    @State private var showCountries = false
    @State private var isSending = false
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        StepScaffold(
            title: form.isSignUp ? "Let's get you on air" : "Welcome back",
            subtitle: form.isSignUp
                ? "Pick your country and enter your phone number. Friends can find you by it."
                : "Enter the number you signed up with. We'll text you a code.",
            error: error
        ) {
            VStack(spacing: 12) {
                PhoneField(form: form, focused: $focused) { showCountries = true }
            }
        } footer: {
            LoadingButton(title: "Continue", isLoading: isSending, action: next)
                .disabled(!form.isPhoneValid)
        }
        .sheet(isPresented: $showCountries) {
            CountryPicker(selection: $form.country)
        }
        .onAppear { focused = true }
    }

    private func next() {
        error = nil
        // Sign-up asks for the name first and sends the code after; login sends it now.
        guard !form.isSignUp else { onContinue(); return }
        isSending = true
        Task {
            defer { isSending = false }
            do {
                try await session.sendCode(to: form.phone, isSignUp: false)
                onContinue()
            } catch {
                self.error = error.friendly
            }
        }
    }
}

/// Country button + number field, shared by sign-up, login and "add by number".
struct PhoneField: View {
    @Bindable var form: OnboardingForm
    var focused: FocusState<Bool>.Binding
    var onPickCountry: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onPickCountry) {
                HStack(spacing: 6) {
                    Text(form.country.flag).font(.system(size: 24))
                    Text(form.country.dial).font(W.text(18, .semibold)).foregroundStyle(W.ink)
                    Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(W.muted)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 60)
                .background(W.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(W.line))
            }
            .accessibilityLabel("Country: \(form.country.name) \(form.country.dial)")

            FieldBox {
                TextField("Phone number", text: $form.localNumber)
                    .font(W.text(20, .semibold))
                    .foregroundStyle(W.ink)
                    .phoneNumberInput()
                    .focused(focused)
            }
        }
    }
}

struct CountryPicker: View {
    @Binding var selection: Country
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var results: [Country] {
        guard !query.isEmpty else { return Country.all }
        return Country.all.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.dial.contains(query) || $0.id.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List(results) { country in
                Button {
                    selection = country
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Text(country.flag).font(.system(size: 26))
                        Text(country.name).font(W.text(17)).foregroundStyle(W.ink)
                        Spacer()
                        Text(country.dial).font(W.text(16, .semibold)).foregroundStyle(W.muted)
                        if country == selection {
                            Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundStyle(W.signal)
                        }
                    }
                }
                .listRowBackground(W.card)
            }
            .scrollContentBackground(.hidden)
            .background(W.bg)
            .searchable(text: $query, prompt: "Search country or code")
            .navigationTitle("Country")
            .inlineNavTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
        }
    }
}
