import SwiftUI
import PhotosUI

struct MainTabShellView: View {
    @EnvironmentObject private var store: AppStore
    private var l10n: L10n { store.l10n }

    var body: some View {
        TabView {
            TelegramTeamChatView()
                .tabItem { Label(l10n.chatTab, systemImage: "bubble.left.and.bubble.right.fill") }

            TeamMembersView()
                .tabItem { Label(l10n.membersTab, systemImage: "person.2.fill") }

            MyTelegramProfileView()
                .tabItem { Label(l10n.profileTab, systemImage: "person.crop.circle.fill") }

            if store.isAdminOrOwner {
                AdminPanelView()
                    .tabItem {
                        Label(l10n.adminTab, systemImage: "shield.checkered")
                    }
                    .badge(store.pendingUsers.count + store.verificationQueue.count)
            }
        }
    }
}

private struct TelegramTeamChatView: View {
    @EnvironmentObject private var store: AppStore
    @State private var draft = ""
    @State private var asAnnouncement = false

    private var l10n: L10n { store.l10n }
    private var teamMessages: [TeamMessage] {
        let tid = store.currentTeam?.id ?? 1
        return store.messages.filter { $0.teamId == tid }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(teamMessages) { msg in
                            let sender = store.users.first(where: { $0.id == msg.senderId })
                            let isMe = store.currentUser?.id == msg.senderId

                            HStack(alignment: .bottom, spacing: 8) {
                                if !isMe {
                                    AvatarBubble(data: sender?.avatarData, title: msg.senderName, size: 34)
                                } else {
                                    Spacer(minLength: 40)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 4) {
                                        Text(msg.senderName)
                                            .font(.caption.bold())
                                        if msg.senderVerified {
                                            Image(systemName: "checkmark.seal.fill")
                                                .font(.caption2)
                                                .foregroundStyle(Color(red: 0.16, green: 0.67, blue: 0.93))
                                        }
                                        Text(msg.senderRank)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.white.opacity(0.12), in: Capsule())
                                        if msg.isAnnouncement {
                                            Text(l10n.announcement)
                                                .font(.caption2.bold())
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(.orange.opacity(0.25), in: Capsule())
                                        }
                                    }

                                    Text(msg.text)
                                        .font(.body)
                                }
                                .padding(12)
                                .background(
                                    isMe
                                        ? Color(red: 0.16, green: 0.67, blue: 0.93).opacity(0.28)
                                        : Color.secondary.opacity(0.16),
                                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                                )

                                if isMe {
                                    AvatarBubble(data: sender?.avatarData, title: msg.senderName, size: 34)
                                } else {
                                    Spacer(minLength: 40)
                                }
                            }
                        }
                    }
                    .padding()
                }

                VStack(spacing: 6) {
                    if store.isAdminOrOwner {
                        Toggle(l10n.sendAsAnnouncement, isOn: $asAnnouncement)
                            .font(.caption)
                    }
                    HStack(spacing: 8) {
                        TextField(l10n.messagePlaceholder, text: $draft)
                            .padding(11)
                            .background(Color.secondary.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        Button(l10n.send) {
                            store.sendMessage(text: draft, isAnnouncement: asAnnouncement)
                            draft = ""
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(12)
                .background(.ultraThinMaterial)
            }
            .navigationTitle(store.currentTeam?.name ?? l10n.chatTab)
        }
    }
}

private struct TeamMembersView: View {
    @EnvironmentObject private var store: AppStore
    private var l10n: L10n { store.l10n }

    var body: some View {
        NavigationStack {
            List(store.users.filter { $0.status == .approved }) { user in
                HStack(spacing: 12) {
                    AvatarBubble(data: user.avatarData, title: user.displayName, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(user.displayName).font(.headline)
                            if user.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(Color(red: 0.16, green: 0.67, blue: 0.93))
                            }
                        }
                        Text("@\(user.username) • \(user.customRank)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(l10n.membersTab)
        }
    }
}

private struct MyTelegramProfileView: View {
    @EnvironmentObject private var store: AppStore
    @State private var displayName = ""
    @State private var bio = ""
    @State private var pickedItem: PhotosPickerItem?
    @State private var avatarData: Data?

    private var l10n: L10n { store.l10n }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        AvatarBubble(data: avatarData, title: displayName.isEmpty ? "V" : displayName, size: 66)
                        PhotosPicker(l10n.pickAvatar, selection: $pickedItem, matching: .images)
                    }
                }

                Section {
                    TextField(l10n.displayName, text: $displayName)
                    TextField(l10n.bio, text: $bio)
                }

                Section {
                    Button(l10n.saveProfile) {
                        store.updateMyProfile(
                            displayName: displayName,
                            bio: bio,
                            accentHex: store.currentUser?.accentHex ?? "2AABEE",
                            avatarData: avatarData
                        )
                    }

                    if store.currentUser?.isVerified == true {
                        Label(l10n.verifiedBadge, systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Color(red: 0.16, green: 0.67, blue: 0.93))
                    } else if store.currentUser?.verificationRequested == true {
                        Label(l10n.blueTickRequested, systemImage: "clock")
                            .foregroundStyle(.secondary)
                    } else {
                        Button(l10n.requestBlueTick) {
                            store.requestBlueTick()
                        }
                    }
                }

