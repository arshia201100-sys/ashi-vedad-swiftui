import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pulse = false

    var body: some View {
        ZStack {
            ChristmasGlassBackground(pulse: pulse)

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "FF2A4B").opacity(0.45), .clear],
                                center: .center,
                                startRadius: 8,
                                endRadius: 88
                            )
                        )
                        .frame(width: 170, height: 170)
                        .scaleEffect(pulse ? 1.12 : 0.92)

                    Image("VedadLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 96, height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .stroke(.white.opacity(0.28), lineWidth: 1)
                        )
                        .shadow(color: Color(hex: "FF2A4B").opacity(0.4), radius: 24, y: 10)
                }

                Text("VEDAD")
                    .font(.system(size: 38, weight: .black, design: .serif))
                    .tracking(7)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(hex: "FFD6DC"), Color(hex: "FF4D6D")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                SexyChristmasLoader(label: store.language == .fa ? "در حال آماده‌سازی..." : "Initializing...")
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            store.finishSplash()
        }
    }
}

struct AuthView: View {
    @EnvironmentObject private var store: AppStore

    @State private var isRegisterMode: Bool = false
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var displayName: String = ""
    @State private var inviteCode: String = ""
    @State private var bio: String = ""
    @State private var glowShift: Bool = false

    private var l10n: L10n { store.l10n }

    var body: some View {
        ZStack {
            ChristmasGlassBackground(pulse: glowShift)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header با فونت سریف لوکس و نشان کریسمس
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(Color(hex: "FFB703"))
                            Text("WINTER EDITION")
                                .font(.caption.weight(.bold))
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.75))
                            Image(systemName: "snowflake")
                                .foregroundStyle(Color(hex: "8ECAE6"))
                        }

                        Text("VEDAD")
                            .font(.system(size: 46, weight: .black, design: .serif))
                            .tracking(6)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, Color(hex: "FFE5EC"), Color(hex: "FF2A4B")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: Color(hex: "FF2A4B").opacity(0.45), radius: 18, y: 6)
                    }
                    .padding(.top, 28)

                    // سوییچ زبان شیشه‌ای
                    GlassSegmentSwitch(
                        leftTitle: "فارسی",
                        rightTitle: "English",
                        isRightSelected: store.language == .en
                    ) { right in
                        store.setLanguage(right ? .en : .fa)
                    }

                    // سوییچ ورود / درخواست عضویت
                    GlassSegmentSwitch(
                        leftTitle: l10n.login,
                        rightTitle: l10n.joinRequest,
                        isRightSelected: isRegisterMode
                    ) { right in
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            isRegisterMode = right
                        }
                    }

                    // کارت فرم گلس
                    VStack(spacing: 14) {
                        GlassInputField(
                            icon: "person.fill",
                            placeholder: l10n.username,
                            text: $username,
                            isSecure: false
                        )
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                        GlassInputField(
                            icon: "lock.fill",
                            placeholder: l10n.password,
                            text: $password,
                            isSecure: true
                        )

                        if isRegisterMode {
                            GlassInputField(
                                icon: "sparkles",
                                placeholder: l10n.displayName,
                                text: $displayName,
                                isSecure: false
                            )
                            GlassInputField(
                                icon: "ticket.fill",
                                placeholder: l10n.inviteCode,
                                text: $inviteCode,
                                isSecure: false
                            )
                            .textInputAutocapitalization(.characters)

                            GlassInputField(
                                icon: "text.alignleft",
                                placeholder: l10n.bio,
                                text: $bio,
                                isSecure: false
                            )
                        }
                    }
                    .padding(18)
                    .background(GlassCardSurface())

                    // دکمه اصلی فول‌عرض با لودینگ کریسمسی
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if isRegisterMode {
                            store.submitJoinRequest(
                                inviteCode: inviteCode,
                                displayName: displayName,
                                username: username,
                                password: password,
                                bio: bio
                            )
                        } else {
                            store.login(username: username, password: password)
                        }
                    } label: {
                        ZStack {
                            if store.isAuthenticating {
                                SexyChristmasLoader(
                                    label: store.language == .fa ? "در حال ورود..." : "Signing in..."
                                )
                            } else {
                                HStack(spacing: 10) {
                                    Image(systemName: isRegisterMode ? "paperplane.fill" : "arrow.right.circle.fill")
                                    Text(isRegisterMode ? l10n.submitRequest : l10n.login)
                                        .font(.headline.weight(.bold))
                                }
                            }
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "FF2A4B"), Color(hex: "C9184A"), Color(hex: "1B4332")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color(hex: "FFD166").opacity(0.45), lineWidth: 1)
                        )
                        .shadow(color: Color(hex: "FF2A4B").opacity(0.45), radius: 16, y: 8)
                    }
                    .disabled(store.isAuthenticating)

                    // دکمه سریع تست Owner
                    if !isRegisterMode {
                        Button {
                            username = "owner"
                            password = "123"
                            store.login(username: "owner", password: "123")
                        } label: {
                            Text(store.language == .fa ? "ورود سریع Owner" : "Quick Owner Login")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Color(hex: "FFD166"))
                        }
                        .disabled(store.isAuthenticating)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                glowShift = true
            }
        }
    }
}

