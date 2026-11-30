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
        let phone: String
        let email: String
        let organization: String
        let jobTitle: String
        let avatar: String
    }

    private static let contacts = [
        Fixture(familyName: "林", givenName: "沐晴", phone: "+1 202-555-0101", email: "muqing.lin@example.com", organization: "Morrow Studio", jobTitle: "Product Designer", avatar: "portrait-01"),
        Fixture(familyName: "周", givenName: "亦安", phone: "+1 202-555-0102", email: "yian.zhou@example.com", organization: "Northstar Labs", jobTitle: "Software Engineer", avatar: "portrait-02"),
        Fixture(familyName: "顾", givenName: "星遥", phone: "+1 202-555-0103", email: "xingyao.gu@example.com", organization: "Field Notes", jobTitle: "Photographer", avatar: "portrait-03"),
        Fixture(familyName: "沈", givenName: "知夏", phone: "+1 202-555-0104", email: "zhixia.shen@example.com", organization: "Pine & Co.", jobTitle: "Editor", avatar: "portrait-04"),
        Fixture(familyName: "宋", givenName: "嘉禾", phone: "+1 202-555-0105", email: "jiahe.song@example.com", organization: "Daybreak Coffee", jobTitle: "Owner", avatar: "portrait-05"),
        Fixture(familyName: "陈", givenName: "书言", phone: "+1 202-555-0106", email: "shuyan.chen@example.com", organization: "Harbor Clinic", jobTitle: "Physician", avatar: "portrait-06"),
        Fixture(familyName: "许", givenName: "清漪", phone: "+1 202-555-0107", email: "qingyi.xu@example.com", organization: "Paper Crane Design", jobTitle: "Illustrator", avatar: "portrait-07"),
        Fixture(familyName: "唐", givenName: "景行", phone: "+1 202-555-0108", email: "jingxing.tang@example.com", organization: "Atlas Research", jobTitle: "Researcher", avatar: "portrait-08"),
        Fixture(familyName: "赵", givenName: "明轩", phone: "+1 202-555-0109", email: "mingxuan.zhao@example.com", organization: "Cedar House", jobTitle: "Architect", avatar: "portrait-09"),
        Fixture(familyName: "林", givenName: "念慈", phone: "+1 202-555-0110", email: "nianci.lin@example.com", organization: "Sunday Market", jobTitle: "Florist", avatar: "portrait-10"),
        Fixture(familyName: "江", givenName: "予宁", phone: "+1 202-555-0111", email: "yuning.jiang@example.com", organization: "Juniper Books", jobTitle: "Publisher", avatar: "portrait-11"),
        Fixture(familyName: "方", givenName: "以辰", phone: "+1 202-555-0112", email: "yichen.fang@example.com", organization: "Quiet River Studio", jobTitle: "Photographer", avatar: "portrait-12"),
        Fixture(familyName: "徐", givenName: "若彤", phone: "+1 202-555-0113", email: "ruotong.xu@example.com", organization: "Blue Hour Media", jobTitle: "Producer", avatar: "portrait-13"),
        Fixture(familyName: "周", givenName: "承宇", phone: "+1 202-555-0114", email: "chengyu.zhou@example.com", organization: "Common Ground", jobTitle: "Teacher", avatar: "portrait-14")
    ]

    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }

    static func prepareSettings(_ defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: displayedWalthroughKey)
        defaults.set(kEnableNicknameDefaultBool, forKey: kEnableNickname)
        defaults.set(false, forKey: kEnableCustomName)
    }

    static func seedContacts(in store: CNContactStore, bundle: Bundle = .main) throws {
        var existingEmails = Set<String>()
        let request = CNContactFetchRequest(keysToFetch: [CNContactEmailAddressesKey as CNKeyDescriptor])
        try store.enumerateContacts(with: request) { contact, _ in
            existingEmails.formUnion(contact.emailAddresses.map { String($0.value) })
        }

        for fixture in contacts where !existingEmails.contains(fixture.email) {
            let contact = CNMutableContact()
            contact.familyName = fixture.familyName
            contact.givenName = fixture.givenName
            contact.organizationName = fixture.organization
            contact.jobTitle = fixture.jobTitle
            contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: fixture.phone))]
            contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: fixture.email as NSString)]
            let avatarURL = bundle.url(forResource: fixture.avatar, withExtension: "jpg")
                ?? bundle.url(forResource: fixture.avatar, withExtension: "jpg", subdirectory: "Resources/AppStoreFixtures/Avatars")
            guard let avatarURL else { throw FixtureError.missingAvatar(fixture.avatar) }
            contact.imageData = try Data(contentsOf: avatarURL)

            let saveRequest = CNSaveRequest()
            saveRequest.add(contact, toContainerWithIdentifier: nil)
            try store.execute(saveRequest)
        }
    }

    enum FixtureError: LocalizedError {
        case missingAvatar(String)

        var errorDescription: String? {
            switch self {
            case .missingAvatar(let name): "Missing screenshot fixture avatar: \(name)"
            }
        }
    }
}
#endif
