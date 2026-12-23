import SwiftUI

struct MainTeamAndAdminViews: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: Int = 0

    private var l10n: L10n { store.l10n }

    private var teamUsers: [AppUser] {
        guard let team = store.currentTeam else { return [] }
        return store.users.filter { $0.teamId == team.id }
    }

    private var teamMessages: [TeamMessage] {
        guard let team = store.currentTeam else { return [] }
        return store.messages.filter { $0.teamId == team.id }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            teamHomeTab
                .tabItem {
                    Label(l10n.teamTab, systemImage: "shield.lefthanded.filled")
                }
                .tag(0)

            membersTab
                .tabItem {
                    Label(l10n.membersTab, systemImage: "person.3.fill")
                }
                .tag(1)

            settingsTab
                .tabItem {
                    Label(l10n.settingsTab, systemImage: "gearshape.fill")
                }
                .tag(2)

            if store.canManageTeamsAndUsers {
                adminTab
                    .tabItem {
                        Label(l10n.adminTab, systemImage: "slider.horizontal.3")
                    }
                    .tag(3)
            }
        }
    }

    private var teamHomeTab: some View {
        TeamChatAndBoardView(
            team: store.currentTeam,
            messages: teamMessages,
            canManage: store.canManageTeamsAndUsers
        )
    }

    private var membersTab: some View {
        NavigationStack {
            List(teamUsers, id: \.id) { member in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(member.displayName)
                            .font(.headline)
                        if member.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.blue)
                        }
                        Spacer()
                        Text(member.customRank)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text("@\(member.username)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(l10n.membersTab)
        }
    }

    private var settingsTab: some View {
        NavigationStack {
            Form {
                Section(l10n.appearanceSection) {
                    Toggle(l10n.darkMode, isOn: Binding(
                        get: { store.isDarkMode },
                        set: { _ in store.toggleDarkMode() }
                    ))

                    Picker(selection: Binding(
                        get: { store.language },
                        set: { store.setLanguage($0) }
                    ), label: Text(l10n.language)) {
                        ForEach(AppLanguage.allCases, id: \.self) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }

                    Toggle(l10n.notifications, isOn: $store.notificationsEnabled)
                }

                Section(l10n.serverSection) {
                    Text(store.vpsBaseURL)
                        .font(.footnote.monospaced())
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button(role: .destructive) {
                        store.logout()
                    } label: {
                        Text(l10n.logout)
                    }
                }
            }
            .navigationTitle(l10n.settingsTab)
        }
    }

    private var adminTab: some View {
        NavigationStack {
            List {
                Section(l10n.teamsSection) {
                    ForEach(store.teams.indices, id: \.self) { idx in
                        let team = store.teams[idx]
                        VStack(alignment: .leading, spacing: 8) {
                            TextField(l10n.teamName, text: Binding(
                                get: { store.teams[idx].name },
                                set: { store.teams[idx].name = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)

                            TextField(l10n.inviteCode, text: Binding(
                                get: { store.teams[idx].inviteCode },
                                set: { store.teams[idx].inviteCode = $0.uppercased() }
                            ))
                            .textFieldStyle(.roundedBorder)

                            Button(l10n.saveTeam) {
                                store.updateTeam(
                                    teamId: team.id,
                                    name: store.teams[idx].name,
                                    bio: store.teams[idx].bio,
                                    inviteCode: store.teams[idx].inviteCode
                                )
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section(l10n.usersSection) {
                    ForEach(store.users, id: \.id) { user in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(user.displayName)
                                Text("@\(user.username) • \(user.status.rawValue)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if user.status != .banned {
                                Button(l10n.ban) {
                                    store.moderateUser(userId: user.id, action: "ban")
                                }
                                .buttonStyle(.bordered)
                            } else {
                                Button(l10n.unban) {
                                    store.moderateUser(userId: user.id, action: "unban")
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                }
            }
            .navigationTitle(l10n.adminTab)
        }
    }
}

private struct TeamChatAndBoardView: View {
    @EnvironmentObject private var store: AppStore
    let team: Team?
    let messages: [TeamMessage]
    let canManage: Bool

    @State private var draftText: String = ""
    @State private var isAnnouncement: Bool = false

    private var l10n: L10n { store.l10n }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let team {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(team.name)
                            .font(.title3.bold())
                        Text(team.bio)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.ultraThinMaterial)
                }

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        ForEach(messages, id: \.id) { msg in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(msg.senderName)
                                        .font(.caption.bold())
                                    if msg.isAnnouncement {
                                        Text(l10n.announcementBadge)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.red.opacity(0.2))
                                            .clipShape(Capsule())
                                    }
                                    Spacer()
                                    Text(msg.senderRank)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Text(msg.text)
                                    .font(.body)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }

                VStack(spacing: 8) {
                    if canManage {
                        Toggle(l10n.sendAsAnnouncement, isOn: $isAnnouncement)
                            .font(.caption)
                    }
                    HStack {
                        TextField(l10n.messagePlaceholder, text: $draftText)
                            .textFieldStyle(.roundedBorder)
                        Button(l10n.send) {
                            store.postMessage(text: draftText, isAnnouncement: isAnnouncement)
                            draftText = ""
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
            }
            .navigationTitle(l10n.teamTab)
        }
    }
}