struct LobbyView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack {
            ChristmasGlassBackground(pulse: true)
            VStack(spacing: 16) {
                SexyChristmasLoader(label: store.language == .fa ? "در انتظار تایید مدیریت..." : "Awaiting approval...")
                Button(store.l10n.logout) {
                    store.logout()
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "FF2A4B"))
            }
            .padding(28)
            .background(GlassCardSurface())
            .padding()
        }
    }
}

struct BannedView: View {
    @EnvironmentObject private var store: AppStore
    private var l10n: L10n { store.l10n }

    var body: some View {
        ZStack {
            ChristmasGlassBackground(pulse: false)
            VStack(spacing: 16) {
                Image(systemName: "hand.raised.slash.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(Color(hex: "FF2A4B"))
                Text(l10n.bannedTitle)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text(l10n.bannedSubtitle)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.75))
                Button(l10n.logout) {
                    store.logout()
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "FF2A4B"))
            }
            .padding(28)
            .background(GlassCardSurface())
            .padding()
        }
    }
}

// MARK: - اجزای گلس و موشن کریسمسی

private struct ChristmasGlassBackground: View {
    let pulse: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "07080D"),
                    Color(hex: "140B14"),
                    Color(hex: "091915")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: "FF2A4B").opacity(pulse ? 0.24 : 0.14))
                .frame(width: 320, height: 320)
                .blur(radius: 75)
                .offset(x: pulse ? -110 : -70, y: -230)

            Circle()
                .fill(Color(hex: "2D6A4F").opacity(pulse ? 0.26 : 0.16))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: pulse ? 120 : 80, y: 240)

            SnowfallLayer()
                .ignoresSafeArea()
        }
    }
}

private struct SnowfallLayer: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let count = 34
                for i in 0..<count {
                    let seed = Double(i) * 97.13
                    let xBase = (sin(seed) * 0.5 + 0.5) * size.width
                    let drift = sin(t * (0.4 + Double(i % 5) * 0.12) + seed) * 18
                    let speed = 18.0 + Double(i % 7) * 6.5
                    let y = ((t * speed + seed * 13).truncatingRemainder(dividingBy: size.height + 40)) - 20
                    let x = (xBase + drift).truncatingRemainder(dividingBy: size.width)
                    let radius = 1.4 + Double(i % 4) * 0.85
                    let alpha = 0.22 + Double(i % 5) * 0.12

                    let rect = CGRect(x: x, y: y, width: radius * 2, height: radius * 2)
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(.white.opacity(alpha))
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct SexyChristmasLoader: View {
    let label: String
    @State private var spin = false

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.15), lineWidth: 2.5)
                    .frame(width: 22, height: 22)

                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(
                        AngularGradient(
                            colors: [Color(hex: "FF2A4B"), Color(hex: "FFD166"), Color(hex: "52B788"), Color(hex: "FF2A4B")],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                    )
                    .frame(width: 22, height: 22)
                    .rotationEffect(.degrees(spin ? 360 : 0))
            }
            Text(label)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
        .onAppear {
            withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
    }
}

private struct GlassSegmentSwitch: View {
    let leftTitle: String
    let rightTitle: String
    let isRightSelected: Bool
    let onSelect: (Bool) -> Void

    var body: some View {
        HStack(spacing: 6) {
            segmentButton(title: leftTitle, selected: !isRightSelected) { onSelect(false) }
            segmentButton(title: rightTitle, selected: isRightSelected) { onSelect(true) }
        }
        .padding(5)
        .background(GlassCardSurface(radius: 18))
    }

    private func segmentButton(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(selected ? .white : .white.opacity(0.65))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(
                    Group {
                        if selected {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "FF2A4B").opacity(0.85), Color(hex: "800F2F").opacity(0.85)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                )
        }
    }
}

private struct GlassInputField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color(hex: "FF758F"))
                .frame(width: 20)

            if isSecure {
                SecureField(placeholder, text: $text)
                    .foregroundStyle(.white)
            } else {
                TextField(placeholder, text: $text)
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
    }
}

private struct GlassCardSurface: View {
    var radius: CGFloat = 22

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial.opacity(0.55))
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.24), .white.opacity(0.06), Color(hex: "FFD166").opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
