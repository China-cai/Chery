import Foundation
import Combine

/// Vehicle list, state, permissions — all read operations.
@MainActor
final class VehicleService: ObservableObject {

    @Published private(set) var vehicles: [DisplayVehicle] = []
    @Published private(set) var selectedVIN: String?
    @Published private(set) var currentState: VehicleStateDisplay?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var lastError: AppError?

    private let client: CheryClient

    init(client: CheryClient) {
        self.client = client
    }

    func refreshVehicles() async throws {
        isLoading = true
        defer { isLoading = false }
        lastError = nil

        let rawList: [JSON]
        do {
            rawList = try await client.vehicles()
        } catch {
            let appError = AppError.from(error)
            lastError = appError
            throw appError
        }

        let mapped = rawList.filter { $0.object != nil }.map { DisplayVehicle(raw: $0) }
        self.vehicles = mapped
        if selectedVIN == nil, let first = mapped.first?.vin {
            selectedVIN = first
        }
    }

    func selectVehicle(_ vin: String) {
        selectedVIN = vin
    }

    func refreshState() async throws {
        guard let vin = selectedVIN else {
            throw AppError.vehicleSelectionRequired
        }
        isLoading = true
        defer { isLoading = false }
        lastError = nil

        let raw: JSON
        do {
            raw = try await client.state(vin: vin)
        } catch {
            let appError = AppError.from(error)
            lastError = appError
            throw appError
        }

        self.currentState = VehicleStateDisplay(raw: raw)
    }

    func refreshAll() async {
        do {
            try await refreshVehicles()
            try await refreshState()
        } catch {
            lastError = .from(error)
        }
    }
}
