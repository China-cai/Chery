import SwiftUI

// MARK: - LoginView

/// Entry authentication screen. Supports password and SMS-code login.
struct LoginView: View {

    @EnvironmentObject var container: AppContainer

    @State private var phone: String = ""
    @State private var password: String = ""
    @State private var smsCode: String = ""
    @State private var isPasswordMode: Bool = true   // false = SMS mode
    @State private var isLoading: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var smsCountdown: Int = 0
    @State private var smsTimer: Timer?

    private let phoneRegex = "^1[3-9]\\d{9}$"

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Green gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.18, green: 0.68, blue: 0.32),
                        Color(red: 0.10, green: 0.48, blue: 0.22)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header section
                    headerSection
                        .padding(.top, 60)
                        .padding(.bottom, 30)

                    Spacer()

                    // White card
                    VStack(spacing: 16) {
                        phoneField

                        modeTab

                        if isPasswordMode {
                            passwordField
                        } else {
                            smsField
                        }

                        loginButton

                        disclaimer
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 6)
                    .padding(.horizontal, 20)

                    Spacer()
                }
                .alert("错误", isPresented: $showError) {
                    Button("好的", role: .cancel) {}
                } message: {
                    Text(errorMessage)
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "car.fill")
                .font(.system(size: 56, weight: .medium))
                .foregroundColor(.white)
                .padding(20)
                .background(Color.white.opacity(0.2))
                .cornerRadius(24)

            Text("奇瑞智联")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)

            Text("远程掌控您的爱车")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.85))
        }
    }

    // MARK: - Phone

    private var phoneField: some View {
        HStack(spacing: 8) {
            Image(systemName: "iphone")
                .foregroundColor(.secondary)
            TextField("请输入手机号", text: $phone)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
                .onChange(of: phone) { newValue in
                    phone = String(newValue.filter { $0.isNumber }.prefix(11))
                }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    // MARK: - Mode Segmented

    private var modeTab: some View {
        HStack(spacing: 0) {
            Button {
                withAnimation { isPasswordMode = true }
            } label: {
                Text("密码登录")
                    .font(.system(size: 14, weight: isPasswordMode ? .semibold : .regular))
                    .foregroundColor(isPasswordMode ? Color(red: 0.18, green: 0.68, blue: 0.32) : .secondary)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(isPasswordMode ? Color(red: 0.18, green: 0.68, blue: 0.32).opacity(0.1) : Color.clear)
            }

            Button {
                withAnimation { isPasswordMode = false }
            } label: {
                Text("验证码登录")
                    .font(.system(size: 14, weight: !isPasswordMode ? .semibold : .regular))
                    .foregroundColor(!isPasswordMode ? Color(red: 0.18, green: 0.68, blue: 0.32) : .secondary)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(!isPasswordMode ? Color(red: 0.18, green: 0.68, blue: 0.32).opacity(0.1) : Color.clear)
            }
        }
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
    }

    // MARK: - Password

    private var passwordField: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .foregroundColor(.secondary)
            SecureField("请输入密码（至少 6 位）", text: $password)
                .textContentType(.password)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    // MARK: - SMS Code

    private var smsField: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "message.fill")
                    .foregroundColor(.secondary)
                TextField("6 位验证码", text: $smsCode)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .onChange(of: smsCode) { newValue in
                        smsCode = String(newValue.filter { $0.isNumber }.prefix(6))
                    }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
            .background(Color(.systemGray6))
            .cornerRadius(12)

            Button {
                sendCodeTapped()
            } label: {
                Text(smsCountdown > 0 ? "\(smsCountdown)s" : "发送验证码")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(smsCountdown > 0 ? .secondary : Color(red: 0.18, green: 0.68, blue: 0.32))
                    .frame(width: 100, height: 44)
                    .background(Color(red: 0.18, green: 0.68, blue: 0.32).opacity(smsCountdown > 0 ? 0.1 : 0.15))
                    .cornerRadius(12)
            }
            .disabled(smsCountdown > 0 || !isValidPhone(phone))
        }
    }

    // MARK: - Login Button

    private var loginButton: some View {
        Button {
            loginTapped()
        } label: {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Text(isPasswordMode ? "登 录" : "登 录 / 注 册")
                        .font(.system(size: 17, weight: .semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.18, green: 0.68, blue: 0.32),
                        Color(red: 0.10, green: 0.48, blue: 0.22)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(14)
            .shadow(color: Color(red: 0.18, green: 0.68, blue: 0.32).opacity(0.4), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }

    // MARK: - Disclaimer

    private var disclaimer: some View {
        Text("登录即代表您同意《用户协议》和《隐私政策》")
            .font(.system(size: 11))
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.top, 4)
    }

    // MARK: - Helpers

    private func isValidPhone(_ phone: String) -> Bool {
        let trimmed = phone.trimmingCharacters(in: .whitespaces)
        return trimmed.range(of: phoneRegex, options: .regularExpression) != nil
    }

    private func sendCodeTapped() {
        Task {
            do {
                try await container.auth.sendSMSCode(phone: phone)
                smsCountdown = 60
                startCountdown()
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }

    private func startCountdown() {
        smsTimer?.invalidate()
        smsTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            Task { @MainActor in
                if smsCountdown > 0 {
                    smsCountdown -= 1
                } else {
                    timer.invalidate()
                }
            }
        }
    }

    private func loginTapped() {
        Task {
            do {
                isLoading = true
                defer { isLoading = false }

                if isPasswordMode {
                    try await container.auth.loginWithPassword(phone: phone, password: password)
                } else {
                    try await container.auth.loginWithSMS(phone: phone, code: smsCode)
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AppContainer.shared)
}
