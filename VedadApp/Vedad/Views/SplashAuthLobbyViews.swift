import SwiftUI
import PhotosUI
import UIKit

struct SplashView: View {
    @EnvironmentObject private var store: AppStore
    @State private var glow = false
    @State private var glitchOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.red.opacity(0.35), lineWidth: 2)
                    .frame(width: 170, height: 170)
                    .scaleEffect(glow ? 1.15 : 0.92)
                    .opacity(glow ? 0.2 : 0.85)

                Group {
                    if UIImage(named: "VedadLogo") != nil {
                        Image("VedadLogo")
                            .resizable()
                            .scaledToFit()
                    } else {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 76))
                            .foregroundStyle(.red)
                    }
                }
                .frame(width: 132, height: 132)
                .clipShape(Circle())
                .shadow(color: .red.opacity(0.9), radius: glow ? 28 : 10)
                .offset(x: glitchOffset)
            }

            Text("VEDAD")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .tracking(6)
                .foregroundStyle(.white)

            Text(store.l10n.appTagline)
                .font(.caption.monospaced())
                .foregroundStyle(.red.opacity(0.9))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                glow = true
            }
            Task {
                for _ in 0..<4 {
                    try? await Task.sleep(nanoseconds: 180_000_000)
                    glitchOffset = CGFloat.random(in: -5...5)
                }
                glitchOffset = 0
                try? await Task.sleep(nanoseconds: 1_100_000_000)
                store.finishSplash()
            }
        }
    }
}

struct AuthView: View {
    @EnvironmentObject private var store: AppStore
    @State private var mode: AuthMode = .invite
    @State private var inviteCode = ""
    @State private var step = 1

    @State private var displayName = ""
    @State private var username = ""
    @State private var password = ""
    @State private var bio = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var avatarData: Data?

    @State private var showSentMotion = false

    enum AuthMode { case invite, credentials }

    var body: some View {
        let l10n = store.l10n

        ScrollView {
            VStack(spacing: 18) {
                HStack {
                    Spacer()
                    Picker("", selection: Binding(
                        get: { store.language },
                        set: { store.setLanguage($0) }
                    )) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 170)
                }

                Picker("", selection: $mode) {
                    Text(l10n.tabInvite).tag(AuthMode.invite)
                    Text(l10n.tabCredentials).tag(AuthMode.credentials)
                }
                .pickerStyle(.segmented)
                .glassSurface(radius: 16)

                if mode == .invite {
                    if step == 1 {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(l10n.enterTeamCode)
                                .font(.headline)
                            TextField(l10n.codePlaceholder, text: $inviteCode)
                                .textInputAutocapitalization(.characters)
                                .padding()
                                .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))

                            Button(l10n.checkCode) {
                                if store.teamForInviteCode(inviteCode) != nil {
                                    withAnimation { step = 2 }
                                } else {
                                    store.alertMessage = l10n.invalidCode
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                            .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .glassSurface()
                    } else {
                        VStack(spacing: 12) {
                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                AvatarView(data: avatarData, title: displayName.isEmpty ? "V" : displayName, size: 84, accent: .red)
                            }
                            TextField(l10n.displayName, text: $displayName)
                                .padding()
                                .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                            TextField(l10n.username, text: $username)
                                .textInputAutocapitalization(.never)
                                .padding()
                                .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                            SecureField(l10n.password, text: $password)
                                .padding()
                                .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                            TextField(l10n.bio, text: $bio)
                                .padding()
                                .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))

                            Button(l10n.submitRequest) {
                                if store.submitJoinRequest(
                                    inviteCode: inviteCode,
                                    displayName: displayName,
                                    username: username,
                                    password: password,
                                    bio: bio,
                                    avatarData: avatarData
                                ) {
                                    withAnimation { showSentMotion = true }
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                            .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .glassSurface()
                    }
                } else {
                    VStack(spacing: 12) {
                        TextField(l10n.username, text: $username)
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                        SecureField(l10n.loginPassword, text: $password)
                            .padding()
                            .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
                        Button(l10n.loginButton) {
                            _ = store.loginWithCredentials(username: username, password: password)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .glassSurface()
                }
            }
            .padding()
        }
        .onChange(of: selectedPhoto) { _, item in
            Task { avatarData = try? await item?.loadTransferable(type: Data.self) }
        }
        .overlay {
            if showSentMotion {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.green)
                    Text(l10n.requestSent)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                }
                .padding(28)
                .glassSurface(radius: 26, accent: .green)
            }
        }
    }
}

struct LobbyView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        let l10n = store.l10n

        ZStack {
            SnowfallOverlayView()

            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 10) {
                        Image(systemName: "snowflake.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.cyan)
                        Text(l10n.waitingApproval)
                            .font(.title3.bold())
                        Text(l10n.waitingDesc)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .glassSurface(accent: .cyan)

                    LinkRow(title: l10n.telegramChannel, subtitle: "@vedadX", urlString: "https://t.me/vedadX", icon: "paperplane.fill")
                    LinkRow(title: l10n.doxbinTitle, subtitle: "daddyzeta (doxbin.net)", urlString: "https://doxbin.net/user/daddyzeta", icon: "doc.text.magnifyingglass")
                    LinkRow(title: l10n.telegramAdmin, subtitle: "@Tikce", urlString: "https://t.me/Tikce", icon: "person.crop.circle.badge.checkmark")

                    Button(l10n.logout, role: .destructive) {
                        store.logout()
                    }
                    .padding(.top, 8)
                }
                .padding()
            }
        }
    }
}

private struct LinkRow: View {
    let title: String
    let subtitle: String
    let urlString: String
    let icon: String

    var body: some View {
        if let url = URL(string: urlString) {
            Link(destination: url) {
                HStack {
                    Image(systemName: icon)
                        .foregroundStyle(.red)
                    VStack(alignment: .leading) {
                        Text(title).font(.headline)
                        Text(subtitle).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.left")
                }
                .padding()
                .glassSurface()
            }
        }
    }
}

struct BannedView: View {
    @EnvironmentObject private var store: AppStore
    var body: some View {
        let l10n = store.l10n
        VStack(spacing: 16) {
            Image(systemName: "nosign")
                .font(.system(size: 64))
                .foregroundStyle(.red)
            Text(l10n.bannedTitle)
                .font(.title2.bold())
            Button(l10n.logoutShort) { store.logout() }
                .buttonStyle(.bordered)
        }
        .padding()
        .glassSurface()
    }
}
