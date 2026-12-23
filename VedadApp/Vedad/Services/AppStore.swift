import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var route: AppRoute = .splash
    @Published var isDarkMode: Bool = true
    @Published var notificationsEnabled: Bool = true
    @Published var language: AppLanguage = .fa
    @Published var vpsBaseURL: String = "https://api.vedad.local"

    @Published var teams: [Team] = []
    @Published var users: [AppUser] = []
    @Published var messages: [TeamMessage] = []
    @Published var currentUser: AppUser?

    @Published var alertMessage: String?

    private let storageKey = "vedad_store_v2"

    var l10n: L10n { L10n(lang: language) }

    init() {
        loadSeedOrSavedData()
    }

    var currentTeam: Team? {
        guard let teamId = currentUser?.teamId else { return teams.first }
        return teams.first(where: { $0.id == teamId }) ?? teams.first
    }

    var canManageTeamsAndUsers: Bool {
        guard let role = currentUser?.role else { return false }
        return role == .owner || role == .admin
    }

    var isOwner: Bool {
        currentUser?.role == .owner
    }

    func setLanguage(_ newLang: AppLanguage) {
        language = newLang
        saveData()
    }

    func finishSplash() {
        if let user = currentUser {
            routeForUser(user)
        } else {
            route = .auth
        }
    }

    private func routeForUser(_ user: AppUser) {
        switch user.status {
        case .banned:
            route = .banned
        case .pending:
            route = .lobby
        case .approved:
            route = .teamHome
        }
    }

    func teamForInviteCode(_ code: String) -> Team? {
        let normalized = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return teams.first(where: { $0.inviteCode.uppercased() == normalized })
    }

    func loginWithCredentials(username: String, password: String) -> Bool {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let idx = users.firstIndex(where: { $0.username.lowercased() == cleanUser && $0.password == password }) else {
            alertMessage = l10n.badCredentials
            return false
        }
        users[idx].lastSeen = Date()
        currentUser = users[idx]
        saveData()
        routeForUser(users[idx])
        return true
    }

    func submitJoinRequest(inviteCode: String, displayName: String, username: String, password: String, bio: String, avatarData: Data?) -> Bool {
        guard let team = teamForInviteCode(inviteCode) else {
            alertMessage = l10n.invalidCode
            return false
        }
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanUser.isEmpty, !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertMessage = l10n.requiredFields
            return false
        }
        if users.contains(where: { $0.username.lowercased() == cleanUser }) {
            alertMessage = l10n.usernameTaken
            return false
        }

        let newUser = AppUser(
            id: UUID(),
            username: cleanUser,
            password: password.isEmpty ? "123456" : password,
            displayName: displayName,
            bio: bio,
            avatarData: avatarData,
            accentHex: "FF2A4B",
            isVerified: false,
            verificationRequested: false,
            role: .member,
            status: .pending,
            customRank: "New",
            teamId: team.id,
            lastSeen: Date()
        )
        users.append(newUser)
        currentUser = newUser
        saveData()
        route = .lobby
        Task { await syncEventToVPS(endpoint: "/api/requests", payload: ["username": cleanUser, "team_id": "\(team.id)"]) }
        return true
    }

    func logout() {
        currentUser = nil
        saveData()
        route = .auth
    }

    func updateTeam(id: Int, name: String, bio: String, inviteCode: String, avatarData: Data?) {
        guard canManageTeamsAndUsers, let idx = teams.firstIndex(where: { $0.id == id }) else { return }
        teams[idx].name = name
        teams[idx].bio = bio
        teams[idx].inviteCode = inviteCode.uppercased()
        if let avatarData { teams[idx].avatarData = avatarData }
        saveData()
    }

    func approveUser(_ userId: UUID) {
        guard canManageTeamsAndUsers, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].status = .approved
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func setBan(userId: UUID, banned: Bool) {
        guard canManageTeamsAndUsers, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        if users[idx].role == .owner { return }
        users[idx].status = banned ? .banned : .approved
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func setCustomRank(userId: UUID, rank: String) {
        guard canManageTeamsAndUsers, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].customRank = rank.trimmingCharacters(in: .whitespacesAndNewlines)
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func promoteToAdmin(userId: UUID) {
        guard isOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].role = .admin
        users[idx].isVerified = true
        users[idx].status = .approved
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func demoteAdmin(userId: UUID) {
        guard isOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        if users[idx].role == .owner { return }
        users[idx].role = .member
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func approveVerification(userId: UUID, approve: Bool) {
        guard canManageTeamsAndUsers, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].isVerified = approve
        users[idx].verificationRequested = false
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func requestVerification() {
        guard let current = currentUser, let idx = users.firstIndex(where: { $0.id == current.id }) else { return }
        users[idx].verificationRequested = true
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func updateProfile(displayName: String, username: String, bio: String, password: String, accentColor: Color, avatarData: Data?) {
        guard let current = currentUser, let idx = users.firstIndex(where: { $0.id == current.id }) else { return }
        users[idx].displayName = displayName
        users[idx].username = username.lowercased()
        users[idx].bio = bio
        if !password.isEmpty { users[idx].password = password }
        users[idx].accentHex = accentColor.toHex()
        if let avatarData { users[idx].avatarData = avatarData }
        users[idx].lastSeen = Date()
        refreshCurrentUserIfNeeded(users[idx])
        saveData()
    }

    func postMessage(text: String, isAnnouncement: Bool) {
        guard canManageTeamsAndUsers, let user = currentUser, let team = currentTeam else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let msg = TeamMessage(
            id: UUID(),
            teamId: team.id,
            senderId: user.id,
            senderName: user.displayName,
            senderRole: user.role,
            senderVerified: user.effectiveVerified,
            senderRank: user.customRank,
            isAnnouncement: isAnnouncement,
            text: trimmed,
            createdAt: Date()
        )
        messages.append(msg)
        saveData()
    }

    private func refreshCurrentUserIfNeeded(_ updated: AppUser) {
        if currentUser?.id == updated.id {
            currentUser = updated
            routeForUser(updated)
        }
    }

    private func syncEventToVPS(endpoint: String, payload: [String: String]) async {
        guard let url = URL(string: vpsBaseURL + endpoint) else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 3
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONEncoder().encode(payload)
        _ = try? await URLSession.shared.data(for: req)
    }

    private struct Snapshot: Codable {
        var teams: [Team]
        var users: [AppUser]
        var messages: [TeamMessage]
        var currentUserId: UUID?
        var isDarkMode: Bool
        var notificationsEnabled: Bool
        var language: AppLanguage
        var vpsBaseURL: String
    }

    private func saveData() {
        let snap = Snapshot(
            teams: teams,
            users: users,
            messages: messages,
            currentUserId: currentUser?.id,
            isDarkMode: isDarkMode,
            notificationsEnabled: notificationsEnabled,
            language: language,
            vpsBaseURL: vpsBaseURL
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadSeedOrSavedData() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data),
           !snap.teams.isEmpty {
            teams = snap.teams
            users = snap.users
            messages = snap.messages
            isDarkMode = snap.isDarkMode
            notificationsEnabled = snap.notificationsEnabled
            language = snap.language
            vpsBaseURL = snap.vpsBaseURL
            currentUser = users.first(where: { $0.id == snap.currentUserId })
            return
        }

        teams = [
            Team(id: 1, name: "Vedad Alpha", bio: "تیم اصلی عملیات و هماهنگی Vedad.", inviteCode: "VEDAD1", avatarData: nil),
            Team(id: 2, name: "Vedad Ghost", bio: "واحد ویژه و تحلیل داده‌ها.", inviteCode: "VEDAD2", avatarData: nil),
            Team(id: 3, name: "Vedad Core", bio: "بخش فنی و زیرساخت.", inviteCode: "VEDAD3", avatarData: nil)
        ]

        let ownerId = UUID()
        users = [
            AppUser(
                id: ownerId,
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
        ]

        messages = [
            TeamMessage(
                id: UUID(),
                teamId: 1,
                senderId: ownerId,
                senderName: "Vedad Owner",
                senderRole: .owner,
                senderVerified: true,
                senderRank: "Founder",
                isAnnouncement: true,
                text: "به محیط رسمی تیم Vedad خوش آمدید. اطلاعیه‌ها و دستورات فقط در این بخش منتشر می‌شوند.",
                createdAt: Date()
            )
        ]
    }
}
