import SwiftUI
import PhotosUI

/// The app shown when Supabase isn't configured: the full design, running on sample data.
struct DemoRoot: View {
    @State private var store = DemoStore()

    var body: some View {
        Group {
            if store.signedIn {
                DemoTabs().transition(.opacity.combined(with: .scale(scale: 1.02)))
            } else {
                DemoOnboarding().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: store.signedIn)
        .environment(store)
        .preferredColorScheme(.light)
    }
}

enum OnboardingStep: Hashable { case phone, name, code }

struct DemoOnboarding: View {
    @State private var path: [OnboardingStep] = []

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeScreen { path.append(.phone) }
                .navigationDestination(for: OnboardingStep.self) { step in
                    switch step {
                    case .phone: PhoneScreen { path.append(.name) }
                    case .name: NameScreen { path.append(.code) }
                    case .code: CodeScreen()
                    }
                }
        }
        .tint(W.signal)
    }
}

// MARK: - Welcome

struct WelcomeScreen: View {
    let next: () -> Void

    /// Rows of portraits arranged in a heart, like a family photo wall.
    private let rows: [[Int]] = [[0, 1, 2, 3], [4, 5, 0, 1], [2, 3, 4], [5, 0]]

    var body: some View {
        VStack(spacing: 0) {
            collage
                .padding(.top, 12)

            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    BubbleMark(tint: W.ink)
                        .padding(5)
                        .frame(width: 34, height: 34)
                        .background(W.ink, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Text("walkie").font(.system(size: 22, weight: .bold)).tracking(-0.6).foregroundStyle(W.ink)
                }
                .enter(0.45)
                Text("Your people,\none press away.")
                    .font(.system(size: 34, weight: .bold)).tracking(-1)
                    .foregroundStyle(W.ink)
                    .multilineTextAlignment(.center)
                    .enter(0.52)
                Text("Hold to talk, let go to send. Instant voice for the family and friends who matter.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(W.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .enter(0.58)
            }
            .padding(.top, 28)

            Spacer(minLength: 16)

            VStack(spacing: 6) {
                BigButton(title: "Get started", action: next)
                Button(action: next) {
                    Text("I already have an account")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(W.ink)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(SpringPress())
            }
            .padding(.horizontal, 20)
            .enter(0.66)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .background(W.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var collage: some View {
        VStack(spacing: 8) {
            ForEach(Array(rows.enumerated()), id: \.offset) { r, row in
                HStack(spacing: 8) {
                    ForEach(Array(row.enumerated()), id: \.offset) { c, idx in
                        IllustratedAvatar(art: AvatarArt.all[idx])
                            .clipShape(Circle())
                            .frame(width: 58, height: 58)
                            .padding(3)
                            .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: .black.opacity(0.08), radius: 8, y: 5)
                            .popIn(0.05 + Double(r * 4 + c) * 0.035)
                            .bob(4, period: 2.2 + Double((r + c) % 3) * 0.4, delay: Double(r + c) * 0.2)
                    }
                }
            }
        }
        .padding(.vertical, 26)
        .frame(maxWidth: .infinity)
        .background(Color(hex: 0xE8E8ED), in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(alignment: .bottom) {
            HStack(spacing: 6) {
                LiveDot(size: 7)
                Text("4 on air").font(.system(size: 12, weight: .semibold)).foregroundStyle(W.ink)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(.white, in: Capsule())
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            .offset(y: 14)
            .enter(0.4)
        }
    }
}

// MARK: - Phone

struct PhoneScreen: View {
    @Environment(DemoStore.self) private var store
    let next: () -> Void
    @FocusState private var focused: Bool

    private let countries = [("IN", "India", "+91"), ("US", "United States", "+1"), ("GB", "United Kingdom", "+44"), ("AE", "United Arab Emirates", "+971")]

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 0) {
            StepHeader(step: 1)
            Text("What's your number?").font(.walkie(34, .black)).foregroundStyle(W.ink)
                .padding(.top, 32).enter(0.05)
            Text("We'll text you a 6-digit code. Friends who have your number can find you on Walkie.")
                .font(.walkie(17, .semibold)).foregroundStyle(W.muted)
                .padding(.top, 10).enter(0.1)

            SectionLabel("Phone number").padding(.top, 30)
            HStack(spacing: 10) {
                Menu {
                    ForEach(countries, id: \.0) { c in
                        Button("\(c.1)  \(c.2)") { store.countryCode = c.2 }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(store.countryCode).font(.walkie(17, .heavy)).foregroundStyle(W.ink)
                        Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(W.muted)
                    }
                    .padding(.horizontal, 14).frame(height: 60)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(W.line, lineWidth: 1.5))
                }
                TextField("98765 43210", text: $store.phone)
                    .font(.walkie(20, .heavy)).foregroundStyle(W.ink)
                    .phoneNumberInput()
                    .focused($focused)
                    .padding(.horizontal, 16).frame(height: 60)
                    .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(W.ink.opacity(0.85), lineWidth: 1.5))
            }
            .padding(.top, 8).enter(0.16)

            HStack(spacing: 10) {
                Image(systemName: "lock.fill").foregroundStyle(W.ink)
                Text("Only your friends see your number. We never upload your contacts.")
                    .font(.walkie(13, .bold)).foregroundStyle(W.ink)
            }
            .padding(14)
            .background(W.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.top, 16).enter(0.22)

            Spacer()
            BigButton(title: "Continue", enabled: store.phone.filter(\.isNumber).count >= 6) { next() }
                .enter(0.25)
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 12)
        .background(W.bg.ignoresSafeArea())
        .inlineNavTitle()
    }
}

// MARK: - Name and avatar

struct NameScreen: View {
    @Environment(DemoStore.self) private var store
    let next: () -> Void
    @State private var pick: PhotosPickerItem?

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 0) {
            StepHeader(step: 2)
            Text("What should friends call you?").font(.walkie(32, .black)).foregroundStyle(W.ink)
                .padding(.top, 28).enter(0.05)
            Text("This is the name and picture people see when you talk.")
                .font(.walkie(17, .semibold)).foregroundStyle(W.muted)
                .padding(.top, 8).enter(0.1)

            ZStack(alignment: .bottomTrailing) {
                MyAvatar(size: 112)
                    .shadow(color: W.ink.opacity(0.25), radius: 16, y: 10)
                    .id(store.photo?.count ?? 0)
                    .transition(.scale.combined(with: .opacity))
                PhotosPicker(selection: $pick, matching: .images) {
                    Image(systemName: "camera.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 38, height: 38).background(W.ink, in: Circle())
                        .overlay(Circle().stroke(W.bg, lineWidth: 3))
                }
                .accessibilityLabel("Upload a photo")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 22)
            .popIn(0.12)

            SectionLabel("Your name").padding(.top, 20)
            TextField("Your name", text: $store.name)
                .font(.walkie(20, .heavy)).foregroundStyle(W.ink)
                .nameInput()
                .padding(.horizontal, 16).frame(height: 58)
                .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(W.ink.opacity(0.85), lineWidth: 1.5))
                .padding(.top, 8)

            SectionLabel("Choose an avatar or upload a photo").padding(.top, 20)
            AvatarPickerRow(pick: $pick, size: 44).padding(.top, 10).enter(0.2)

            Spacer()
            BigButton(title: "Send my code", enabled: !store.name.trimmingCharacters(in: .whitespaces).isEmpty) { next() }
            Text("Texting \(store.countryCode) \(store.phone)")
                .font(.walkie(13, .bold)).foregroundStyle(W.muted)
                .frame(maxWidth: .infinity).padding(.top, 12)
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 12)
        .background(W.bg.ignoresSafeArea())
        .inlineNavTitle()
        .onChange(of: pick) { _, item in loadPhoto(item) }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { store.photo = data }
            }
        }
    }
}

