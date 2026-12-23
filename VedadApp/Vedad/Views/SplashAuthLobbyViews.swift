import SwiftUI

struct SplashAuthLobbyViews: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        switch store.route {
        case .splash:
            SplashScreenView()
        case .auth:
            AuthScreenView()
        case .banned:
            BannedScreenView()
        default:
            AuthScreenView()
        }
    }
}

private struct SplashScreenView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        VStack(spacing: 16) {
            Image("VedadLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 110, height: 110)
                .clipShape(RoundedRectangle(cornerRadius: 24))

            Text("Vedad")
                .font(.largeTitle.bold())

            ProgressView()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            store.finishSplash()
        }
    }
}

private struct AuthScreenView: View {
    @EnvironmentObject private var store: AppStore

    @State private var isRegisterMode: Bool = false
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var displayName: String = ""
    @State private var inviteCode: String = ""
    @State private var bio: String = ""

    private var l10n: L10n { store.l10n }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("", selection: Binding(
                        get: { store.language },
                        set: { store.setLanguage($0) }
                    )) {
                        ForEach(AppLanguage.allCases, id: \.self) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Picker("", selection: $isRegisterMode) {
                        Text(l10n.login).tag(false)
                        Text(l10n.joinRequest).tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                Section(l10n.credentials) {
                    TextField(l10n.username, text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    SecureField(l10n.password, text: $password)
                }

                if isRegisterMode {
                    Section(l10n.profileDetails) {
                        TextField(l10n.displayName, text: $displayName)
                        TextField(l10n.bio, text: $bio)
                    }

                    Section(l10n.teamAccess) {
                        let teamCodePrompt: String = l10n.enterTeamCode
                        Text(teamCodePrompt)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        TextField(l10n.inviteCode, text: $inviteCode)
                            .textInputAutocapitalization(.characters)
                    }
                }

                Section {
                    if isRegisterMode {
                        Button(l10n.submitRequest) {
                            store.submitJoinRequest(
                                inviteCode: inviteCode,
                                displayName: displayName,
                                username: username,
                                password: password,
                                bio: bio
                            )
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button(l10n.login) {
                            store.login(username: username, password: password)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Vedad")
        }
    }
}

private struct BannedScreenView: View {
    @EnvironmentObject private var store: AppStore

    private var l10n: L10n { store.l10n }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.raised.slash.fill")
                .font(.system(size: 54))
                .foregroundStyle(.red)
            Text(l10n.bannedTitle)
                .font(.title2.bold())
            Text(l10n.bannedSubtitle)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button(l10n.logout) {
                store.logout()
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
}
