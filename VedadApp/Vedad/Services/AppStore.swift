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
    @Published var isAuthenticating: Bool = false

    private let storageKey = "vedad_store_mock_v2"
    private var syncTask: Task<Void, Never>?

    var l10n: L10n { L10n(lang: language) }

    var currentTeam: Team? {
        let teamId = currentUser?.teamId ?? teams.first?.id ?? 1
        return teams.first(where: { $0.id == teamId }) ?? teams.first
    }

    var canManageTeamsAndUsers: Bool {
        guard let role = currentUser?.role else { return false }
        return role == .owner || role == .admin
    }

    init() {
        loadSeedData()
    }

    func setLanguage(_ newLanguage: AppLanguage) {
        withAnimation(.easeInOut(duration: 0.2)) {
            language = newLanguage
        }
        saveData()
    }

    func toggleDarkMode() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isDarkMode.toggle()
        }
        saveData()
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
        syncTask?.cancel()
        syncTask = Task { [weak self] in
            guard let self else { return }
            await self.syncFromVPS()
        }
    }

    func syncFromVPS() async {
        guard let url = URL(string: "\(vpsBaseURL)/api/state") else { return }
        var req = URLRequest(url: url)
        req.timeoutInterval = 3
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              let http = resp as? HTTPURLResponse,
              (200..<300).contains(http.statusCode),
              let decoded = try? JSONDecoder().decode(MockStateDTO.self, from: data) else {
            return
        }
        applyMockState(decoded)
        saveData()
    }

    func login(username: String, password: String) {
        let clean = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !clean.isEmpty else {
            alertMessage = language == .fa ? "نام کاربری را وارد کن." : "Enter a username."
            return
        }

        isAuthenticating = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 550_000_000)

            if let existing = users.first(where: { $0.username.lowercased() == clean }) {
                currentUser = existing
                routeForUser(existing)
                isAuthenticating = false
                saveData()
                return
            }

            let isOwner = (clean == "owner")
            let role: UserRole = isOwner ? .owner : .member
            let user = AppUser(
                id: UUID(),
                username: clean,
                password: password,
                displayName: isOwner ? "Vedad Owner" : username.trimmingCharacters(in: .whitespaces),
                bio: isOwner ? "مالک اصلی مجموعه Vedad" : "",
                avatarData: nil,
                accentHex: "FF2A4B",
                isVerified: isOwner,
                verificationRequested: false,
                role: role,
                status: .approved,
                customRank: isOwner ? "Founder" : "Member",
                teamId: teams.first?.id ?? 1,
                lastSeen: Date()
            )
            users.append(user)
            currentUser = user
            routeForUser(user)
            isAuthenticating = false
            saveData()
        }
    }

    func submitJoinRequest(inviteCode: String, displayName: String, username: String, password: String, bio: String) {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanUser.isEmpty else {
            alertMessage = language == .fa ? "نام کاربری را وارد کن." : "Enter a username."
            return
        }

        isAuthenticating = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 550_000_000)

            let code = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            let teamId = teams.first(where: { $0.inviteCode.uppercased() == code })?.id ?? 1
            let user = AppUser(
                id: UUID(),
                username: cleanUser,
                password: password,
                displayName: displayName.isEmpty ? cleanUser : displayName,
                bio: bio,
                avatarData: nil,
                accentHex: "FF2A4B",
                isVerified: false,
                verificationRequested: false,
                role: .member,
                status: .pending,
                customRank: "New",
                teamId: teamId,
                lastSeen: Date()
            )
            users.append(user)
            currentUser = user
            routeForUser(user)
            isAuthenticating = false
            saveData()
        }
    }

    func logout() {
        currentUser = nil
        route = .auth
        saveData()
    }

    func updateProfile(displayName: String, username: String, bio: String, accentHex: String, avatarData: Data?) {
        guard var user = currentUser else { return }
        user.displayName = displayName
        user.username = username
        user.bio = bio
        user.accentHex = accentHex
        if let avatarData { user.avatarData = avatarData }
        currentUser = user
        if let idx = users.firstIndex(where: { $0.id == user.id }) {
            users[idx] = user
        }
        saveData()
    }

    func requestVerification() {
        guard var user = currentUser else { return }
        user.verificationRequested = true
        currentUser = user
        if let idx = users.firstIndex(where: { $0.id == user.id }) {
            users[idx] = user
        }
        saveData()
    }

    func updateTeam(teamId: Int, name: String, bio: String, inviteCode: String) {
        guard let idx = teams.firstIndex(where: { $0.id == teamId }) else { return }
        teams[idx].name = name
        teams[idx].bio = bio
        teams[idx].inviteCode = inviteCode.uppercased()
        saveData()
    }

    func moderateUser(userId: UUID, action: String, customRank: String? = nil) {
        guard let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        switch action {
        case "approve", "unban":
            users[idx].status = .approved
        case "ban":
            if users[idx].role != .owner { users[idx].status = .banned }
        case "promote_admin":
            users[idx].role = .admin
            users[idx].isVerified = true
            users[idx].status = .approved
        case "demote_admin":
            if users[idx].role != .owner { users[idx].role = .member }
        case "verify_approve":
            users[idx].isVerified = true
            users[idx].verificationRequested = false
        case "verify_reject":
            users[idx].isVerified = false
            users[idx].verificationRequested = false
        case "set_rank":
            users[idx].customRank = customRank ?? users[idx].customRank
        default:
            break
        }
        if currentUser?.id == userId {
            currentUser = users[idx]
            routeForUser(users[idx])
        }
        saveData()
    }

    func postMessage(text: String, isAnnouncement: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let actor = currentUser else { return }
        let msg = TeamMessage(
            id: UUID(),
            teamId: actor.teamId,
            senderId: actor.id,
            senderName: actor.displayName,
            senderRole: actor.role,
            senderVerified: actor.isVerified,
            senderRank: actor.customRank,
            isAnnouncement: isAnnouncement,
            text: trimmed,
            createdAt: Date()
        )
        messages.append(msg)
        saveData()
    }

    private func routeForUser(_ user: AppUser) {
        switch user.status {
        case .banned:
            route = .banned
        case .pending:
            route = .lobby
        case .approved:
            route = .lobby
        }
    }

    private func applyMockState(_ dto: MockStateDTO) {
        if !dto.teams.isEmpty {
            teams = dto.teams.map {
                Team(id: $0.id, name: $0.name, bio: $0.bio, inviteCode: $0.invite_code, avatarData: nil)
            }
        }
    }

    private func loadSeedData() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data) {
            isDarkMode = snap.isDarkMode
            notificationsEnabled = snap.notificationsEnabled
            language = snap.language
            teams = snap.teams
            users = snap.users
            messages = snap.messages
            currentUser = snap.currentUser
            return
        }

        teams = [
            Team(id: 1, name: "Vedad Alpha", bio: "تیم اصلی عملیات و هماهنگی Vedad.", inviteCode: "VEDAD1", avatarData: nil),
            Team(id: 2, name: "Vedad Ghost", bio: "واحد ویژه و تحلیل داده‌ها.", inviteCode: "VEDAD2", avatarData: nil),
            Team(id: 3, name: "Vedad Core", bio: "بخش فنی و زیرساخت.", inviteCode: "VEDAD3", avatarData: nil)
        ]

        let owner = AppUser(
            id: UUID(),
            username: "owner",
            password: "123",
            displayName: "Vedad Owner",
            bio: "مالک اصلی مجموعه Vedad",
            avatarData: nil,
            accentHex: "FF2A4B",
            isVerified: true,
            verificationRequested: false,
            role: .owner,
            status: .approved,
            customRank: "Founder",
            teamId: 1,
            lastSeen: Date()
        )
        users = [owner]
    }

    private func saveData() {
        let snap = Snapshot(
            isDarkMode: isDarkMode,
            notificationsEnabled: notificationsEnabled,
            language: language,
            teams: teams,
            users: users,
            messages: messages,
            currentUser: currentUser
        )
        if let data = try? JSONEncoder().encode(snap) {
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

    private struct MockStateDTO: Decodable {
        let teams: [MockTeamDTO]
    }

    private struct MockTeamDTO: Decodable {
        let id: Int
        let name: String
        let bio: String
        let invite_code: String
    }
}
