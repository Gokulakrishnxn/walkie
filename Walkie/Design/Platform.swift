import SwiftUI

/// Small wrappers for iOS-only modifiers, so shared views stay tidy.
extension View {
    @ViewBuilder func phoneNumberInput() -> some View {
        #if os(iOS)
        self.keyboardType(.phonePad).textContentType(.telephoneNumber)
        #else
        self
        #endif
    }

    @ViewBuilder func oneTimeCodeInput() -> some View {
        #if os(iOS)
        self.keyboardType(.numberPad).textContentType(.oneTimeCode)
        #else
        self
        #endif
    }

    @ViewBuilder func nameInput() -> some View {
        #if os(iOS)
        self.textContentType(.givenName).textInputAutocapitalization(.words)
        #else
        self
        #endif
    }

    @ViewBuilder func codeInput() -> some View {
        #if os(iOS)
        self.textInputAutocapitalization(.characters).autocorrectionDisabled()
        #else
        self
        #endif
    }

    @ViewBuilder func inlineNavTitle() -> some View {
        #if os(iOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }
}
