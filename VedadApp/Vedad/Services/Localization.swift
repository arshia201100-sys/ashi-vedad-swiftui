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

    var teamTab: String { isFA ? "تیم" : "Team" }
    var membersTab: String { isFA ? "اعضا" : "Members" }
    var settingsTab: String { isFA ? "تنظیمات" : "Settings" }
    var adminTab: String { isFA ? "مدیریت" : "Admin" }

    var appearanceSection: String { isFA ? "ظاهر و زبان" : "Appearance" }
    var serverSection: String { isFA ? "سرور" : "Server" }
    var teamsSection: String { isFA ? "تیم‌ها" : "Teams" }
    var usersSection: String { isFA ? "کاربران" : "Users" }

    var darkMode: String { isFA ? "حالت تیره" : "Dark Mode" }
    var language: String { isFA ? "زبان" : "Language" }
    var notifications: String { isFA ? "اعلان‌ها" : "Notifications" }
    var logout: String { isFA ? "خروج" : "Logout" }

    var teamName: String { isFA ? "نام تیم" : "Team Name" }
    var inviteCode: String { isFA ? "کد دعوت" : "Invite Code" }
    var saveTeam: String { isFA ? "ذخیره تیم" : "Save Team" }
    var ban: String { isFA ? "بن" : "Ban" }
    var unban: String { isFA ? "رفع بن" : "Unban" }

    var announcementBadge: String { isFA ? "اطلاعیه" : "Notice" }
    var sendAsAnnouncement: String { isFA ? "ارسال به عنوان اطلاعیه" : "Send as announcement" }
    var messagePlaceholder: String { isFA ? "پیام بنویسید..." : "Write a message..." }
    var send: String { isFA ? "ارسال" : "Send" }

    var login: String { isFA ? "ورود" : "Login" }
    var joinRequest: String { isFA ? "درخواست عضویت" : "Join Request" }
    var credentials: String { isFA ? "اطلاعات ورود" : "Credentials" }
    var username: String { isFA ? "نام کاربری" : "Username" }
    var password: String { isFA ? "رمز عبور" : "Password" }
    var profileDetails: String { isFA ? "مشخصات پروفایل" : "Profile Details" }
    var displayName: String { isFA ? "نام نمایشی" : "Display Name" }
    var bio: String { isFA ? "بیو" : "Bio" }
    var teamAccess: String { isFA ? "دسترسی تیم" : "Team Access" }
    var enterTeamCode: String { isFA ? "کد دعوت تیم را وارد کنید" : "Enter team invite code" }
    var submitRequest: String { isFA ? "ثبت درخواست" : "Submit Request" }

    var bannedTitle: String { isFA ? "حساب مسدود شد" : "Account Banned" }
    var bannedSubtitle: String {
        isFA
            ? "دسترسی شما توسط مدیریت محدود شده است."
            : "Your access has been restricted by management."
    }
}
