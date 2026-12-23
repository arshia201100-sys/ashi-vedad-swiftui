import Foundation
import SwiftUI

enum AppRoute: String, Codable {
    case splash
    case auth
    case lobby
    case main
    case banned
}

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case fa
    case en

    var id: String { rawValue }
    var title: String { self == .fa ? "فارسی" : "English" }
}

enum UserRole: String, Codable, CaseIterable {
    case owner
    case admin
    case member
}

enum UserStatus: String, Codable, CaseIterable {
    case pending
    case approved
    case banned
}

struct Team: Identifiable, Codable, Equatable {
    let id: Int
    var name: String
    var bio: String
    var inviteCode: String
    var avatarData: Data?
}

struct AppUser: Identifiable, Codable, Equatable {
    let id: UUID
    var username: String
    var password: String
    var displayName: String
    var bio: String
    var avatarData: Data?
    var accentHex: String
    var isVerified: Bool
    var verificationRequested: Bool
    var role: UserRole
    var status: UserStatus
    var customRank: String
    var teamId: Int
    var lastSeen: Date
}

struct TeamMessage: Identifiable, Codable, Equatable {
    let id: UUID
    let teamId: Int
    let senderId: UUID
    let senderName: String
    let senderRole: UserRole
    let senderVerified: Bool
    let senderRank: String
    let isAnnouncement: Bool
    let text: String
    let createdAt: Date
}

struct L10n {
    let lang: AppLanguage
    private var isFA: Bool { lang == .fa }

    var appName: String { "Vedad" }
    var login: String { isFA ? "ورود" : "Login" }
    var joinRequest: String { isFA ? "درخواست عضویت" : "Join Request" }
    var username: String { isFA ? "نام کاربری" : "Username" }
    var password: String { isFA ? "رمز عبور" : "Password" }
    var displayName: String { isFA ? "نام نمایشی" : "Display Name" }
    var bio: String { isFA ? "بیو" : "Bio" }
    var inviteCode: String { isFA ? "کد دعوت تیم" : "Invite Code" }
    var submitRequest: String { isFA ? "ارسال درخواست به ادمین" : "Send Join Request" }
    var quickOwnerLogin: String { isFA ? "ورود سریع Owner" : "Quick Owner Login" }

    var lobbyTitle: String { isFA ? "در انتظار تایید ادمین" : "Waiting for Admin Approval" }
    var lobbyDesc: String {
        isFA
            ? "درخواست عضویت شما ثبت شد. تا زمان تایید توسط ادمین یا اونر، دسترسی به چت تیمی بسته است."
            : "Your request is pending review by an admin or owner."
    }

    var chatTab: String { isFA ? "چت تیم" : "Chat" }
    var membersTab: String { isFA ? "اعضا" : "Members" }
    var profileTab: String { isFA ? "پروفایل" : "Profile" }
    var adminTab: String { isFA ? "مدیریت" : "Admin" }

    var teamName: String { isFA ? "نام تیم" : "Team Name" }
    var teamBio: String { isFA ? "توضیحات تیم" : "Team Bio" }
    var pickTeamPhoto: String { isFA ? "انتخاب عکس تیم" : "Set Team Photo" }
    var saveTeam: String { isFA ? "ذخیره اطلاعات تیم" : "Save Team" }

    var pickAvatar: String { isFA ? "تغییر عکس پروفایل" : "Change Avatar" }
    var saveProfile: String { isFA ? "ذخیره پروفایل" : "Save Profile" }
    var requestBlueTick: String { isFA ? "درخواست تیک آبی" : "Request Verified Badge" }
    var blueTickRequested: String { isFA ? "درخواست تیک آبی ارسال شد" : "Verification Requested" }
    var verifiedBadge: String { isFA ? "تایید شده" : "Verified" }

    var pendingRequests: String { isFA ? "درخواست‌های در انتظار تایید" : "Pending Requests" }
    var verificationRequests: String { isFA ? "درخواست‌های تیک آبی" : "Verification Requests" }
    var approve: String { isFA ? "تایید" : "Approve" }
    var reject: String { isFA ? "رد" : "Reject" }
    var promoteAdmin: String { isFA ? "ارتقا به ادمین" : "Promote Admin" }
    var demoteAdmin: String { isFA ? "عزل ادمین" : "Demote Admin" }
    var setRank: String { isFA ? "ثبت رنک" : "Save Rank" }
    var rankPlaceholder: String { isFA ? "رنک دلخواه (مثلاً Sniper)" : "Custom rank" }
    var ban: String { isFA ? "بن" : "Ban" }
    var unban: String { isFA ? "رفع بن" : "Unban" }

