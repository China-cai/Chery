import SwiftUI

// MARK: - QuickControlGrid

/// 4-item quick control panel. Each button dispatches to the corresponding control service method.
struct QuickControlGrid: View {

    let vehicleStateDisplay: VehicleStateDisplay?
    var onCommandSubmitted: () -> Void

    @EnvironmentObject var container: AppContainer

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 4),
            spacing: 16
        ) {
            lockButton
            findCarButton
            windowButton
            tailgateButton
        }
        .padding(.horizontal, 8)
    }

    // MARK: - Buttons

    private var lockButton: some View {
        let isLocked = vehicleStateDisplay?.doorLock == true
        return CircularIconButton(
            iconName: isLocked ? "lock.fill" : "lock.open.fill",
            title: isLocked ? "车锁" : "解锁",
            action: {
                Task {
                    guard let vin = container.vehicleService.selectedVIN else { return }
                    if isLocked {
                        await container.controlService.unlock(vin: vin)
                    } else {
                        await container.controlService.lock(vin: vin)
                    }
                    onCommandSubmitted()
                }
            }
        )
    }

    private var findCarButton: some View {
        CircularIconButton(
            iconName: "speaker.wave.2.fill",
            title: "闪灯鸣笛",
            action: {
                Task {
                    guard let vin = container.vehicleService.selectedVIN else { return }
                    await container.controlService.findCar(vin: vin)
                    onCommandSubmitted()
                }
            }
        )
    }

    private var windowButton: some View {
        CircularIconButton(
            iconName: "rectangle.split.2x1.fill",
            title: "车窗",
            action: {
                Task {
                    guard let vin = container.vehicleService.selectedVIN else { return }
                    await container.controlService.controlWindows("close", vin: vin)
                    onCommandSubmitted()
                }
            }
        )
    }

    private var tailgateButton: some View {
        CircularIconButton(
            iconName: "arrow.up.square.fill",
            title: "尾门",
            action: {
                Task {
                    guard let vin = container.vehicleService.selectedVIN else { return }
                    await container.controlService.tailgate("toggle", vin: vin)
                    onCommandSubmitted()
                }
            }
        )
    }
}

#Preview {
    QuickControlGrid(vehicleStateDisplay: nil, onCommandSubmitted: {})
        .environmentObject(AppContainer.shared)
}
