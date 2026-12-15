import Foundation

// MARK: - Command Actions Enum

enum CommandAction: String, CaseIterable, Identifiable {
    case lock = "lock"
    case unlock = "unlock"
    case findCar = "find_car"
    case windowsClose = "window_close"
    case windowsOpen = "window_open"
    case windowsVent = "window_vent"
    case tailgateOpen = "tailgate_open"
    case tailgateClose = "tailgate_close"
    case engineStart = "engine_start"
    case engineStop = "engine_stop"
    case airOn = "air_on"
    case airOff = "air_off"
    case sunroofOpen = "sunroof_open"
    case sunroofClose = "sunroof_close"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lock: return "锁车"
        case .unlock: return "解锁"
        case .findCar: return "闪灯鸣笛"
        case .windowsClose: return "关窗"
        case .windowsOpen: return "开窗"
        case .windowsVent: return "通风"
        case .tailgateOpen: return "开尾门"
        case .tailgateClose: return "关尾门"
        case .engineStart: return "启动"
        case .engineStop: return "熄火"
        case .airOn: return "开空调"
        case .airOff: return "关空调"
        case .sunroofOpen: return "开天窗"
        case .sunroofClose: return "关天窗"
        }
    }

    var sfSymbol: String {
        switch self {
        case .lock: return "lock.fill"
        case .unlock: return "lock.open.fill"
        case .findCar: return "speaker.wave.2.fill"
        case .windowsClose, .windowsOpen, .windowsVent: return "rectangle.split.2x1.fill"
        case .tailgateOpen, .tailgateClose: return "arrow.up.square.fill"
        case .engineStart, .engineStop: return "engine.combustion.fill"
        case .airOn, .airOff: return "snowflake"
        case .sunroofOpen, .sunroofClose: return "sun.max.fill"
        }
    }
}
