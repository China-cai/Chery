import SwiftUI

// MARK: - LocationCardView

/// Horizontal card showing online status, address and a map thumbnail placeholder.
struct LocationCardView: View {

    let stateDisplay: VehicleStateDisplay?
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Left: status + address
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(stateDisplay?.isOnline == true
                                ? Color(red: 0.18, green: 0.68, blue: 0.32)
                                : Color.secondary.opacity(0.6))
                            .frame(width: 8, height: 8)
                        Text(stateDisplay?.isOnline == true ? "车辆在线" : "车辆离线")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(stateDisplay?.isOnline == true
                                ? Color(red: 0.18, green: 0.68, blue: 0.32)
                                : .secondary)
                    }

                    Text(addressText)
                        .font(.system(size: 13))
                        .foregroundColor(.primary.opacity(0.75))
                        .lineLimit(1)
                        .truncationMode(.tail)

                    HStack(spacing: 4) {
                        Text("查看详情")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // Right: map thumbnail placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(.systemGray5))
                        .frame(width: 90, height: 70)

                    Image(systemName: "map")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.7))

                    // Pin
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color.red)
                        .offset(x: -20, y: -10)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.6))
            }
            .roundedCard()
        }
        .buttonStyle(.plain)
    }

    private var addressText: String {
        if stateDisplay?.latitude != nil, stateDisplay?.longitude != nil {
            // In production you would reverse-geocode here.
            return "点击查看精确位置"
        }
        return "暂无定位数据"
    }
}

#Preview {
    LocationCardView(stateDisplay: nil, onTap: {})
}
