@testable import Phonetic
import Contacts
import Foundation
import Testing

private let optionalCleanFields: [(String, String)] = [
    (kCleanPhoneticNickname, CNContactNicknameKey),
    (kCleanPhoneticMiddleName, CNContactPhoneticMiddleNameKey),
    (kCleanNotesKey, CNContactNoteKey),
    (kCleanPhoneticDepartment, CNContactDepartmentNameKey),
    (kCleanPhoneticCompany, CNContactOrganizationNameKey),
    (kCleanPhoneticJobTitle, CNContactJobTitleKey),
    (kCleanPhoneticPrefix, CNContactNamePrefixKey),
    (kCleanPhoneticSuffix, CNContactNameSuffixKey),
    (kCleanSocialProfilesKeys, CNContactSocialProfilesKey),
    (kCleanInstantMessageAddressesKeys, CNContactInstantMessageAddressesKey),
]

private let batchNameKeys: Set<String> = [
    CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneticGivenNameKey,
    CNContactPhoneticFamilyNameKey, CNContactOrganizationNameKey,
]

private let whitelistRowKeys: Set<String> = [
    CNContactGivenNameKey, CNContactFamilyNameKey, CNContactMiddleNameKey,
    CNContactNamePrefixKey, CNContactNameSuffixKey, CNContactOrganizationNameKey,
    CNContactNicknameKey, CNContactPhoneNumbersKey, CNContactEmailAddressesKey,
    CNContactPhoneticGivenNameKey, CNContactPhoneticFamilyNameKey,
    CNContactThumbnailImageDataKey, CNContactImageDataAvailableKey,
]

private final class FetchContractFixture {
    private let suite = "ContactsFetchContract.\(UUID().uuidString)"
    let defaults: UserDefaults
    let engine: PhoneticContacts

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suite))
        engine = PhoneticContacts(userDefaults: defaults)
        defaults.set(false, forKey: kEnableNickname)
        defaults.set(false, forKey: kEnableCustomName)
        for (preference, _) in optionalCleanFields {
            defaults.set(false, forKey: preference)
        }
    }

    deinit {
        defaults.removePersistentDomain(forName: suite)
    }

    func selectQuickSearch(_ rawValue: Int?) {
        defaults.set(rawValue == nil, forKey: kEnableNickname)
        defaults.set(rawValue != nil, forKey: kEnableCustomName)
        if let rawValue {
            defaults.set(rawValue, forKey: kQuickSearchKeyRawValue)
        }
    }

    var whitelistStringKeys: Set<String> {
        // Formatter descriptors are opaque; check the explicit property descriptors separately.
        Set(engine.keysToFetchForWhitelist.compactMap { ($0 as? NSString).map { $0 as String } })
    }
}

struct ContactsFetchContractTests {
    @Test("Batch and whitelist fetches request the selected quick-search field",
          arguments: [nil, QuickSearch.notes.rawValue, QuickSearch.prefix.rawValue,
                      QuickSearch.suffix.rawValue, QuickSearch.middleName.rawValue,
                      QuickSearch.cancel.rawValue, 999] as [Int?])
    static func quickSearchKeys(rawValue: Int?) throws {
        let f = try FetchContractFixture()
        f.selectQuickSearch(rawValue)
        let expected: String? = switch rawValue {
        case nil: CNContactNicknameKey
        case QuickSearch.notes.rawValue: CNContactNoteKey
        case QuickSearch.prefix.rawValue: CNContactNamePrefixKey
        case QuickSearch.suffix.rawValue: CNContactNameSuffixKey
        case QuickSearch.middleName.rawValue: CNContactPhoneticMiddleNameKey
        default: nil
        }
        #expect(f.engine.ContactKeyForQuickSearch == expected)
        let quickKeys = Set([expected].compactMap { $0 })
        #expect(Set(f.engine.keysToFetch) == batchNameKeys.union(quickKeys))
        #expect(f.whitelistStringKeys == whitelistRowKeys.union(quickKeys))
    }

