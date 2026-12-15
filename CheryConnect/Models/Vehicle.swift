import Foundation

// MARK: - JSON Convenience Accessors

extension JSON {
    /// Extract as Double (if `.number`), or nil otherwise.
    var number: Double? {
        if case .number(let v) = self { return v }
        // Fallback: some servers may send numbers as strings
        return Double(text)
    }

    /// Extract as Bool (if `.bool`), or nil otherwise.
    var bool: Bool {
        if case .bool(let v) = self { return v }
        // Coerce common truthy string/number values
        return text == "1" || text.caseInsensitiveCompare("true") == .orderedSame || text == "on"
    }

    /// Convenience: return Double?, reading from either `.number` or text parsing.
    var doubleValue: Double? { number }
}

// MARK: - Vehicle Display Model

struct DisplayVehicle: Identifiable, Equatable {
    let id: String
    let vin: String
    let name: String
    let modelCode: String?
    let platform: Int            // 0=NTSP, 1=DTSP, 2=STSP
    let plateNumber: String?
    let isPrimary: Bool

    var platformName: String {
        switch platform {
        case 0: return "NTSP"
        case 1: return "DTSP"
        case 2: return "STSP"
        default: return "Unknown"
        }
    }

    /// Construct from a raw SDK JSON (object).
    init(raw: JSON) {
        self.vin = raw["vin"].text
        self.id = self.vin
        self.name = raw["seriesName"].text
            ?? raw["carName"].text
            ?? raw["modelName"].text
            ?? "未知车辆"
        self.modelCode = raw["modelCode"].text.isEmpty ? nil : raw["modelCode"].text
        self.platform = Int(raw["platform"].number ?? 0)
        self.plateNumber = raw["plateNumber"].text.isEmpty ? nil : raw["plateNumber"].text
        self.isPrimary = raw["primary"].bool
    }
}