                Section {
                    Toggle(l10n.darkMode, isOn: $store.isDarkMode)
                    Picker("Language", selection: Binding(
                        get: { store.language },
                        set: { store.setLanguage($0) }
                    )) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                    Button(l10n.logout, role: .destructive) {
                        store.logout()
                    }
                }
            }
            .navigationTitle(l10n.profileTab)
            .onAppear {
                if let me = store.currentUser {
                    displayName = me.displayName
                    bio = me.bio
                    avatarData = me.avatarData
                }
            }
            .onChange(of: pickedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        avatarData = data
                    }
                }
            }
        }
    }
}

private struct AdminPanelView: View {
    @EnvironmentObject private var store: AppStore
    @State private var teamName = ""
    @State private var teamBio = ""
    @State private var teamCode = ""
    @State private var teamPhotoData: Data?
    @State private var teamPicker: PhotosPickerItem?
    @State private var rankDrafts: [UUID: String] = [:]

    private var l10n: L10n { store.l10n }

    var body: some View {
        NavigationStack {
            List {
                if let team = store.currentTeam {
                    Section(l10n.teamName) {
                        HStack(spacing: 12) {
                            AvatarBubble(data: teamPhotoData ?? team.avatarData, title: team.name, size: 54)
                            PhotosPicker(l10n.pickTeamPhoto, selection: $teamPicker, matching: .images)
                        }
                        TextField(l10n.teamName, text: $teamName)
                        TextField(l10n.teamBio, text: $teamBio)
                        TextField(l10n.inviteCode, text: $teamCode)
                        Button(l10n.saveTeam) {
                            store.updateTeam(
                                teamId: team.id,
                                name: teamName,
                                bio: teamBio,
                                inviteCode: teamCode,
                                avatarData: teamPhotoData
                            )
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                if !store.pendingUsers.isEmpty {
                    Section(l10n.pendingRequests) {
                        ForEach(store.pendingUsers) { user in
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(user.displayName) (@\(user.username))").font(.headline)
                                HStack {
                                    Button(l10n.approve) { store.approveUser(user.id) }
                                        .buttonStyle(.borderedProminent)
                                    Button(l10n.reject, role: .destructive) { store.rejectUser(user.id) }
                                        .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                }

                if !store.verificationQueue.isEmpty {
                    Section(l10n.verificationRequests) {
                        ForEach(store.verificationQueue) { user in
                            HStack {
                                Text("\(user.displayName) (@\(user.username))")
                                Spacer()
                                Button(l10n.approve) { store.setBlueTick(user.id, verified: true) }
                                    .buttonStyle(.borderedProminent)
                                Button(l10n.reject, role: .destructive) { store.setBlueTick(user.id, verified: false) }
                                    .buttonStyle(.bordered)
                            }
                        }
                    }
                }

                Section(l10n.membersTab) {
                    ForEach(store.users) { user in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                AvatarBubble(data: user.avatarData, title: user.displayName, size: 36)
                                VStack(alignment: .leading) {
                                    HStack(spacing: 4) {
                                        Text(user.displayName).bold()
                                        if user.isVerified {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundStyle(Color(red: 0.16, green: 0.67, blue: 0.93))
                                        }
                                    }
                                    Text("@\(user.username) • \(user.role.rawValue) • \(user.customRank)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            HStack {
                                TextField(l10n.rankPlaceholder, text: Binding(
                                    get: { rankDrafts[user.id] ?? user.customRank },
                                    set: { rankDrafts[user.id] = $0 }
                                ))
                                .textFieldStyle(.roundedBorder)
                                Button(l10n.setRank) {
                                    store.setCustomRank(user.id, rank: rankDrafts[user.id] ?? user.customRank)
                                }
                                .buttonStyle(.bordered)
                            }

                            HStack {
                                if store.isOwner && user.role != .owner {
                                    Button(user.role == .admin ? l10n.demoteAdmin : l10n.promoteAdmin) {
                                        store.setAdminRole(user.id, makeAdmin: user.role != .admin)
                                    }
                                    .buttonStyle(.bordered)
                                }

                                Button(user.isVerified ? "حذف تیک آبی" : "تیک آبی") {
                                    store.setBlueTick(user.id, verified: !user.isVerified)
                                }
                                .buttonStyle(.bordered)

                                if user.role != .owner {
                                    Button(user.status == .banned ? l10n.unban : l10n.ban, role: .destructive) {
                                        store.setBan(user.id, banned: user.status != .banned)
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle(l10n.adminTab)
            .onAppear {
                if let t = store.currentTeam {
                    teamName = t.name
                    teamBio = t.bio
                    teamCode = t.inviteCode
                    teamPhotoData = t.avatarData
                }
            }
            .onChange(of: teamPicker) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self) {
                        teamPhotoData = data
                    }
                }
            }
        }
    }
}

private struct AvatarBubble: View {
    let data: Data?
    let title: String
    let size: CGFloat

    var body: some View {
        Group {
            if let data, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color(red: 0.16, green: 0.67, blue: 0.93).opacity(0.28)
                    Text(String(title.prefix(1)).uppercased())
                        .font(.system(size: size * 0.42, weight: .bold))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
