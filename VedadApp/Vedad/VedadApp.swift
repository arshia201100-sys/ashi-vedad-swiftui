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

private struct RootRouterView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack {
            switch store.route {
            case .splash:
                SplashView()
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            case .auth:
                AuthView()
                    .transition(.opacity)
            case .banned:
                BannedView()
                    .transition(.opacity)
            default:
                MainTabShellView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: store.route)
    }
}