/// Six illustrated avatars plus an upload button.
struct AvatarPickerRow: View {
    @Environment(DemoStore.self) private var store
    @Binding var pick: PhotosPickerItem?
    var size: CGFloat
    var ringBackground: Color = W.bg

    var body: some View {
        HStack {
            ForEach(AvatarArt.all) { art in
                let selected = store.photo == nil && store.avatar == art
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        store.avatar = art
                        store.photo = nil
                    }
                } label: {
                    IllustratedAvatar(art: art)
                        .frame(width: size, height: size)
                        .padding(3)
                        .overlay(Circle().stroke(selected ? W.signal : .clear, lineWidth: 2.5))
                        .scaleEffect(selected ? 1.06 : 1)
                }
                .buttonStyle(SpringPress())
                .accessibilityLabel("\(art.id) avatar")
                .accessibilityAddTraits(selected ? .isSelected : [])
                if art != AvatarArt.all.last { Spacer(minLength: 0) }
            }
            Spacer(minLength: 0)
            PhotosPicker(selection: $pick, matching: .images) {
                Image(systemName: store.photo == nil ? "plus" : "photo.fill")
                    .font(.system(size: 17, weight: .bold)).foregroundStyle(W.ink)
                    .frame(width: size, height: size)
                    .background(.white, in: Circle())
                    .overlay(Circle().strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])).foregroundStyle(W.muted.opacity(0.5)))
                    .padding(3)
                    .overlay(Circle().stroke(store.photo != nil ? W.signal : .clear, lineWidth: 2.5))
            }
            .accessibilityLabel("Upload a photo")
        }
    }
}

