import Foundation
import Combine

/// Cloud-to-vehicle control submission and receipt polling.
@MainActor
final class ControlService: ObservableObject {

    enum SubmitStatus: Equatable {
        case idle
        case submitting
        case accepted(ticket: CommandTicket)
        case executing(ticket: CommandTicket)
        case succeeded(ticket: CommandTicket)
        case failed(ticket: CommandTicket, message: String)
        case uncertain(ticket: CommandTicket)
    }

    @Published private(set) var status: SubmitStatus = .idle
    @Published private(set) var lastError: AppError?

    private let client: CheryClient

    init(client: CheryClient) {
        self.client = client
    }

    // MARK: - Convenience methods per action

    func lock(vin: String) async {
        let c = client
        await run { try await c.lock(vin: vin) }
    }

    func unlock(vin: String) async {
        let c = client
        await run { try await c.unlock(vin: vin, allowUnverified: true) }
    }

    func findCar(vin: String) async {
        let c = client
        await run {
            try await c.submitUnverified(
                action: "find_car",
                params: ["controlType": .string("1")],
                vin: vin,
                allowUnverified: true
            )
        }
    }

    func controlWindows(_ mode: String, vin: String) async {
        let c = client
        await run { try await c.controlWindows(mode: mode, vin: vin) }
    }

    func startEngine(minutes: Int = 15, vin: String) async {
        let c = client
        await run { try await c.startEngine(minutes: minutes, vin: vin) }
    }

    func stopEngine(vin: String) async {
        let c = client
        await run { try await c.stopEngine(vin: vin, allowUnverified: true) }
    }

    func tailgate(_ mode: String, vin: String) async {
        let c = client
        await run { try await c.controlTailgate(mode: mode, vin: vin, allowUnverified: true) }
    }

    func airOn(temperature: Int = 24, minutes: Int = 15, vin: String) async {
        let c = client
        await run {
            try await c.submitUnverified(
                action: "air",
                params: [
                    "airType": .string("0"),
                    "airControlType": .string("1"),
                    "temperature": .string("\(temperature)"),
                    "times": .number(Double(minutes))
                ],
                vin: vin,
                allowUnverified: true
            )
        }
    }

    func airOff(vin: String) async {
        let c = client
        await run {
            try await c.submitUnverified(
                action: "air",
                params: [
                    "airType": .string("0"),
                    "airControlType": .string("0")
                ],
                vin: vin,
                allowUnverified: true
            )
        }
    }

    // MARK: - Generic runner

    private func run(_ submit: @escaping () async throws -> CommandTicket) async {
        lastError = nil
        status = .submitting

        let ticket: CommandTicket
        do {
            ticket = try await submit()
        } catch {
            await handleSubmitError(error)
            return
        }

        status = .accepted(ticket: ticket)
        await pollReceipt(for: ticket)
    }

    private func handleSubmitError(_ error: Error) async {
        switch error {
        case CheryError.authentication:
            lastError = .authenticationRequired
            status = .idle
        case let CheryError.uncertain(ticket):
            status = .uncertain(ticket: ticket)
            lastError = .commandUncertain
        case let CheryError.timeout(ticket):
            status = .uncertain(ticket: ticket)
            lastError = .commandTimeout
        case let chery as CheryError:
            lastError = .fromCheryError(chery)
            status = .idle
        default:
            lastError = .from(error)
            status = .idle
        }
    }

    // MARK: - Polling

    private func pollReceipt(for ticket: CommandTicket) async {
        status = .executing(ticket: ticket)
        let maxPolls = 15
        let intervalMs = 2500

        for _ in 0..<maxPolls {
            try? await Task.sleep(nanoseconds: UInt64(intervalMs) * 1_000_000)
            guard !Task.isCancelled else { return }

            let result: CommandResult
            do {
                result = try await client.commandResult(ticket)
            } catch {
                continue
            }

            switch result.status {
            case "success":
                status = .succeeded(ticket: ticket)
                return
            case "failed":
                let reason = result.message.isEmpty
                    ? result.reasons.compactMap { $0.text.isEmpty ? nil : $0.text }.joined(separator: ", ")
                    : result.message
                status = .failed(ticket: ticket, message: reason.isEmpty ? "执行失败" : reason)
                return
            default:
                status = .executing(ticket: ticket)
            }
        }

        status = .uncertain(ticket: ticket)
        lastError = .commandTimeout
    }

    func resetStatus() {
        status = .idle
        lastError = nil
    }
}
