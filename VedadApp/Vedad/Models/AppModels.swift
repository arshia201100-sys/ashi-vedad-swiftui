import Foundation
import SwiftUI
import UIKit

enum AppRoute: String, Codable, Equatable {
    case splash
    case auth
    case lobby
    case main
    case banned
    case teamHome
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

enum ChannelKind: String, Codable, CaseIterable {
    case announcements
    case chat
}

enum MessageKind: String, Codable, Equatable {
    case text
    case image
    case voice
}

struct TeamChannel: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var kind: ChannelKind
    var isLockedForMembers: Bool
}

struct Team: Identifiable, Codable, Equatable {
    let id: Int
    var name: String
    var bio: String
    var inviteCode: String
    var avatarData: Data?
    var channels: [TeamChannel]
    var activeChannelId: UUID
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

    var accentColor: Color {
        Color(hex: accentHex) ?? .red
    }

    var effectiveVerified: Bool {
        role == .owner || role == .admin || isVerified
    }
}

struct TeamMessage: Identifiable, Codable, Equatable {
    let id: UUID
    let teamId: Int
    let channelId: UUID
    let senderId: UUID
    let senderName: String
    let senderRole: UserRole
    let senderVerified: Bool
    let senderRank: String
    let isAnnouncement: Bool
    let kind: MessageKind
    let text: String
    let imageData: Data?
    let voiceFileName: String?
    let voiceDuration: TimeInterval
    let createdAt: Date
}

extension Color {
    init?(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard cleaned.count == 6, let int = UInt64(cleaned, radix: 16) else { return nil }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }

    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