    @Test("Each optional cleaning field is included in batch fetches only when selected",
          arguments: optionalCleanFields.map { $0.0 })
    static func cleanKeys(preference: String) throws {
        let f = try FetchContractFixture()
        let field = try #require(optionalCleanFields.first { $0.0 == preference }?.1)
        #expect(Set(f.engine.keysToFetch) == batchNameKeys)
        f.defaults.set(true, forKey: preference)
        #expect(Set(f.engine.keysToFetch) == batchNameKeys.union([field]))
        f.defaults.set(false, forKey: preference)
        #expect(Set(f.engine.keysToFetch) == batchNameKeys)
    }

    @Test("Combined clean settings request all selected fields without altering whitelist requirements")
    static func allCleanKeys() throws {
        let f = try FetchContractFixture()
        f.selectQuickSearch(QuickSearch.notes.rawValue)
        for (preference, _) in optionalCleanFields {
            f.defaults.set(true, forKey: preference)
        }
        #expect(Set(f.engine.keysToFetch) == batchNameKeys.union(optionalCleanFields.map { $0.1 }))
        #expect(f.whitelistStringKeys == whitelistRowKeys.union([CNContactNoteKey]))
    }
}

#if targetEnvironment(simulator)
struct NativeContactsFetchTests {
    @Test("Real Contacts fetches expose only requested fields and support production history reads",
          .enabled(if: ProcessInfo.processInfo.environment["PHONETIC_CONTACTS_INTEGRATION"] == "1"))
    static func nativePartialFetch() throws {
        // Opt in only on a dedicated simulator. Never write to the system contact store.
        let source = SystemContactVersionSource()
        try #require(CNContactStore.authorizationStatus(for: .contacts) == .authorized,
                     "Grant full Contacts access on a dedicated fixture simulator.")
        let store = CNContactStore()
        let name = "PhoneticIntegrationFixture"
        let predicate = CNContact.predicateForContacts(matchingName: name)
        let matches = try store.unifiedContacts(matching: predicate, keysToFetch: [
            CNContactGivenNameKey as CNKeyDescriptor, CNContactFamilyNameKey as CNKeyDescriptor,
        ]).filter { $0.givenName == name && $0.familyName == "林" }
        try #require(matches.count == 1, "Create exactly one documented fixture contact.")
        let partial = try #require(matches.first)
        #expect(!partial.isKeyAvailable(CNContactNoteKey))
        #expect(throws: ContactVersionError.historyUnavailable) {
            _ = try ContactVersionValue.read(.note, from: partial)
        }

        let f = try FetchContractFixture()
        f.selectQuickSearch(nil)
        let batch = try store.unifiedContact(withIdentifier: partial.identifier,
                                             keysToFetch: f.engine.keysToFetch.map { $0 as CNKeyDescriptor })
        try #require(batch.areKeysAvailable(f.engine.keysToFetch.map { $0 as CNKeyDescriptor }))
        #expect(!batch.isKeyAvailable(CNContactNoteKey))
        let before = try ContactVersionValue.read(.nickname, from: batch)
        let modified = try #require(batch.mutableCopy() as? CNMutableContact)
        modified.nickname = "Fixture edit " + UUID().uuidString
        let edit = try ContactVersionSession.edit(original: batch, modified: modified)
        #expect(edit.changes.map(\.field) == [.nickname])
        #expect(edit.changes.first?.before == before)
        #expect(edit.expected[.note] == nil)

        let whitelist = try store.unifiedContact(withIdentifier: partial.identifier,
                                                 keysToFetch: f.engine.keysToFetchForWhitelist)
        try #require(whitelist.areKeysAvailable(f.engine.keysToFetchForWhitelist))
        #expect(!whitelist.whitelistDisplayName.isEmpty)
        #expect(whitelist.matchesWhitelistSearch(name))
        #expect(whitelist.quickSearchBriefName(CNContactNicknameKey) == batch.nickname)

        let reread = try #require(try source.read(identifier: partial.identifier, fields: [.nickname]))
        #expect(try ContactVersionValue.read(.nickname, from: reread) == before)
        #expect(!reread.isKeyAvailable(CNContactNoteKey))
    }
}
#endif
