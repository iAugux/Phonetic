// Created by Codex on 11/18/26

#if DEBUG && targetEnvironment(simulator)
import Contacts
import Foundation

@MainActor
enum AppStoreScreenshotFixtures {
    static let launchArgument = "-app-store-screenshots"

    private struct Fixture {
        let familyName: String
        let givenName: String
        let phoneticFamilyName: String
        let phoneticGivenName: String
        let quickSearchText: String
        let phone: String
        let email: String
        let organization: String
        let jobTitle: String
        let avatar: String
        let isWhitelisted: Bool
    }

    private static let contacts = [
        Fixture(familyName: "林", givenName: "沐晴", phoneticFamilyName: "Lin", phoneticGivenName: "Mùqíng", quickSearchText: "LMQ", phone: "+1 202-555-0101", email: "muqing.lin@example.com", organization: "Morrow Studio", jobTitle: "Product Designer", avatar: "portrait-01", isWhitelisted: true),
        Fixture(familyName: "周", givenName: "亦安", phoneticFamilyName: "Zhou", phoneticGivenName: "Yì'ān", quickSearchText: "ZYA", phone: "+1 202-555-0102", email: "yian.zhou@example.com", organization: "Northstar Labs", jobTitle: "Software Engineer", avatar: "portrait-02", isWhitelisted: true),
        Fixture(familyName: "顾", givenName: "星遥", phoneticFamilyName: "Gu", phoneticGivenName: "Xīngyáo", quickSearchText: "GXY", phone: "+1 202-555-0103", email: "xingyao.gu@example.com", organization: "Field Notes", jobTitle: "Photographer", avatar: "portrait-03", isWhitelisted: false),
        Fixture(familyName: "沈", givenName: "知夏", phoneticFamilyName: "Shen", phoneticGivenName: "Zhīxià", quickSearchText: "SZX", phone: "+1 202-555-0104", email: "zhixia.shen@example.com", organization: "Pine & Co.", jobTitle: "Editor", avatar: "portrait-04", isWhitelisted: false),
        Fixture(familyName: "宋", givenName: "嘉禾", phoneticFamilyName: "Song", phoneticGivenName: "Jiāhé", quickSearchText: "SJH", phone: "+1 202-555-0105", email: "jiahe.song@example.com", organization: "Daybreak Coffee", jobTitle: "Owner", avatar: "portrait-05", isWhitelisted: false),
        Fixture(familyName: "陈", givenName: "书言", phoneticFamilyName: "Chen", phoneticGivenName: "Shūyán", quickSearchText: "CSY", phone: "+1 202-555-0106", email: "shuyan.chen@example.com", organization: "Harbor Clinic", jobTitle: "Physician", avatar: "portrait-06", isWhitelisted: false),
        Fixture(familyName: "许", givenName: "清漪", phoneticFamilyName: "Xu", phoneticGivenName: "Qīngyī", quickSearchText: "XQY", phone: "+1 202-555-0107", email: "qingyi.xu@example.com", organization: "Paper Crane Design", jobTitle: "Illustrator", avatar: "portrait-07", isWhitelisted: false),
        Fixture(familyName: "唐", givenName: "景行", phoneticFamilyName: "Tang", phoneticGivenName: "Jǐngxíng", quickSearchText: "TJX", phone: "+1 202-555-0108", email: "jingxing.tang@example.com", organization: "Atlas Research", jobTitle: "Researcher", avatar: "portrait-08", isWhitelisted: false),
        Fixture(familyName: "赵", givenName: "明轩", phoneticFamilyName: "Zhao", phoneticGivenName: "Míngxuān", quickSearchText: "ZMX", phone: "+1 202-555-0109", email: "mingxuan.zhao@example.com", organization: "Cedar House", jobTitle: "Architect", avatar: "portrait-09", isWhitelisted: false),
        Fixture(familyName: "林", givenName: "念慈", phoneticFamilyName: "Lin", phoneticGivenName: "Niàncí", quickSearchText: "LNC", phone: "+1 202-555-0110", email: "nianci.lin@example.com", organization: "Sunday Market", jobTitle: "Florist", avatar: "portrait-10", isWhitelisted: false),
        Fixture(familyName: "江", givenName: "予宁", phoneticFamilyName: "Jiang", phoneticGivenName: "Yǔníng", quickSearchText: "JYN", phone: "+1 202-555-0111", email: "yuning.jiang@example.com", organization: "Juniper Books", jobTitle: "Publisher", avatar: "portrait-11", isWhitelisted: false),
        Fixture(familyName: "方", givenName: "以辰", phoneticFamilyName: "Fang", phoneticGivenName: "Yǐchén", quickSearchText: "FYC", phone: "+1 202-555-0112", email: "yichen.fang@example.com", organization: "Quiet River Studio", jobTitle: "Photographer", avatar: "portrait-12", isWhitelisted: false),
        Fixture(familyName: "徐", givenName: "若彤", phoneticFamilyName: "Xu", phoneticGivenName: "Ruòtóng", quickSearchText: "XRT", phone: "+1 202-555-0113", email: "ruotong.xu@example.com", organization: "Blue Hour Media", jobTitle: "Producer", avatar: "portrait-13", isWhitelisted: false),
        Fixture(familyName: "周", givenName: "承宇", phoneticFamilyName: "Zhou", phoneticGivenName: "Chéngyǔ", quickSearchText: "ZCY", phone: "+1 202-555-0114", email: "chengyu.zhou@example.com", organization: "Common Ground", jobTitle: "Teacher", avatar: "portrait-14", isWhitelisted: false)
    ]

