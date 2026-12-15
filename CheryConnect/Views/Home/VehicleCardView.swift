import SwiftUI

// MARK: - VehicleCardView

/// Large summary card showing remaining range, fuel/electric split and lock status.
struct VehicleCardView: View {

    let stateDisplay: VehicleStateDisplay?
    let vehicle: DisplayVehicle?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top row: WLTC label + KM + lock status
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("WLTC 续航")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("KM")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))
                }

                Spacer()

                HStack(spacing: 6) {
                    Image(systemName: stateDisplay?.lockIconName ?? "lock.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(stateDisplay?.doorLock == false ? .orange : Color(red: 0.18, green: 0.68, blue: 0.32))
                    Text(stateDisplay?.lockStatusText ?? "--")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(stateDisplay?.doorLock == false ? .orange : Color(red: 0.18, green: 0.68, blue: 0.32))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    (stateDisplay?.doorLock == false ? Color.orange : Color(red: 0.18, green: 0.68, blue: 0.32))
                        .opacity(0.1)
                )
                .cornerRadius(12)
            }

            // Big WLTC number
            Text(rangeText)
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.12, green: 0.45, blue: 0.22))

            // Split row: oil + separator + electric
            HStack(spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.orange)
                    Text("油 \(fuelText)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.primary.opacity(0.85))
                }

                Rectangle()
                    .fill(Color.black.opacity(0.08))
                    .frame(width: 1, height: 16)

                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.18, green: 0.68, blue: 0.32))
                    Text("电 \(electricText)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.primary.opacity(0.85))
                }

                Spacer()
            }

            // Vehicle image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.92, green: 0.97, blue: 0.93),
                                Color.white
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                Image(systemName: "car.fill")
                    .font(.system(size: 72, weight: .medium))
                    .foregroundColor(Color(red: 0.18, green: 0.68, blue: 0.32).opacity(0.55))
            }
            .frame(height: 140)
            .overlay(
                HStack {
                    Spacer()
                    if let name = vehicle?.name {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(red: 0.12, green: 0.45, blue: 0.22))
                            if let plate = vehicle?.plateNumber {
                                Text(plate)
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(12)
                    }
                }
            )

            // Bottom info row
            HStack {
                Text("最后上线: \(relativeTimestamp)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                Spacer()

                HStack(spacing: 4) {
                    Circle()
                        .fill(Color(red: 0.18, green: 0.68, blue: 0.32))
                        .frame(width: 6, height: 6)
                    Text(stateDisplay?.isOnline == true ? "在线" : "离线")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(stateDisplay?.isOnline == true
                            ? Color(red: 0.18, green: 0.68, blue: 0.32)
                            : .secondary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    (stateDisplay?.isOnline == true ? Color(red: 0.18, green: 0.68, blue: 0.32) : Color.secondary)
                        .opacity(0.1)
                )
                .cornerRadius(8)
            }
        }
        .roundedCard()
    }

    // MARK: - Computed Texts

    private var rangeText: String {
        if let range = stateDisplay?.wltcTotalRange {
            return String(format: "%.0f", range)
        }
        return "--"
    }

    private var fuelText: String {
        if let fuel = stateDisplay?.fuelRemainingRange {
            return String(format: "%.0fkm", fuel)
        }
        return "--"
    }

    private var electricText: String {
        if let elec = stateDisplay?.electricRemainingRange {
            return String(format: "%.0fkm", elec)
        }
        return "--"
    }

    private var relativeTimestamp: String {
        guard let date = stateDisplay?.dataTimestamp else { return "--" }
        let interval = Date().timeIntervalSince(date)
        if interval < 60 { return "刚刚" }
        if interval < 3600 { return "\(Int(interval / 60))分钟前" }
        if interval < 86400 { return "\(Int(interval / 3600))小时前" }
        return "\(Int(interval / 86400))天前"
    }
}

#Preview {
    VehicleCardView(
        stateDisplay: VehicleStateDisplay(raw: .object([:])),
        vehicle: nil
    )
}