    var announcement: String { isFA ? "اطلاعیه" : "Notice" }
    var sendAsAnnouncement: String { isFA ? "ارسال به عنوان اطلاعیه" : "Post as announcement" }
    var messagePlaceholder: String { isFA ? "پیام..." : "Message..." }
    var send: String { isFA ? "ارسال" : "Send" }
    var logout: String { isFA ? "خروج از حساب" : "Log Out" }
    var darkMode: String { isFA ? "حالت تیره" : "Dark Mode" }
    var bannedTitle: String { isFA ? "حساب شما مسدود شد" : "Account Banned" }
    var bannedDesc: String { isFA ? "دسترسی شما توسط مدیریت محدود شده است." : "Access restricted by management." }
}

@MainActor
final class AppStore: ObservableObject {
    @Published var route: AppRoute = .splash
    @Published var language: AppLanguage = .fa
    @Published var isDarkMode: Bool = true
    @Published var vpsBaseURL: String = "http://65.109.195.140"

    @Published var teams: [Team] = []
    @Published var users: [AppUser] = []
    @Published var messages: [TeamMessage] = []
    @Published var currentUser: AppUser?
    @Published var alertMessage: String?
    @Published var isAuthenticating: Bool = false

    private let storageKey = "vedad_tg_store_v1"
    var l10n: L10n { L10n(lang: language) }

    var currentTeam: Team? {
        guard let teamId = currentUser?.teamId else { return teams.first }
        return teams.first(where: { $0.id == teamId }) ?? teams.first
    }

    var isOwner: Bool { currentUser?.role == .owner }
    var isAdminOrOwner: Bool {
        guard let role = currentUser?.role else { return false }
        return role == .owner || role == .admin
    }

    var pendingUsers: [AppUser] {
        users.filter { $0.status == .pending }
    }

    var verificationQueue: [AppUser] {
        users.filter { $0.verificationRequested && !$0.isVerified }
    }

    init() {
        loadOrSeed()
    }

    func setLanguage(_ lang: AppLanguage) {
        language = lang
        save()
    }

    func finishSplash() {
        if let user = currentUser {
            routeForUser(user)
        } else {
            route = .auth
        }
    }

    func login(username: String, password: String) {
        let clean = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !clean.isEmpty else {
            alertMessage = language == .fa ? "نام کاربری را وارد کن." : "Enter a username."
            return
        }

        isAuthenticating = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)

            if let existing = users.first(where: { $0.username.lowercased() == clean }) {
                if !existing.password.isEmpty && !password.isEmpty && existing.password != password && existing.role != .owner {
                    isAuthenticating = false
                    alertMessage = language == .fa ? "رمز عبور اشتباه است." : "Incorrect password."
                    return
                }
                currentUser = existing
                routeForUser(existing)
                isAuthenticating = false
                save()
                return
            }

            if clean == "owner" {
                let owner = AppUser(
                    id: UUID(),
                    username: "owner",
                    password: password.isEmpty ? "123" : password,
                    displayName: "Vedad Owner",
                    bio: "Founder & Owner",
                    avatarData: nil,
                    accentHex: "2AABEE",
                    isVerified: true,
                    verificationRequested: false,
                    role: .owner,
                    status: .approved,
                    customRank: "Owner",
                    teamId: 1,
                    lastSeen: Date()
                )
                users.append(owner)
                currentUser = owner
                route = .main
                isAuthenticating = false
                save()
                return
            }

