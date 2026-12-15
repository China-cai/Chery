import Foundation

// MARK: - App Error

enum AppError: LocalizedError {
    case networkFailed
    case authenticationRequired
    case invalidPhoneNumber
    case invalidPassword
    case invalidSMSCode
    case vehicleSelectionRequired
    case businessError(code: String, message: String)
    case commandTimeout
    case commandUncertain
    case noData
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .networkFailed: return "网络连接失败，请检查网络"
        case .authenticationRequired: return "请先登录"
        case .invalidPhoneNumber: return "请输入正确的手机号"
        case .invalidPassword: return "密码至少6位"
        case .invalidSMSCode: return "验证码格式错误"
        case .vehicleSelectionRequired: return "请先选择车辆"
        case .businessError(let code, let message): return "[\(code)] \(message.isEmpty ? "服务端返回错误" : message)"
        case .commandTimeout: return "车控请求超时"
        case .commandUncertain: return "车控结果未知，请查看车辆实际状态"
        case .noData: return "暂无数据"
        case .unknown(let msg): return msg
        }
    }

    /// Map SDK errors to application-level errors.
    static func fromCheryError(_ error: CheryError) -> AppError {
        switch error {
        case .authentication:
            return .authenticationRequired
        case .transport, .http:
            return .networkFailed
        case .business(let code):
            return .businessError(code: code, message: CheryError.business(code).description)
        case .invalidInput:
            return .unknown("输入参数无效")
        case .protocolError:
            return .unknown("协议解析异常")
        case .unsupported:
            return .unknown("该功能暂不支持")
        case .busy:
            return .unknown("客户端正在执行其他操作")
        case .uncertain:
            return .commandUncertain
        case .timeout:
            return .commandTimeout
        }
    }

    static func from(_ error: Error) -> AppError {
        if let chery = error as? CheryError {
            return fromCheryError(chery)
        }
        let desc = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        return .unknown(desc)
    }
}
