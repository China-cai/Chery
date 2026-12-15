import Foundation
import Security

/// Secure Keychain storage for SDK Session.
/// STSP RSA session keys (in-memory only) and x-Rc-Pwd (control credential) are intentionally NOT persisted.
final class SessionStore {

    static let shared = SessionStore()

    private let service: String = "com.chery.connect.session"
    private let accountKey: String = "default"

    private init() {}

    // MARK: - Save / Load

    /// Encode the Session via JSONEncoder and store in Keychain.
    func save(_ session: Session) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(session)
        try saveData(data, for: accountKey)
    }

    /// Load and decode the Session from Keychain via JSONDecoder. Returns nil if not found.
    func load() -> Session? {
        guard let data = loadData(for: accountKey) else { return nil }
        do {
            return try JSONDecoder().decode(Session.self, from: data)
        } catch {
            print("[SessionStore] ⚠️ Failed to decode saved session: \(error)")
            return nil
        }
    }

    /// Remove the stored session from Keychain.
    func clear() {
        deleteData(for: accountKey)
    }

    // MARK: - Keychain primitives

    private func saveData(_ data: Data, for account: String) throws {
        deleteData(for: account)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw NSError(domain: "SessionStore", code: Int(status))
        }
    }

    private func loadData(for account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess else { return nil }
        return item as? Data
    }

    private func deleteData(for account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
