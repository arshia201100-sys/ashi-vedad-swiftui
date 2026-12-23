import SwiftUI

private func hexColor(_ hex: String, fallback: Color = .white) -> Color {
    Color(hex: hex) ?? fallback
}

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
                                colors: [hexColor("FF2A4B", fallback: .red).opacity(0.45), .clear],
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
                        .shadow(color: hexColor("FF2A4B", fallback: .red).opacity(0.4), radius: 24, y: 10)
                }

                Text("VEDAD")
                    .font(.system(size: 38, weight: .black, design: .serif))
                    .tracking(7)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, hexColor("FFD6DC", fallback: .pink), hexColor("FF4D6D", fallback: .red)],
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
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(hexColor("FFB703", fallback: .yellow))
                            Text("WINTER EDITION")
                                .font(.caption.weight(.bold))
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.75))
                            Image(systemName: "snowflake")
                                .foregroundStyle(hexColor("8ECAE6", fallback: .cyan))
                        }

                        Text("VEDAD")
                            .font(.system(size: 46, weight: .black, design: .serif))
                            .tracking(6)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, hexColor("FFE5EC", fallback: .pink), hexColor("FF2A4B", fallback: .red)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: hexColor("FF2A4B", fallback: .red).opacity(0.45), radius: 18, y: 6)
                    }
                    .padding(.top, 28)

                    GlassSegmentSwitch(
                        leftTitle: "فارسی",
                        rightTitle: "English",
                        isRightSelected: store.language == .en
                    ) { right in
                        store.setLanguage(right ? .en : .fa)
                    }

                    GlassSegmentSwitch(
                        leftTitle: l10n.login,
                        rightTitle: l10n.joinRequest,
                        isRightSelected: isRegisterMode
                    ) { right in
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            isRegisterMode = right
                        }
                    }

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
                                colors: [
                                    hexColor("FF2A4B", fallback: .red),
                                    hexColor("C9184A", fallback: .pink),
                                    hexColor("1B4332", fallback: .green)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(hexColor("FFD166", fallback: .yellow).opacity(0.45), lineWidth: 1)
                        )
                        .shadow(color: hexColor("FF2A4B", fallback: .red).opacity(0.45), radius: 16, y: 8)
                    }
                    .disabled(store.isAuthenticating)

                    if !isRegisterMode {
                        Button {
                            username = "owner"
                            password = "123"
                            store.login(username: "owner", password: "123")
                        } label: {
                            Text(store.language == .fa ? "ورود سریع Owner" : "Quick Owner Login")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(hexColor("FFD166", fallback: .yellow))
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
                .tint(hexColor("FF2A4B", fallback: .red))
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
                    .foregroundStyle(hexColor("FF2A4B", fallback: .red))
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
                .tint(hexColor("FF2A4B", fallback: .red))
            }
            .padding(28)
            .background(GlassCardSurface())
            .padding()
        }
    }
}

private struct ChristmasGlassBackground: View {
    let pulse: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    hexColor("07080D", fallback: .black),
                    hexColor("140B14", fallback: .black),
                    hexColor("091915", fallback: .black)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(hexColor("FF2A4B", fallback: .red).opacity(pulse ? 0.24 : 0.14))
                .frame(width: 320, height: 320)
                .blur(radius: 75)
                .offset(x: pulse ? -110 : -70, y: -230)

            Circle()
                .fill(hexColor("2D6A4F", fallback: .green).opacity(pulse ? 0.26 : 0.16))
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
                            colors: [
                                hexColor("FF2A4B", fallback: .red),
                                hexColor("FFD166", fallback: .yellow),
                                hexColor("52B788", fallback: .green),
                                hexColor("FF2A4B", fallback: .red)
                            ],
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
                                        colors: [
                                            hexColor("FF2A4B", fallback: .red).opacity(0.85),
                                            hexColor("800F2F", fallback: .pink).opacity(0.85)
                                        ],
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
                .foregroundStyle(hexColor("FF758F", fallback: .pink))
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
                            colors: [
                                .white.opacity(0.24),
                                .white.opacity(0.06),
                                hexColor("FFD166", fallback: .yellow).opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}
