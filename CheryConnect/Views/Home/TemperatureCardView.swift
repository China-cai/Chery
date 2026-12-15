import SwiftUI

// MARK: - TemperatureCardView

/// Split card showing inside temperature on the left and (placeholder) steering wheel heat on the right.
struct TemperatureCardView: View {

    let stateDisplay: VehicleStateDisplay?

    var body: some View {
        HStack(spacing: 0) {
            // Left: inside temp
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "fan.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.blue)
                    Text("车内温度")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }

                Text(tempText)
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)

                Text("车外 \(outsideTempText)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Divider
            Rectangle()
                .fill(Color.black.opacity(0.06))
                .frame(width: 1, height: 80)
                .padding(.horizontal, 16)

            // Right: steering wheel heat placeholder
            VStack(alignment: .trailing, spacing: 8) {
                HStack(spacing: 6) {
                    Text("方向盘加热")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.orange)
                }

                HStack(spacing: 4) {
                    Image(systemName: "minus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                    Text("--")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(Color.orange)
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.secondary)
                }

                Text("点击控制")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .roundedCard()
    }

    private var tempText: String {
        if let t = stateDisplay?.insideTempC {
            return String(format: "%.1f°", t)
        }
        return "--°"
    }

    private var outsideTempText: String {
        if let t = stateDisplay?.outsideTempC {
            return String(format: "%.1f°", t)
        }
        return "--°"
    }
}

#Preview {
    TemperatureCardView(stateDisplay: nil)
}
