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

    var l10n: L10n { L10n(lang: language) }

    init() {
        loadSeedOrSavedData()
        startLiveSync()
    }

    func startLiveSync() {
        vpsClient.updateBaseURL(vpsBaseURL)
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
            // در صورت قطع موقت سرور، داده‌های کش‌شده محلی باقی می‌مانند
        }
    }

    private func applyRemoteState(_ state: VPSStateResponse) {
        let existingAvatars = Dictionary(uniqueKeysWithValues: teams.compactMap { t in t.avatarData.map { (t.id, $0) } })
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
        } else if let uname = prevCurrentUsername, let matched = users.first(where: { $0.username.lowercased() == uname.lowercased() }) {
            currentUser = matched
            if route != .splash { routeForUser(matched) }
        }
    }

    private func handleSocketEvent(type: String, payload: Data) async {
        switch type {
        case "user_created", "user_updated", "team_updated", "message_created":
            await syncFromVPS()
        default:
            break
        }
    }
