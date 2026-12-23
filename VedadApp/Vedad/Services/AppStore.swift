import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var route: AppRoute = .splash
    @Published var isDarkMode: Bool = true
    @Published var notificationsEnabled: Bool = true
    @Published var language: AppLanguage = .fa
    @Published var vpsBaseURL: String = "http://65.109.195.140"

    @Published var teams: [Team] = []
    @Published var users: [AppUser] = []
    @Published var messages: [TeamMessage] = []
    @Published var currentUser: AppUser?

    @Published var alertMessage: String?

    private let storageKey = "vedad_store_v2"
    private lazy var vpsClient = VPSClient(baseURL: vpsBaseURL)
    private var hasStartedLiveSync = false

    var l10n: L10n { L10n(lang: language) }

    init() {
        loadSeedOrSavedData()
    }

    func finishSplash() {
        if let user = currentUser {
            routeForUser(user)
        } else {
            route = .auth
        }
        startLiveSync()
    }

    func startLiveSync() {
        vpsClient.updateBaseURL(vpsBaseURL)
        guard !hasStartedLiveSync else {
            Task { await syncFromVPS() }
            return
        }
        hasStartedLiveSync = true

        Task {
            await syncFromVPS()
            vpsClient.connectWebSocket { [weak self] eventType, payload in
                guard let self else { return }
                Task { @MainActor in
                    await self.handleSocketEvent(type: eventType, payload: payload)
                }
            }
        }
    }

    func syncFromVPS() async {
        do {
            let state = try await vpsClient.fetchState()
            applyRemoteState(state)
            saveData()
        } catch {
            // در صورت قطع موقت سرور، داده‌های کش‌شده محلی حفظ می‌شوند
        }
    }

    private func applyRemoteState(_ state: VPSStateResponse) {
        let existingAvatars = Dictionary(
            uniqueKeysWithValues: teams.compactMap { team in
                team.avatarData.map { (team.id, $0) }
            }
        )

        teams = state.teams.map { dto in
            Team(
                id: dto.id,
                name: dto.name,
                bio: dto.bio,
                inviteCode: dto.invite_code,
                avatarData: existingAvatars[dto.id]
            )
        }

        let formatter = ISO8601DateFormatter()
        let prevCurrentId = currentUser?.id
        let prevCurrentUsername = currentUser?.username

        users = state.users.map { dto in
            let role = UserRole(rawValue: dto.role) ?? .member
            let status = UserStatus(rawValue: dto.status) ?? .pending
            let existing = users.first(where: { $0.username.lowercased() == dto.username.lowercased() })
            return AppUser(
                id: existing?.id ?? UUID(),
                username: dto.username,
                password: existing?.password ?? "",
                displayName: dto.display_name,
                bio: dto.bio,
                avatarData: existing?.avatarData,
                accentHex: dto.accent_hex,
                isVerified: dto.is_verified,
                verificationRequested: dto.verification_requested,
                role: role,
                status: status,
                customRank: dto.custom_rank,
                teamId: dto.team_id,
                lastSeen: formatter.date(from: dto.last_seen) ?? Date()
            )
        }

        messages = state.messages.map { dto in
            TeamMessage(
                id: UUID(),
                teamId: dto.team_id,
                senderId: UUID(),
                senderName: dto.sender_name,
                senderRole: UserRole(rawValue: dto.sender_role) ?? .member,
                senderVerified: dto.sender_verified,
                senderRank: dto.sender_rank,
                isAnnouncement: dto.is_announcement,
                text: dto.text,
                createdAt: formatter.date(from: dto.created_at) ?? Date()
            )
        }

        if let id = prevCurrentId, let matched = users.first(where: { $0.id == id }) {
            currentUser = matched
            if route != .splash { routeForUser(matched) }
        } else if let uname = prevCurrentUsername,
                  let matched = users.first(where: { $0.username.lowercased() == uname.lowercased() }) {
            currentUser = matched
            if route != .splash { routeForUser(matched) }
        }
    }

    private func handleSocketEvent(type: String, payload: Data) async {
        _ = payload
        switch type {
        case "user_created", "user_updated", "team_updated", "message_created":
            await syncFromVPS()
        default:
            break
        }
    }

    private func routeForUser(_ user: AppUser) {
        switch user.status {
        case .banned:
            route = .banned
        case .pending:
            route = .pending
        case .approved:
            route = .home
        }
    }

    private func loadSeedOrSavedData() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            isDarkMode = decoded.isDarkMode
            notificationsEnabled = decoded.notificationsEnabled
            language = decoded.language
            teams = decoded.teams
            users = decoded.users
            messages = decoded.messages
            currentUser = decoded.currentUser
            return
        }

        teams = [
            Team(id: 1, name: "Vedad Alpha", bio: "تیم اصلی عملیات و هماهنگی Vedad.", inviteCode: "VEDAD1", avatarData: nil),
            Team(id: 2, name: "Vedad Ghost", bio: "واحد ویژه و تحلیل داده‌ها.", inviteCode: "VEDAD2", avatarData: nil),
            Team(id: 3, name: "Vedad Core", bio: "بخش فنی و زیرساخت.", inviteCode: "VEDAD3", avatarData: nil)
        ]
    }

    private func saveData() {
        let snapshot = Snapshot(
            isDarkMode: isDarkMode,
            notificationsEnabled: notificationsEnabled,
            language: language,
            teams: teams,
            users: users,
            messages: messages,
            currentUser: currentUser
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private struct Snapshot: Codable {
        let isDarkMode: Bool
        let notificationsEnabled: Bool
        let language: AppLanguage
        let teams: [Team]
        let users: [AppUser]
        let messages: [TeamMessage]
        let currentUser: AppUser?
    }
}
