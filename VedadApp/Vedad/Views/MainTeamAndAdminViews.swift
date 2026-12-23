import SwiftUI
import PhotosUI

struct MainTabShellView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        let l10n = store.l10n

        TabView {
            TeamHomeView()
                .tabItem { Label(l10n.tabTeam, systemImage: "shield.lefthanded.filled") }

            MembersView()
                .tabItem { Label(l10n.tabMembers, systemImage: "person.3.fill") }

            ProfileSettingsView()
                .tabItem { Label(l10n.tabProfile, systemImage: "person.crop.circle") }

            if store.canManageTeamsAndUsers {
                AdminPanelView()
                    .tabItem { Label(l10n.tabAdmin, systemImage: "slider.horizontal.3") }
            }
        }
        .tint(store.currentUser?.accentColor ?? .red)
    }
}

struct TeamHomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showTeamBio = false
    @State private var draftMessage = ""
    @State private var isAnnouncement = false

    var teamMessages: [TeamMessage] {
        guard let team = store.currentTeam else { return [] }
        return store.messages.filter { $0.teamId == team.id }
    }

    var body: some View {
        let l10n = store.l10n

        NavigationStack {
            VStack(spacing: 12) {
                if let team = store.currentTeam {
                    Button {
                        showTeamBio = true
                    } label: {
                        HStack(spacing: 12) {
                            AvatarView(data: team.avatarData, title: team.name, size: 52, accent: store.currentUser?.accentColor ?? .red)
                            VStack(alignment: .leading) {
                                Text(team.name).font(.headline)
                                Text(l10n.approvedMembersCount(store.users.filter { $0.teamId == team.id && $0.status == .approved }.count))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "info.circle")
                        }
                        .padding()
                        .glassSurface(accent: store.currentUser?.accentColor ?? .red)
                    }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $showTeamBio) {
                        VStack(spacing: 14) {
                            Text(team.name).font(.title2.bold())
                            Text(team.bio).multilineTextAlignment(.center)
                        }
                        .padding()
                        .presentationDetents([.medium])
                    }
                }

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(teamMessages) { msg in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Text(msg.senderName).font(.subheadline.bold())
                                    if msg.senderVerified { VerifiedBadge() }
                                    if !msg.senderRank.isEmpty {
                                        Text(msg.senderRank)
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.22), in: Capsule())
                                    }
                                    if msg.isAnnouncement {
                                        Text(l10n.announcement)
                                            .font(.caption2.bold())
                                            .foregroundStyle(.yellow)
                                    }
                                }
                                Text(msg.text)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .glassSurface(radius: 16, accent: msg.isAnnouncement ? .yellow : .red)
                        }
                    }
                }

                if store.canManageTeamsAndUsers {
                    HStack(spacing: 8) {
                        Toggle(isOn: $isAnnouncement) {
                            Text(l10n.announcement).font(.caption)
                        }
                        .toggleStyle(.button)
                        .tint(.yellow)

                        TextField(l10n.messagePlaceholder, text: $draftMessage)
                            .padding(10)
                            .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))

                        Button {
                            store.postMessage(text: draftMessage, isAnnouncement: isAnnouncement)
                            draftMessage = ""
                        } label: {
                            Image(systemName: "paperplane.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(store.currentUser?.accentColor ?? .red)
                    }
                }
            }
            .padding()
            .navigationTitle(l10n.teamEnvironment)
        }
    }
}

struct MembersView: View {
    @EnvironmentObject private var store: AppStore

    var teamMembers: [AppUser] {
        guard let team = store.currentTeam else { return [] }
        return store.users.filter { $0.teamId == team.id && $0.status == .approved }
    }

    var body: some View {
        let l10n = store.l10n

        NavigationStack {
            List(teamMembers) { member in
                HStack(spacing: 12) {
                    AvatarView(data: member.avatarData, title: member.displayName, size: 44, accent: member.accentColor)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(member.displayName).font(.headline)
                            if member.effectiveVerified { VerifiedBadge() }
                            if !member.customRank.isEmpty {
                                Text(member.customRank)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(member.accentColor.opacity(0.2), in: Capsule())
                            }
                        }
                        Text("@\(member.username) • \(member.bio)")
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer()
                    Text(member.lastSeen, style: .time)
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle(l10n.membersTitle(teamMembers.count))
        }
    }
}

struct ProfileSettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var displayName = ""
    @State private var username = ""
    @State private var bio = ""
    @State private var password = ""
    @State private var accentColor: Color = .red
    @State private var pickerItem: PhotosPickerItem?
    @State private var avatarData: Data?

