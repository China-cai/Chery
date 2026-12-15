import SwiftUI

// MARK: - HomeView

/// Main dashboard after login. Contains vehicle card, quick actions and supplementary cards.
struct HomeView: View {

    @EnvironmentObject var container: AppContainer
    @State private var showingControlSheet = false
    @State private var showingMapSheet = false

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 16) {
                    GradientTopBar()
                        .frame(height: 120)

                    VehicleCardView(
                        stateDisplay: container.vehicleService.currentState,
                        vehicle: currentVehicle
                    )

                    QuickControlGrid(
                        vehicleStateDisplay: container.vehicleService.currentState,
                        onCommandSubmitted: { showingControlSheet = true }
                    )

                    TemperatureCardView(stateDisplay: container.vehicleService.currentState)

                    LocationCardView(
                        stateDisplay: container.vehicleService.currentState,
                        onTap: { showingMapSheet = true }
                    )

                    HStack(spacing: 12) {
                        featureEntryButton(
                            icon: "calendar",
                            title: "预约出行",
                            color: Color.blue
                        ) {
                            // TODO: navigate to reservation
                        }

                        featureEntryButton(
                            icon: "bolt.fill",
                            title: "能源管理",
                            color: Color.orange
                        ) {
                            // TODO: navigate to energy
                        }
                    }
                    .padding(.horizontal, 4)

                    // Bottom spacer
                    Color.clear.frame(height: 20)
                }
                .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .refreshable {
                Task { await container.vehicleService.refreshAll() }
            }
            .onAppear {
                Task { await container.vehicleService.refreshAll() }
            }
            .sheet(isPresented: $showingControlSheet) {
                CommandProgressView()
                    .environmentObject(container)
            }
            .sheet(isPresented: $showingMapSheet) {
                VehicleMapView(stateDisplay: container.vehicleService.currentState)
            }
        }
    }

    private var currentVehicle: DisplayVehicle? {
        guard let vin = container.vehicleService.selectedVIN else { return nil }
        return container.vehicleService.vehicles.first { $0.vin == vin }
    }

    private func featureEntryButton(
        icon: String,
        title: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.12))
                    .cornerRadius(10)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                    Text("更多功能 →")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppContainer.shared)
}
