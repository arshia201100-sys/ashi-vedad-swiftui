import SwiftUI

@main
struct VedadApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootRouterView()
                .environmentObject(store)
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
        }
    }
}

struct RootRouterView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        let l10n = store.l10n

        ZStack {
            AnimatedBackdropView(
                accent: store.currentUser?.accentColor ?? .red,
                isDark: store.isDarkMode
            )
            .ignoresSafeArea()

            switch store.route {
            case .splash:
                SplashView()
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            case .auth:
                AuthView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
            case .lobby:
                LobbyView()
                    .transition(.opacity)
            case .banned:
                BannedView()
                    .transition(.scale.combined(with: .opacity))
            case .teamHome:
                MainTabShellView()
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: store.route)
        .environment(\.layoutDirection, store.language.layoutDirection)
        .environment(\.locale, Locale(identifier: store.language.rawValue))
        .alert(l10n.systemAlert, isPresented: Binding(
            get: { store.alertMessage != nil },
            set: { if !$0 { store.alertMessage = nil } }
        )) {
            Button(l10n.ok, role: .cancel) { store.alertMessage = nil }
        } message: {
            Text(store.alertMessage ?? "")
        }
    }
}