            isAuthenticating = false
            alertMessage = language == .fa
                ? "حسابی با این یوزرنیم پیدا نشد. از تب «درخواست عضویت» کد تیم بده تا ادمین تایید کنه."
                : "Account not found. Use Join Request with a team invite code."
        }
    }

    func submitJoinRequest(inviteCode: String, displayName: String, username: String, password: String, bio: String) {
        let cleanUser = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let code = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard !cleanUser.isEmpty, !code.isEmpty else {
            alertMessage = language == .fa ? "نام کاربری و کد دعوت تیم الزامی است." : "Username and invite code are required."
            return
        }

        guard let targetTeam = teams.first(where: { $0.inviteCode.uppercased() == code }) else {
            alertMessage = language == .fa ? "کد دعوت تیم معتبر نیست (مثلاً VEDAD1)." : "Invalid invite code."
            return
        }

        if users.contains(where: { $0.username.lowercased() == cleanUser }) {
            alertMessage = language == .fa ? "این نام کاربری قبلاً ثبت شده." : "Username already exists."
            return
        }

        isAuthenticating = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)

            let user = AppUser(
                id: UUID(),
                username: cleanUser,
                password: password,
                displayName: displayName.trimmingCharacters(in: .whitespaces).isEmpty ? cleanUser : displayName,
                bio: bio,
                avatarData: nil,
                accentHex: "2AABEE",
                isVerified: false,
                verificationRequested: false,
                role: .member,
                status: .pending,
                customRank: "Member",
                teamId: targetTeam.id,
                lastSeen: Date()
            )
            users.append(user)
            currentUser = user
            route = .lobby
            isAuthenticating = false
            save()
        }
    }

    func logout() {
        currentUser = nil
        route = .auth
        save()
    }

    func updateMyProfile(displayName: String, bio: String, accentHex: String, avatarData: Data?) {
        guard var me = currentUser, let idx = users.firstIndex(where: { $0.id == me.id }) else { return }
        me.displayName = displayName.trimmingCharacters(in: .whitespaces).isEmpty ? me.displayName : displayName
        me.bio = bio
        me.accentHex = accentHex
        if let avatarData { me.avatarData = avatarData }
        users[idx] = me
        currentUser = me
        save()
    }

    func requestBlueTick() {
        guard var me = currentUser, let idx = users.firstIndex(where: { $0.id == me.id }) else { return }
        guard !me.isVerified else { return }
        me.verificationRequested = true
        users[idx] = me
        currentUser = me
        save()
    }

    func updateTeam(teamId: Int, name: String, bio: String, inviteCode: String, avatarData: Data?) {
        guard isAdminOrOwner, let idx = teams.firstIndex(where: { $0.id == teamId }) else { return }
        teams[idx].name = name.trimmingCharacters(in: .whitespaces).isEmpty ? teams[idx].name : name
        teams[idx].bio = bio
        teams[idx].inviteCode = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let avatarData { teams[idx].avatarData = avatarData }
        save()
    }

    func approveUser(_ userId: UUID) {
        guard isAdminOrOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].status = .approved
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func rejectUser(_ userId: UUID) {
        guard isAdminOrOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].status = .banned
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func setBan(_ userId: UUID, banned: Bool) {
        guard isAdminOrOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        guard users[idx].role != .owner else { return }
        users[idx].status = banned ? .banned : .approved
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func setAdminRole(_ userId: UUID, makeAdmin: Bool) {
        guard isOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        guard users[idx].role != .owner else { return }
        users[idx].role = makeAdmin ? .admin : .member
        if makeAdmin {
            users[idx].status = .approved
            users[idx].isVerified = true
        }
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func setBlueTick(_ userId: UUID, verified: Bool) {
        guard isAdminOrOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        users[idx].isVerified = verified
        users[idx].verificationRequested = false
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func setCustomRank(_ userId: UUID, rank: String) {
        guard isAdminOrOwner, let idx = users.firstIndex(where: { $0.id == userId }) else { return }
        let clean = rank.trimmingCharacters(in: .whitespacesAndNewlines)
        users[idx].customRank = clean.isEmpty ? "Member" : clean
        syncCurrentIfNeeded(users[idx])
        save()
    }

    func sendMessage(text: String, isAnnouncement: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let me = currentUser, me.status == .approved else { return }
        let msg = TeamMessage(
            id: UUID(),
            teamId: me.teamId,
            senderId: me.id,
            senderName: me.displayName,
            senderRole: me.role,
            senderVerified: me.isVerified,
            senderRank: me.customRank,
            isAnnouncement: isAnnouncement && isAdminOrOwner,
            text: trimmed,
            createdAt: Date()
        )
        messages.append(msg)
        save()
    }

    private func syncCurrentIfNeeded(_ updated: AppUser) {
        if currentUser?.id == updated.id {
            currentUser = updated
            routeForUser(updated)
        }
    }

    private func routeForUser(_ user: AppUser) {
        switch user.status {
        case .banned: route = .banned
        case .pending: route = .lobby
        case .approved: route = .main
        }
    }

    private func loadOrSeed() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data) {
            language = snap.language
            isDarkMode = snap.isDarkMode
            teams = snap.teams
            users = snap.users
            messages = snap.messages
            currentUser = snap.currentUser
            return
        }

        teams = [
            Team(id: 1, name: "Vedad Telegram HQ", bio: "کانال و چت رسمی تیم Vedad", inviteCode: "VEDAD1", avatarData: nil),
            Team(id: 2, name: "Vedad Recon", bio: "واحد عملیات و هماهنگی", inviteCode: "VEDAD2", avatarData: nil)
        ]

        let owner = AppUser(
            id: UUID(),
            username: "owner",
            password: "123",
            displayName: "Vedad Owner",
            bio: "مالک اصلی مجموعه",
            avatarData: nil,
            accentHex: "2AABEE",
            isVerified: true,
            verificationRequested: false,
            role: .owner,
            status: .approved,
            customRank: "Founder",
            teamId: 1,
            lastSeen: Date()
        )
        users = [owner]
        messages = [
            TeamMessage(
                id: UUID(),
                teamId: 1,
                senderId: owner.id,
                senderName: owner.displayName,
                senderRole: .owner,
                senderVerified: true,
                senderRank: "Founder",
                isAnnouncement: true,
                text: "خوش اومدید به فضای تیمی Vedad. درخواست‌های عضویت و تیک آبی در پنل مدیریت بررسی می‌شن.",
                createdAt: Date()
            )
        ]
    }

    private func save() {
        let snap = Snapshot(
            language: language,
            isDarkMode: isDarkMode,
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
        let language: AppLanguage
        let isDarkMode: Bool
        let teams: [Team]
        let users: [AppUser]
        let messages: [TeamMessage]
        let currentUser: AppUser?
    }
}
