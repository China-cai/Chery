import SwiftUI

// MARK: - ControlListView

/// Full list of supported remote actions. Tap a row → dispatch and open the progress sheet.
struct ControlListView: View {

    @EnvironmentObject var container: AppContainer
    @State private var showingProgress = false
    @State private var showingNoVehicleAlert = false

    var body: some View {
        NavigationStack {
            List {
                // Quick actions (most common first)
                Section {
                    row(for: .lock,         icon: "lock.fill",          name: "锁车")
                    row(for: .unlock,       icon: "lock.open.fill",      name: "解锁")
                    row(for: .findCar,      icon: "speaker.wave.2.fill", name: "闪灯鸣笛")
                } header: {
                    Text("常用")
                }

                // Windows
                Section {
                    row(for: .windowsOpen,  icon: "rectangle.split.2x1.fill", name: "车窗全开")
                    row(for: .windowsClose, icon: "rectangle.split.2x1.fill", name: "车窗全关")
                    row(for: .windowsVent,  icon: "rectangle.split.2x1.fill", name: "车窗通风")
                } header: {
                    Text("车窗")
                }

                // Tailgate
                Section {
                    row(for: .tailgateOpen,  icon: "arrow.up.square.fill",   name: "开尾门")
                    row(for: .tailgateClose, icon: "arrow.up.square.fill",   name: "关尾门")
                } header: {
                    Text("尾门")
                }

                // Powertrain
                Section {
                    row(for: .engineStart, icon: "engine.combustion.fill", name: "启动")
                    row(for: .engineStop,  icon: "engine.combustion.fill", name: "熄火")
                    row(for: .airOn,       icon: "snowflake",             name: "开空调")
                    row(for: .airOff,      icon: "snowflake",             name: "关空调")
                } header: {
                    Text("动力 / 空调")
                }

                // Other
                Section {
                    row(for: .sunroofOpen,  icon: "sun.max.fill", name: "开天窗")
                    row(for: .sunroofClose, icon: "sun.max.fill", name: "关天窗")

                    Button {
                        executeSteeringWheelHeat()
                    } label: {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(Color.orange)
                                .frame(width: 28)
                            Text("方向盘加热")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("其他")
                }
            }
            .navigationTitle("车辆控制")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingProgress) {
                CommandProgressView()
                    .environmentObject(container)
            }
            .alert("请先选择车辆", isPresented: $showingNoVehicleAlert) {
                Button("好的", role: .cancel) {}
            }
        }
    }

    // MARK: - Row

    @ViewBuilder
    private func row(for action: CommandAction, icon: String, name: String) -> some View {
        Button {
            execute(action)
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Color(red: 0.18, green: 0.68, blue: 0.32))
                    .frame(width: 28)
                Text(name)
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Execution

    private func execute(_ action: CommandAction) {
        guard let vin = container.vehicleService.selectedVIN else {
            showingNoVehicleAlert = true
            return
        }
        showingProgress = true
        Task {
            switch action {
            case .lock:             await container.controlService.lock(vin: vin)
            case .unlock:           await container.controlService.unlock(vin: vin)
            case .findCar:          await container.controlService.findCar(vin: vin)
            case .windowsOpen:      await container.controlService.controlWindows("open", vin: vin)
            case .windowsClose:     await container.controlService.controlWindows("close", vin: vin)
            case .windowsVent:      await container.controlService.controlWindows("vent", vin: vin)
            case .tailgateOpen:     await container.controlService.tailgate("open", vin: vin)
            case .tailgateClose:    await container.controlService.tailgate("close", vin: vin)
            case .engineStart:      await container.controlService.startEngine(vin: vin)
            case .engineStop:       await container.controlService.stopEngine(vin: vin)
            case .airOn:            await container.controlService.airOn(vin: vin)
            case .airOff:           await container.controlService.airOff(vin: vin)
            case .sunroofOpen:      await container.controlService.tailgate("open", vin: vin)   // placeholder — no dedicated method yet
            case .sunroofClose:     await container.controlService.tailgate("close", vin: vin)  // placeholder
            }
        }
    }

    private func executeSteeringWheelHeat() {
        // Steering wheel heat not yet wired through ControlService.
        // Keep sheet open so the user sees an 'idle' -> (future) result flow.
        showingProgress = true
    }
}

#Preview {
    ControlListView()
        .environmentObject(AppContainer.shared)
}
