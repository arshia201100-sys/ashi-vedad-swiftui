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
                    .tabItem { Label(l10n.adminTab, systemImage: "shield.checkered") }
                    .badge(store.pendingUsers.count + store.verificationQueue.count)
            }
        }
    }
}

private struct TelegramTeamChatView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var voiceManager = VoiceRecorderManager()

    @State private var draft = ""
    @State private var asAnnouncement = false
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var newChannelName = ""

    private var l10n: L10n { store.l10n }

    private var channelMessages: [TeamMessage] {
        guard let team = store.currentTeam, let ch = store.activeChannel else { return [] }
        return store.messages.filter { $0.teamId == team.id && $0.channelId == ch.id }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let team = store.currentTeam {
                    channelSwitcherBar(team: team)
                }

                if store.activeChannel?.isLockedForMembers == true {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.fill")
                        Text(l10n.channelLockedBanner)
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.orange.opacity(0.18))
                }

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(channelMessages) { msg in
                            messageRow(msg)
                        }
                    }
                    .padding()
                }

                composerBar
            }
            .navigationTitle(store.currentTeam?.name ?? l10n.chatTab)
            .toolbar {
                if store.isAdminOrOwner {
                    if let team = store.currentTeam, let ch = store.activeChannel {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                store.toggleChannelLock(teamId: team.id, channelId: ch.id)
                            } label: {
                                Image(systemName: ch.isLockedForMembers ? "lock.open.fill" : "lock.fill")
                            }
                        }
                    }
                }
            }
            .onChange(of: pickedPhoto) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self) {
                        store.sendImageMessage(imageData: data, caption: draft, isAnnouncement: asAnnouncement)
                        draft = ""
                    }
                }
            }
        }
    }

    private func channelSwitcherBar(team: Team) -> some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(team.channels) { ch in
                        let selected = ch.id == store.activeChannel?.id
                        Button {
                            store.selectChannel(teamId: team.id, channelId: ch.id)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: ch.kind == .announcements ? "megaphone.fill" : "bubble.left.fill")
                                Text(ch.title)
                                if ch.isLockedForMembers {
                                    Image(systemName: "lock.fill").font(.caption2)
                                }
                            }
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                selected ? Color(red: 0.16, green: 0.67, blue: 0.93) : Color.secondary.opacity(0.18),
                                in: Capsule()
                            )
                            .foregroundStyle(selected ? .white : .primary)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }

            if store.isAdminOrOwner {
                HStack(spacing: 8) {
                    TextField(l10n.newChannelTitle, text: $newChannelName)
                        .textFieldStyle(.roundedBorder)
                    Button(l10n.addAnnouncementChannel) {
                        store.addAnnouncementChannel(teamId: team.id, title: newChannelName)
                        newChannelName = ""
                    }
                    .buttonStyle(.bordered)
                    .font(.caption)
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private func messageRow(_ msg: TeamMessage) -> some View {
        let sender = store.users.first(where: { $0.id == msg.senderId })
        let currentUserId = store.currentUser?.id
        let isMe = currentUserId == msg.senderId

        return HStack(alignment: .bottom, spacing: 8) {
            if !isMe {
                AvatarBubble(data: sender?.avatarData, title: msg.senderName, size: 34)
            } else {
                Spacer(minLength: 36)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Text(msg.senderName).font(.caption.bold())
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
                            .background(.orange.opacity(0.28), in: Capsule())
                    }
                }

                switch msg.kind {
                case .text:
                    Text(msg.text)
                case .image:
                    if let data = msg.imageData, let ui = UIImage(data: data) {
                        Image(uiImage: ui)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    if !msg.text.isEmpty { Text(msg.text) }
                case .voice:
                    Button {
                        voiceManager.togglePlay(messageId: msg.id, fileName: msg.voiceFileName)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: voiceManager.playingMessageId == msg.id ? "stop.circle.fill" : "play.circle.fill")
                                .font(.title3)
                            Text(String(format: "%.1fs", msg.voiceDuration))
                                .font(.caption.monospacedDigit())
                        }
                    }
                }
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
                Spacer(minLength: 36)
            }
        }
    }

    private var composerBar: some View {
        VStack(spacing: 6) {
            if store.isAdminOrOwner {
                if let team = store.currentTeam, let ch = store.activeChannel {
                    HStack {
                        Toggle(l10n.sendAsAnnouncement, isOn: $asAnnouncement)
                            .font(.caption)
                        Button(ch.isLockedForMembers ? l10n.unlockChannel : l10n.lockChannel) {
                            store.toggleChannelLock(teamId: team.id, channelId: ch.id)
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)
                    }
                }
            }

            if store.canCurrentUserPostInActiveChannel {
                HStack(spacing: 8) {
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        Image(systemName: "photo.fill")
                            .font(.title3)
                    }

                    Button {
                        voiceManager.toggleRecording { fileName, duration in
                            store.sendVoiceMessage(fileName: fileName, duration: duration, isAnnouncement: asAnnouncement)
                        }
                    } label: {
                        Image(systemName: voiceManager.isRecording ? "stop.circle.fill" : "mic.fill")
                            .font(.title3)
                            .foregroundStyle(voiceManager.isRecording ? .red : .primary)
                    }

                    TextField(l10n.messagePlaceholder, text: $draft)
                        .padding(10)
                        .background(Color.secondary.opacity(0.14), in: RoundedRectangle(cornerRadius: 18))

                    Button(l10n.send) {
                        store.sendTextMessage(text: draft, isAnnouncement: asAnnouncement)
                        draft = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
    }
}

private struct TeamMembersView: View {
    @EnvironmentObject private var store: AppStore
    private var l10n: L10n { store.l10n }

    private var approvedUsers: [AppUser] {
        store.users.filter { $0.status == .approved }
    }

    var body: some View {
        NavigationStack {
            List(approvedUsers) { user in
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
                        Button(l10n.requestBlueTick) { store.requestBlueTick() }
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
                    Button(l10n.logout, role: .destructive) { store.logout() }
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
                            store.updateTeam(teamId: team.id, name: teamName, bio: teamBio, inviteCode: teamCode, avatarData: teamPhotoData)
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
                                    Button(l10n.approve) { store.approveUser(user.id) }.buttonStyle(.borderedProminent)
                                    Button(l10n.reject, role: .destructive) { store.rejectUser(user.id) }.buttonStyle(.bordered)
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
                                Button(l10n.approve) { store.setBlueTick(user.id, verified: true) }.buttonStyle(.borderedProminent)
                                Button(l10n.reject, role: .destructive) { store.setBlueTick(user.id, verified: false) }.buttonStyle(.bordered)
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
