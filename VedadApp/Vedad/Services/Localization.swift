import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case fa
    case en

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fa: return "فارسی"
        case .en: return "English"
        }
    }
}

struct L10n {
    let lang: AppLanguage

    private var isFA: Bool { lang == .fa }

    var appName: String { "Vedad" }

    var teamTab: String { isFA ? "تیم" : "Team" }
    var chatTab: String { teamTab }
    var membersTab: String { isFA ? "اعضا" : "Members" }
    var settingsTab: String { isFA ? "تنظیمات" : "Settings" }
    var profileTab: String { isFA ? "پروفایل" : "Profile" }
    var adminTab: String { isFA ? "مدیریت" : "Admin" }

    var appearanceSection: String { isFA ? "ظاهر و زبان" : "Appearance" }
    var serverSection: String { isFA ? "سرور" : "Server" }
    var teamsSection: String { isFA ? "تیم‌ها" : "Teams" }
    var usersSection: String { isFA ? "کاربران" : "Users" }

    var darkMode: String { isFA ? "حالت تیره" : "Dark Mode" }
    var language: String { isFA ? "زبان" : "Language" }
    var notifications: String { isFA ? "اعلان‌ها" : "Notifications" }
    var logout: String { isFA ? "خروج از حساب" : "Log Out" }

    var teamName: String { isFA ? "نام تیم" : "Team Name" }
    var teamBio: String { isFA ? "توضیحات تیم" : "Team Bio" }
    var pickTeamPhoto: String { isFA ? "انتخاب عکس تیم" : "Set Team Photo" }
    var inviteCode: String { isFA ? "کد دعوت تیم" : "Invite Code" }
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
    var rankPlaceholder: String { isFA ? "رنک دلخواه" : "Custom rank" }
    var ban: String { isFA ? "بن" : "Ban" }
    var unban: String { isFA ? "رفع بن" : "Unban" }

    var announcement: String { isFA ? "اطلاعیه" : "Notice" }
    var announcementBadge: String { announcement }
    var sendAsAnnouncement: String { isFA ? "ارسال به عنوان اطلاعیه" : "Post as announcement" }
    var lockChannel: String { isFA ? "بستن گپ برای اعضا" : "Lock for members" }
    var unlockChannel: String { isFA ? "باز کردن گپ" : "Unlock chat" }
    var channelLockedBanner: String {
        isFA
            ? "این کانال توسط ادمین قفل شده است؛ فقط ادمین و اونر می‌توانند پیام، عکس یا ویس بفرستند."
            : "This channel is locked for members. Only admins and owner can post."
    }
    var newChannelTitle: String { isFA ? "نام کانال جدید" : "New channel name" }
    var addAnnouncementChannel: String { isFA ? "افزودن کانال اطلاعیه" : "Add Notice Channel" }
    var messagePlaceholder: String { isFA ? "پیام بنویسید..." : "Write a message..." }
    var send: String { isFA ? "ارسال" : "Send" }

    var login: String { isFA ? "ورود" : "Login" }
    var joinRequest: String { isFA ? "درخواست عضویت" : "Join Request" }
    var quickOwnerLogin: String { isFA ? "ورود سریع Owner" : "Quick Owner Login" }
    var credentials: String { isFA ? "اطلاعات ورود" : "Credentials" }
    var username: String { isFA ? "نام کاربری" : "Username" }
    var password: String { isFA ? "رمز عبور" : "Password" }
    var profileDetails: String { isFA ? "مشخصات پروفایل" : "Profile Details" }
    var displayName: String { isFA ? "نام نمایشی" : "Display Name" }
    var bio: String { isFA ? "بیو" : "Bio" }
    var teamAccess: String { isFA ? "دسترسی تیم" : "Team Access" }
    var enterTeamCode: String { isFA ? "کد دعوت تیم را وارد کنید" : "Enter team invite code" }
    var submitRequest: String { isFA ? "ارسال درخواست به ادمین" : "Send Join Request" }

    var lobbyTitle: String { isFA ? "در انتظار تایید ادمین" : "Waiting for Admin Approval" }
    var lobbyDesc: String {
        isFA
            ? "درخواست عضویت شما ثبت شد. تا زمان تایید توسط ادمین یا اونر، دسترسی به چت تیمی بسته است."
            : "Your request is pending review by an admin or owner."
    }

    var bannedTitle: String { isFA ? "حساب مسدود شد" : "Account Banned" }
    var bannedSubtitle: String {
        isFA
            ? "دسترسی شما توسط مدیریت محدود شده است."
            : "Your access has been restricted by management."
    }
    var bannedDesc: String { bannedSubtitle }
}
