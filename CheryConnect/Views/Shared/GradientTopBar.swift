import SwiftUI

// MARK: - GradientTopBar

/// Green gradient top bar with vehicle selector, connection status and bell/settings icons.
struct GradientTopBar: View {

    @EnvironmentObject var container: AppContainer
    @State private var showingVehiclePicker = false

    private var currentVehicle: DisplayVehicle? {
        guard let vin = container.vehicleService.selectedVIN else { return nil }
        return container.vehicleService.vehicles.first { $0.vin == vin }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.68, blue: 0.32),
                    Color(red: 0.10, green: 0.48, blue: 0.22)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(spacing: 12) {
                // Vehicle selector button
                Button {
                    showingVehiclePicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(currentVehicle?.name ?? "未选择车辆")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                    }
                }

                Spacer()

                // Connection status dot + text
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.white.opacity(container.vehicleService.currentState?.isOnline == true ? 1.0 : 0.5))
                        .frame(width: 6, height: 6)

                    Text(container.vehicleService.currentState?.isOnline == true ? "已连接" : "未连接")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                // Bell icon
                Button {
                    // TODO: notifications
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }

                // Settings icon
                Button {
                    // TODO: settings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(height: 120)
        .sheet(isPresented: $showingVehiclePicker) {
            VehiclePickerSheet()
                .environmentObject(container)
        }
    }
}

// MARK: - VehiclePickerSheet

private struct VehiclePickerSheet: View {

    @EnvironmentObject var container: AppContainer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(container.vehicleService.vehicles) { vehicle in
                Button {
                    container.vehicleService.selectVehicle(vehicle.vin)
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vehicle.name)
                                .font(.system(size: 16, weight: .semibold))
                            Text(vehicle.plateNumber ?? vehicle.platformName)
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if vehicle.vin == container.vehicleService.selectedVIN {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color(red: 0.18, green: 0.68, blue: 0.32))
                        }
                    }
                }
            }
            .navigationTitle("选择车辆")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
}
