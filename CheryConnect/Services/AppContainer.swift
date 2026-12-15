import Foundation
import Combine

/// Dependency injection container. Owns the single CheryClient and its managers.
@MainActor
final class AppContainer: ObservableObject {

    static let shared = AppContainer()

    // The underlying SDK client (created once, reused across services).
    let sdkClient: CheryClient
    let sessionStore = SessionStore.shared

    // Services (created lazily as needed).
    lazy var auth = AuthManager(client: sdkClient, store: sessionStore)
    lazy var vehicleService = VehicleService(client: sdkClient)
    lazy var controlService = ControlService(client: sdkClient)
    lazy var locationService = LocationService()

    private init() {
        let config: Config
        do {
            config = try Config.bundled()
        } catch {
            print("[AppContainer] ⚠️ Config.bundled() failed: \(error). Attempting fallback configuration.")
            // Fallback: decode from a hardcoded default JSON matching protocol_defaults.json
            // (needed when Bundle.module points to the SDK bundle which may not embed the resource).
            guard let fallbackJSON = """
                {
                  "app_version": "3.7.4",
                  "app_version_code": "26052101",
                  "auth_base": "https://uaa2c.chery.cn",
                  "bff_base": "https://mobile-consumer-sapp.chery.cn",
                  "ntsp_base": "https://app-lioncloud.mychery.com",
                  "brand": "chery",
                  "app_body_key_base64": "vVfnp9ozfDQyonMKuqgZUWjtdV+7PtBqtMCwJqz2HKQ=",
                  "ntsp_app_secret": "de07173a4e4b35c3067fb5333e48e300"
                }
                """.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(Config.self, from: fallbackJSON) else {
                fatalError("[AppContainer] ❌ Failed to decode fallback Config from hardcoded JSON.")
            }
            config = decoded
            print("[AppContainer] ✅ Fallback config loaded successfully.")
        }

        do {
            self.sdkClient = try CheryClient(config: config)
        } catch {
            fatalError("[AppContainer] ❌ Failed to initialize CheryClient: \(error)")
        }
    }
}
