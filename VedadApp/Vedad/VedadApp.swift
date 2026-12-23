import SwiftUI

@main
struct VedadApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootRouterView()
                .environmentObject(store)
                .preferredColorScheme(store.isDarkMode ? .dark : .light)
                .environment(\.layoutDirection, store.language == .fa ? .rightToLeft : .leftToRight)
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
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            case .banned:
                BannedView()
                    .transition(.opacity)
            default:
                MainTabShellView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: store.route)
        .alert(
            "Vedad",
            isPresented: Binding(
                get: { store.alertMessage != nil },
                set: { if !$0 { store.alertMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { store.alertMessage = nil }
        } message: {
            Text(store.alertMessage ?? "")
        }
    }
}
