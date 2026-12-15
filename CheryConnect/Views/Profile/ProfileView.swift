import SwiftUI

// MARK: - ProfileView

/// User profile, account actions and logout.
struct ProfileView: View {

    @EnvironmentObject var container: AppContainer
    @State private var showingLogoutConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    headerCard
                    featureList
                }
                .padding(.horizontal, 16)
            }
            .scrollIndicators(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .alert("确认退出登录？", isPresented: $showingLogoutConfirm) {
                Button("取消", role: .cancel) {}
                Button("退出登录", role: .destructive) {
                    container.auth.logout()
                }
            }
        }
    }

    // MARK: - Header Card

    private var headerCard: some View {
        ZStack(alignment: .bottom) {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.68, blue: 0.32),
                    Color(red: 0.10, green: 0.48, blue: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 160)
            .cornerRadius(20)

            HStack(spacing: 16) {
                // Avatar placeholder
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 64, height: 64)

                    Image(systemName: "person.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(currentVehicleName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)

                    Text(phoneMasked)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.85))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(20)
        }
        .padding(.top, 8)
    }

    // MARK: - Feature List

    private var featureList: some View {
        VStack(spacing: 0) {
            listRow(icon: "person.text.rectangle.fill", iconColor: Color.blue, title: "账号管理", subtitle: "绑定手机、实名信息") {
                // TODO: navigate
            }

            Divider().padding(.leading, 50)

            listRow(icon: "car.2.fill", iconColor: Color(red: 0.18, green: 0.68, blue: 0.32), title: "我的车辆", subtitle: "\(container.vehicleService.vehicles.count) 辆车") {
                // TODO: navigate
            }

            Divider().padding(.leading, 50)

            listRow(icon: "map.fill", iconColor: Color.orange, title: "行程记录", subtitle: "历史行驶轨迹") {
                // TODO: navigate
            }

            Divider().padding(.leading, 50)

            listRow(icon: "chart.bar.fill", iconColor: Color.purple, title: "能耗统计", subtitle: "充电 / 加油数据") {
                // TODO: navigate
            }

            Divider().padding(.leading, 50)

            listRow(icon: "gearshape.fill", iconColor: Color.secondary, title: "设置", subtitle: "通用、隐私、通知") {
                // TODO: navigate
            }
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    // MARK: - Row

    private func listRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(iconColor)
                    .frame(width: 28, height: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.6))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Logout Button

    private var logoutButton: some View {
        Button {
            showingLogoutConfirm = true
        } label: {
            Text("退出登录")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
    }

    // MARK: - Computed

    private var currentVehicleName: String {
        guard let vin = container.vehicleService.selectedVIN,
              let vehicle = container.vehicleService.vehicles.first(where: { $0.vin == vin }) else {
            return "未选择车辆"
        }
        return vehicle.name
    }

    private var phoneMasked: String {
        // SessionStore does not expose the raw phone publicly; show a generic placeholder.
        return "已登录账号"
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppContainer.shared)
}
