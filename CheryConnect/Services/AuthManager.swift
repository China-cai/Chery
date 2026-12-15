import Foundation
import Combine

/// Login / session lifecycle. All network work is dispatched off-main and results posted back on MainActor.
@MainActor
final class AuthManager: ObservableObject {

    @Published private(set) var isLoggedIn: Bool = false
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var lastError: AppError?

    private let client: CheryClient
    private let store: SessionStore

    init(client: CheryClient, store: SessionStore) {
        self.client = client
        self.store = store
    }

    // MARK: - Public actions

    func restoreIfNeeded() async {
        guard !isLoggedIn else { return }
        if let session = store.load() {
            do {
                try await client.importSession(session)
                isLoggedIn = true
            } catch {
                lastError = .from(error)
                store.clear()
            }
        }
    }

    func loginWithPassword(phone: String, password: String) async throws {
        try validatePhone(phone)
        guard password.count >= 6 else { throw AppError.invalidPassword }

        isLoading = true
        defer { isLoading = false }
        lastError = nil

        do {
            try await client.login(phone: phone, password: password)
            let session = await client.exportSession()
            try store.save(session)
            isLoggedIn = true
        } catch let chery as CheryError {
            let appError = AppError.fromCheryError(chery)
            lastError = appError
            throw appError
        } catch {
            let appError = AppError.from(error)
            lastError = appError
            throw appError
        }
    }

    func loginWithSMS(phone: String, code: String, deviceModel: String = "iPhone") async throws {
        try validatePhone(phone)
        guard code.count >= 4 else { throw AppError.invalidSMSCode }

        isLoading = true
        defer { isLoading = false }
        lastError = nil

        do {
            try await client.loginSMS(phone: phone, code: code, deviceModel: deviceModel)
            let session = await client.exportSession()
            try store.save(session)
            isLoggedIn = true
        } catch let chery as CheryError {
            let appError = AppError.fromCheryError(chery)
            lastError = appError
            throw appError
        } catch {
            let appError = AppError.from(error)
            lastError = appError
            throw appError
        }
    }

    func sendSMSCode(phone: String) async throws {
        try validatePhone(phone)
        do {
            _ = try await client.sendSMSCode(phone: phone, slideVerifyParam: .null)
        } catch let chery as CheryError {
            throw AppError.fromCheryError(chery)
        } catch {
            throw AppError.from(error)
        }
    }

    func logout() {
        Task {
            try? await client.clearSession()
        }
        store.clear()
        isLoggedIn = false
        lastError = nil
    }

    // MARK: - Helpers

    private func validatePhone(_ phone: String) throws {
        let trimmed = phone.trimmingCharacters(in: .whitespaces)
        let pattern = "^1[3-9]\\d{9}$"
        if trimmed.range(of: pattern, options: .regularExpression) == nil {
            throw AppError.invalidPhoneNumber
        }
    }
}