// MARK: - Code

struct CodeScreen: View {
    @Environment(DemoStore.self) private var store
    @State private var code = "482"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StepHeader(step: 3)
            Text("Enter the code").font(.walkie(34, .black)).foregroundStyle(W.ink)
                .padding(.top, 28).enter(0.05)
            Text("Sent to \(store.countryCode) \(store.phone).")
                .font(.walkie(17, .semibold)).foregroundStyle(W.muted)
                .padding(.top, 8).enter(0.1)

            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { i in
                    let chars = Array(code)
                    let digit = i < chars.count ? String(chars[i]) : ""
                    Text(digit)
                        .font(.walkie(28, .black)).foregroundStyle(W.ink)
                        .frame(maxWidth: .infinity, minHeight: 62)
                        .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(i == code.count ? W.signal : W.line, lineWidth: i == code.count ? 2 : 1.5))
                        .scaleEffect(digit.isEmpty ? 1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: digit)
                }
            }
            .padding(.top, 26).enter(0.15)

            HStack {
                Text("Resend code in 0:24")
                Spacer()
                if code.count == 6 {
                    Label("Code accepted", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: 0x178A54))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .font(.walkie(14, .bold)).foregroundStyle(W.muted)
            .padding(.top, 14)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: code.count)

            BigButton(title: "Verify and start talking", enabled: code.count == 6) {
                store.signedIn = true
            }
            .padding(.top, 20).enter(0.22)

            Spacer()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "del"], id: \.self) { key in
                    if key.isEmpty {
                        Color.clear.frame(height: 54)
                    } else {
                        Button {
                            if key == "del" { if !code.isEmpty { code.removeLast() } }
                            else if code.count < 6 { code.append(key) }
                        } label: {
                            Group {
                                if key == "del" { Image(systemName: "delete.left") } else { Text(key) }
                            }
                            .font(.walkie(24, .heavy)).foregroundStyle(W.ink)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background(key == "del" ? .clear : .white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(SpringPress())
                        .accessibilityLabel(key == "del" ? "Delete" : key)
                    }
                }
            }
            .enter(0.3)
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 8)
        .background(W.bg.ignoresSafeArea())
        .inlineNavTitle()
    }
}
