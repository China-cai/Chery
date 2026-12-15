import SwiftUI
import MapKit

private struct LocationPin: Identifiable {
    let id: UUID
    let coordinate: CLLocationCoordinate2D
}

// MARK: - VehicleMapView

/// Map sheet showing the vehicle's last reported location. Falls back to a placeholder when coordinates are missing.
struct VehicleMapView: View {

    let stateDisplay: VehicleStateDisplay?

    @Environment(\.dismiss) private var dismiss
    @State private var region: MKCoordinateRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 22.5431, longitude: 114.0579), // Shenzhen default
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                if let location = vehicleLocation {
                    Map(coordinateRegion: $region, annotationItems: [LocationPin(id: UUID(), coordinate: location)]) { pin in
                        MapAnnotation(coordinate: pin.coordinate) {
                            VehiclePin()
                        }
                    }
                    .onAppear {
                        region = MKCoordinateRegion(
                            center: location,
                            span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
                        )
                    }
                } else {
                    placeholderView
                }

                if let location = vehicleLocation {
                    VStack(spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("车辆位置")
                                    .font(.system(size: 14, weight: .semibold))
                                Text(String(format: "%.5f, %.5f", location.latitude, location.longitude))
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                        .padding(16)
                    }
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    .padding(20)
                }
            }
            .navigationTitle("车辆位置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    // MARK: - Helpers

    private var vehicleLocation: CLLocationCoordinate2D? {
        guard let lat = stateDisplay?.latitude,
              let lon = stateDisplay?.longitude,
              lat != 0, lon != 0 else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    private var placeholderView: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "map.slash")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.6))

                Text("暂无定位数据")
                    .font(.system(size: 16, weight: .semibold))

                Text("车辆未上报最新位置，请稍后再试。")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}

// MARK: - VehiclePin

private struct VehiclePin: View {
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.18, green: 0.68, blue: 0.32))
                    .frame(width: 44, height: 44)
                    .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)

                Image(systemName: "car.fill")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
            }

            Image(systemName: "triangle.fill")
                .font(.system(size: 10))
                .foregroundColor(Color(red: 0.18, green: 0.68, blue: 0.32))
                .rotationEffect(.degrees(180))
                .offset(y: -2)
        }
    }
}

#Preview {
    VehicleMapView(stateDisplay: nil)
}