    var body: some View {
        let l10n = store.l10n

        NavigationStack {
            Form {
                Section(l10n.sectionProfile) {
                    HStack {
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            AvatarView(data: avatarData, title: displayName.isEmpty ? "U" : displayName, size: 64, accent: accentColor)
                        }
                        VStack(alignment: .leading) {
                            TextField(l10n.nameField, text: $displayName)
                            TextField(l10n.username, text: $username)
                            TextField(l10n.bioField, text: $bio)
                        }
                    }
                    SecureField(l10n.newPasswordOptional, text: $password)
                    ColorPicker(l10n.profileAccent, selection: $accentColor)
                }

                Section(l10n.sectionPrefs) {
                    Toggle(l10n.darkMode, isOn: $store.isDarkMode)
                    Toggle(l10n.notifications, isOn: $store.notificationsEnabled)
                    Picker(l10n.language, selection: Binding(
                        get: { store.language },
                        set: { store.setLanguage($0) }
                    )) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                }

                Section(l10n.sectionVerified) {
                    if store.currentUser?.effectiveVerified == true {
                        Label(l10n.alreadyVerified, systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.blue)
                    } else if store.currentUser?.verificationRequested == true {
                        Text(l10n.verifySent)
                    } else {
                        Button(l10n.requestVerify) {
                            store.requestVerification()
                        }
                    }
                }

                Section {
                    Button(l10n.saveChanges) {
                        store.updateProfile(
                            displayName: displayName,
                            username: username,
                            bio: bio,
                            password: password,
                            accentColor: accentColor,
                            avatarData: avatarData
                        )
                    }
                    Button(l10n.logoutShort, role: .destructive) {
                        store.logout()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle(l10n.profileTitle)
            .onAppear {
                if let u = store.currentUser {
                    displayName = u.displayName
                    username = u.username
                    bio = u.bio
                    accentColor = u.accentColor
                    avatarData = u.avatarData
                }
            }
            .onChange(of: pickerItem) { _, item in
                Task { avatarData = try? await item?.loadTransferable(type: Data.self) }
            }
        }
    }
}

struct AdminPanelView: View {
    @EnvironmentObject private var store: AppStore
    @State private var rankDrafts: [UUID: String] = [:]

    var body: some View {
        let l10n = store.l10n

        NavigationStack {
            List {
                Section(l10n.sectionTeams) {
                    ForEach($store.teams) { $team in
                        VStack(alignment: .leading, spacing: 6) {
                            TextField(l10n.teamName, text: $team.name)
                            TextField(l10n.teamBio, text: $team.bio)
                            TextField(l10n.inviteCodeField, text: $team.inviteCode)
                                .textInputAutocapitalization(.characters)
                            Button(l10n.saveTeam) {
                                store.updateTeam(id: team.id, name: team.name, bio: team.bio, inviteCode: team.inviteCode, avatarData: team.avatarData)
                            }
                            .font(.caption)
                        }
                    }
                }

                Section(l10n.sectionUsers) {
                    ForEach(store.users) { user in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(user.displayName).bold()
                                if user.effectiveVerified { VerifiedBadge() }
                                Spacer()
                                Text(l10n.roleTitle(user.role)).font(.caption).foregroundStyle(.secondary)
                            }

                            if user.status == .pending {
                                Button(l10n.approveMember) { store.approveUser(user.id) }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.green)
                            }

                            if user.verificationRequested {
                                Button(l10n.approveVerify) { store.approveVerification(user.id, approve: true) }
                                    .tint(.blue)
                            }

                            HStack {
                                TextField(l10n.customRankPlaceholder, text: Binding(
                                    get: { rankDrafts[user.id] ?? user.customRank },
                                    set: { rankDrafts[user.id] = $0 }
                                ))
                                Button(l10n.setRank) {
                                    store.setCustomRank(userId: user.id, rank: rankDrafts[user.id] ?? "")
                                }
                            }

                            HStack {
                                if user.status == .banned {
                                    Button(l10n.unban) { store.setBan(userId: user.id, banned: false) }
                                        .tint(.green)
                                } else if user.role != .owner {
                                    Button(l10n.ban, role: .destructive) { store.setBan(userId: user.id, banned: true) }
                                }

                                if store.isOwner && user.role != .owner {
                                    if user.role == .admin {
                                        Button(l10n.demoteAdmin) { store.demoteAdmin(userId: user.id) }
                                    } else {
                                        Button(l10n.promoteAdmin) { store.promoteToAdmin(userId: user.id) }
                                    }
                                }
                            }
                            .font(.caption)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle(l10n.adminTitle)
        }
    }
}
