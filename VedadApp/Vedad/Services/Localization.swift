import SwiftUI

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case fa
    case en

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fa: return "فارسی"
        case .en: return "English"
        }
    }

    var layoutDirection: LayoutDirection {
        switch self {
        case .fa: return .rightToLeft
        case .en: return .leftToRight
        }
    }
}

struct L10n {
    let lang: AppLanguage

    var isFA: Bool { lang == .fa }

    // Roles & Status
    func roleTitle(_ role: UserRole) -> String {
        switch (lang, role) {
        case (.fa, .owner): return "اونر"
        case (.fa, .admin): return "ادمین"
        case (.fa, .member): return "ممبر"
        case (.en, .owner): return "Owner"
        case (.en, .admin): return "Admin"
        case (.en, .member): return "Member"
        }
    }

    // Splash & Auth
    var appTagline: String { isFA ? "پروتکل امن تیم" : "SECURE TEAM PROTOCOL" }
    var tabInvite: String { isFA ? "ورود با کد تیم" : "Invite Code" }
    var tabCredentials: String { isFA ? "یوزرنیم و پسورد" : "Credentials" }
    var enterTeamCode: String { isFA ? "کد دعوت تیم را وارد کنید" : "Enter team invite code" }
    var codePlaceholder: String { isFA ? "مثلاً VEDAD1" : "e.g. VEDAD1" }
    var checkCode: String { isFA ? "بررسی کد" : "Verify Code" }
    var invalidCode: String { isFA ? "کد تیم نامعتبر است." : "Invalid team invite code." }
    var displayName: String { isFA ? "نام نمایشی" : "Display Name" }
    var username: String { isFA ? "یوزرنیم" : "Username" }
    var password: String { isFA ? "پسورد برای ورود بعدی" : "Password for next login" }
    var loginPassword: String { isFA ? "پسورد" : "Password" }
    var newPasswordOptional: String { isFA ? "پسورد جدید (اختیاری)" : "New password (optional)" }
    var bio: String { isFA ? "بیو کوتاه" : "Short bio" }
    var submitRequest: String { isFA ? "ارسال درخواست به ادمین تیم" : "Send Request to Admin" }
    var requestSent: String { isFA ? "ریکویست شما به ادمین تیم ارسال شد" : "Your request has been sent to the team admin" }
    var loginButton: String { isFA ? "ورود به حساب" : "Sign In" }
    var badCredentials: String { isFA ? "یوزرنیم یا پسورد اشتباه است." : "Invalid username or password." }
    var requiredFields: String { isFA ? "نام و یوزرنیم الزامی است." : "Display name and username are required." }
    var usernameTaken: String { isFA ? "این یوزرنیم قبلاً ثبت شده است." : "This username is already taken." }
    var systemAlert: String { isFA ? "پیام سیستم" : "System Notice" }
    var ok: String { isFA ? "باشه" : "OK" }
    var logout: String { isFA ? "خروج از حساب" : "Sign Out" }
    var logoutShort: String { isFA ? "خروج" : "Sign Out" }

    // Lobby & Banned
    var waitingApproval: String { isFA ? "در انتظار تایید ادمین تیم" : "Waiting for Admin Approval" }
    var waitingDesc: String {
        isFA
            ? "درخواست شما ثبت شده است. پس از تایید، وارد محیط تیم می‌شوید."
            : "Your request is registered. You will enter the team hub once approved."
    }
    var telegramChannel: String { isFA ? "کانال تلگرام" : "Telegram Channel" }
    var doxbinTitle: String { isFA ? "داکس بین" : "Doxbin" }
    var telegramAdmin: String { isFA ? "ادمین تلگرام" : "Telegram Admin" }
    var bannedTitle: String { isFA ? "حساب شما مسدود شده است" : "Your Account Is Banned" }

    // Tabs & Team
    var tabTeam: String { isFA ? "تیم" : "Team" }
    var tabMembers: String { isFA ? "اعضا" : "Members" }
    var tabProfile: String { isFA ? "پروفایل" : "Profile" }
    var tabAdmin: String { isFA ? "مدیریت" : "Admin" }
    var teamEnvironment: String { isFA ? "محیط تیم" : "Team Hub" }
    func approvedMembersCount(_ count: Int) -> String {
        isFA ? "\(count) عضو تاییدشده" : "\(count) approved members"
    }
    var announcement: String { isFA ? "اطلاعیه" : "Notice" }
    var messagePlaceholder: String { isFA ? "ارسال پیام تیمی..." : "Send team message..." }
    func membersTitle(_ count: Int) -> String {
        isFA ? "اعضای تیم (\(count))" : "Team Members (\(count))"
    }

    // Profile & Settings
    var profileTitle: String { isFA ? "پروفایل و تنظیمات" : "Profile & Settings" }
    var sectionProfile: String { isFA ? "پروفایل" : "Profile" }
    var nameField: String { isFA ? "نام" : "Name" }
    var bioField: String { isFA ? "بیو" : "Bio" }
    var profileAccent: String { isFA ? "رنگ شخصی‌سازی پروفایل" : "Profile Accent Color" }
    var sectionPrefs: String { isFA ? "ظاهر، زبان و نوتیفیکیشن" : "Appearance, Language & Alerts" }
    var darkMode: String { isFA ? "دارک مود" : "Dark Mode" }
    var notifications: String { isFA ? "نوتیفیکیشن" : "Notifications" }
    var language: String { isFA ? "زبان برنامه" : "App Language" }
    var sectionVerified: String { isFA ? "تیک آبی" : "Verified Badge" }
    var alreadyVerified: String { isFA ? "حساب شما تایید شده است" : "Your account is verified" }
    var verifySent: String { isFA ? "درخواست تیک آبی ارسال شده است." : "Verification request submitted." }
    var requestVerify: String { isFA ? "ارسال درخواست تیک آبی" : "Request Verified Badge" }
    var saveChanges: String { isFA ? "ذخیره تغییرات" : "Save Changes" }

    // Admin Panel
    var adminTitle: String { isFA ? "پنل مدیریت" : "Admin Panel" }
    var sectionTeams: String { isFA ? "تیم‌ها (۳ تیم)" : "Teams (3 Teams)" }
    var teamName: String { isFA ? "نام تیم" : "Team Name" }
    var teamBio: String { isFA ? "بیو تیم" : "Team Bio" }
    var inviteCodeField: String { isFA ? "کد دعوت" : "Invite Code" }
    var saveTeam: String { isFA ? "ثبت تغییرات تیم" : "Save Team" }
    var sectionUsers: String { isFA ? "کاربران و درخواست‌ها" : "Users & Requests" }
    var approveMember: String { isFA ? "تایید عضویت" : "Approve Member" }
    var approveVerify: String { isFA ? "تایید تیک آبی" : "Approve Badge" }
    var customRankPlaceholder: String { isFA ? "رنک دلخواه" : "Custom rank" }
    var setRank: String { isFA ? "ست رنک" : "Set Rank" }
    var unban: String { isFA ? "آن‌بن" : "Unban" }
    var ban: String { isFA ? "بن" : "Ban" }
    var demoteAdmin: String { isFA ? "دیس‌ادمین" : "Demote" }
    var promoteAdmin: String { isFA ? "ادمین کن" : "Make Admin" }
}
