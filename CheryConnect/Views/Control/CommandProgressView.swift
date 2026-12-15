import SwiftUI

// MARK: - CommandProgressView

/// Full / half-sheet that mirrors `ControlService.status` and shows a human-readable progress UI.
struct CommandProgressView: View {

    @EnvironmentObject var container: AppContainer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    statusIcon
                    statusText
                    secondaryText
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.large)
                        .tint(statusColor.opacity(isBusy ? 1.0 : 0))
                }
                .padding(24)
            }
            .navigationTitle("车控指令")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        container.controlService.resetStatus()
                        dismiss()
                    }
                    .disabled(isBusy)
                }
            }
        }
        .interactiveDismissDisabled(isBusy)
    }

    // MARK: - Derived

    private var status: ControlService.SubmitStatus {
        container.controlService.status
    }

    private var isBusy: Bool {
        switch status {
        case .submitting, .accepted, .executing:
            return true
        default:
            return false
        }
    }

    private var statusIcon: some View {
        let iconName: String
        let color: Color
        switch status {
        case .submitting:
            iconName = "arrow.up.circle.fill"
            color = .blue
        case .accepted:
            iconName = "checkmark.circle.fill"
            color = .blue
        case .executing:
            iconName = "car.fill"
            color = .blue
        case .succeeded:
            iconName = "checkmark.circle.fill"
            color = Color(red: 0.18, green: 0.68, blue: 0.32)
        case .failed:
            iconName = "xmark.circle.fill"
            color = .red
        case .uncertain:
            iconName = "exclamationmark.circle.fill"
            color = .orange
        case .idle:
            iconName = "circle"
            color = .secondary
        }

        return Image(systemName: iconName)
            .font(.system(size: 64, weight: .medium))
            .foregroundColor(color)
            .animation(.easeInOut(duration: 0.25), value: status)
    }

    private var statusText: some View {
        let text: String
        switch status {
        case .submitting:    text = "正在提交..."
        case .accepted:      text = "已受理，等待车辆执行..."
        case .executing:     text = "正在执行中..."
        case .succeeded:     text = "执行成功"
        case .failed:        text = "执行失败"
        case .uncertain:     text = "结果未知"
        case .idle:          text = "等待指令"
        }

        return Text(text)
            .font(.system(size: 20, weight: .semibold))
            .foregroundColor(.primary)
    }

    private var secondaryText: some View {
        let text: String?
        switch status {
        case .accepted(let ticket),
             .executing(let ticket),
             .succeeded(let ticket):
            text = "工单号: \(ticket.id)"
        case .failed(_, let message):
            text = message
        case .uncertain(let ticket):
            text = "请稍后查看车辆实际状态 (工单: \(ticket.id))"
        default:
            text = nil
        }

        return Group {
            if let text = text {
                Text(text)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var statusColor: Color {
        switch status {
        case .submitting, .accepted, .executing:
            return .blue
        case .succeeded:
            return Color(red: 0.18, green: 0.68, blue: 0.32)
        case .failed:
            return .red
        case .uncertain:
            return .orange
        case .idle:
            return .secondary
        }
    }
}

// MARK: - CommandTicket placeholder resolution

// ControlService already uses CommandTicket from CheryVehicleSDK — no local def needed.

#Preview {
    CommandProgressView()
        .environmentObject(AppContainer.shared)
}
