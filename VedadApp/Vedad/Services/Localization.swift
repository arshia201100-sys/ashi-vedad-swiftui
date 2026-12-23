import SwiftUI

extension L10n {
    private var isFA: Bool {
        String(describing: self).lowercased().contains("fa")
    }

    var teamTab: String { "تیم" }
    var membersTab: String { "اعضا" }
    var settingsTab: String { "تنظیمات" }
    var adminTab: String { "مدیریت" }

    var appearanceSection: String { "ظاهر و زبان" }
    var serverSection: String { "سرور" }
    var teamsSection: String { "تیم‌ها" }
    var usersSection: String { "کاربران" }

    var darkMode: String { "حالت تیره" }
    var language: String { "زبان" }
    var notifications: String { "اعلان‌ها" }
    var logout: String { "خروج" }

    var teamName: String { "نام تیم" }
    var inviteCode: String { "کد دعوت" }
    var saveTeam: String { "ذخیره تیم" }
    var ban: String { "بن" }
    var unban: String { "رفع بن" }

    var announcementBadge: String { "اطلاعیه" }
    var sendAsAnnouncement: String { "ارسال به عنوان اطلاعیه" }
    var messagePlaceholder: String { "پیام بنویسید..." }
    var send: String { "ارسال" }

    var login: String { "ورود" }
    var joinRequest: String { "درخواست عضویت" }
    var credentials: String { "اطلاعات ورود" }
    var username: String { "نام کاربری" }
    var password: String { "رمز عبور" }
    var profileDetails: String { "مشخصات پروفایل" }
    var displayName: String { "نام نمایشی" }
    var bio: String { "بیو" }
    var teamAccess: String { "دسترسی تیم" }
    var enterTeamCode: String { "کد دعوت تیم را وارد کنید" }
    var submitRequest: String { "ثبت درخواست" }

    var bannedTitle: String { "حساب مسدود شد" }
    var bannedSubtitle: String { "دسترسی شما توسط مدیریت محدود شده است." }
}