    enum Screen: String, CaseIterable {
        case home
        case contacts
        case search
        case edit
        case polyphonic
        case whitelist
    }

    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }

    static var selectedScreen: Screen {
        let prefix = "--app-store-screen="
        let argument = ProcessInfo.processInfo.arguments.first { $0.hasPrefix(prefix) }
        let value = argument.map { String($0.dropFirst(prefix.count)) }
        return value.flatMap(Screen.init(rawValue:)) ?? .home
    }

    static func prepareSettings(_ defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: displayedWalthroughKey)
        defaults.set(kEnableNicknameDefaultBool, forKey: kEnableNickname)
        defaults.set(false, forKey: kEnableCustomName)
        defaults.set(kFixPolyphonicCharDefaultBool, forKey: kFixPolyphonicChar)
    }

    static func seedContacts(in store: CNContactStore, bundle: Bundle = .main) throws {
        var existingContacts: [String: CNContact] = [:]
        let request = CNContactFetchRequest(keysToFetch: [
            CNContactEmailAddressesKey,
            CNContactFamilyNameKey,
            CNContactGivenNameKey,
            CNContactPhoneticFamilyNameKey,
            CNContactPhoneticGivenNameKey,
            CNContactNicknameKey,
            CNContactPhoneNumbersKey,
            CNContactOrganizationNameKey,
            CNContactJobTitleKey,
            CNContactImageDataKey
        ].map { $0 as CNKeyDescriptor })
        try store.enumerateContacts(with: request) { contact, _ in
            for email in contact.emailAddresses {
                existingContacts[String(email.value)] = contact
            }
        }

        for fixture in contacts {
            let existingContact = existingContacts[fixture.email]
            let contact = existingContact?.mutableCopy() as? CNMutableContact ?? CNMutableContact()
            contact.familyName = fixture.familyName
            contact.givenName = fixture.givenName
            contact.phoneticFamilyName = fixture.phoneticFamilyName
            contact.phoneticGivenName = fixture.phoneticGivenName
            contact.nickname = fixture.quickSearchText
            contact.organizationName = fixture.organization
            contact.jobTitle = fixture.jobTitle
            contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: fixture.phone))]
            contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: fixture.email as NSString)]
            let avatarURL = bundle.url(forResource: fixture.avatar, withExtension: "jpg")
                ?? bundle.url(forResource: fixture.avatar, withExtension: "jpg", subdirectory: "Resources/AppStoreFixtures/Avatars")
            guard let avatarURL else { throw FixtureError.missingAvatar(fixture.avatar) }
            contact.imageData = try Data(contentsOf: avatarURL)

            let saveRequest = CNSaveRequest()
            if existingContact == nil {
                saveRequest.add(contact, toContainerWithIdentifier: nil)
            } else {
                saveRequest.update(contact)
            }
            try store.execute(saveRequest)
        }

        var identifiersByEmail: [String: String] = [:]
        let identifierRequest = CNContactFetchRequest(keysToFetch: [CNContactEmailAddressesKey as CNKeyDescriptor])
        try store.enumerateContacts(with: identifierRequest) { contact, _ in
            for email in contact.emailAddresses {
                identifiersByEmail[String(email.value)] = contact.identifier
            }
        }
        let whitelistedIdentifiers = contacts
            .filter(\.isWhitelisted)
            .compactMap { identifiersByEmail[$0.email] }
        UserDefaults.standard.set(whitelistedIdentifiers, forKey: kWhitelistIdentifiersKey)
    }

    static func sampleContact(in store: CNContactStore = CNContactStore()) throws -> CNContact {
        let fixture = contacts[0]
        let request = CNContactFetchRequest(keysToFetch: PhoneticContacts.shared.keysToFetchForWhitelist)
        var result: CNContact?
        try store.enumerateContacts(with: request) { contact, stop in
            guard contact.emailAddresses.contains(where: { String($0.value) == fixture.email }) else { return }
            result = contact
            stop.pointee = true
        }
        guard let result else { throw FixtureError.contactNotFound(fixture.email) }
        return result
    }

    enum FixtureError: LocalizedError {
        case missingAvatar(String)
        case contactNotFound(String)

        var errorDescription: String? {
            switch self {
            case .missingAvatar(let name): "Missing screenshot fixture avatar: \(name)"
            case .contactNotFound(let email): "Missing screenshot fixture contact: \(email)"
            }
        }
    }
}
#endif
