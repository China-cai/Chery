import Foundation

// MARK: - Vehicle State Display (Parse raw JSON from SDK)

struct VehicleStateDisplay: Equatable {
    // Lock
    var doorLock: Bool?            // nil=unknown, true=locked, false=unlocked
    var trunkOpen: Bool?
    var doorOpen: Bool             // any door open (raw has multiple)

    // Powertrain
    var engineOn: Bool?
    var airOn: Bool?

    // Energy
    var fuelPercent: Double?
    var electricPercent: Double?
    var fuelRemainingRange: Double?     // km
    var electricRemainingRange: Double?  // km
    var wltcTotalRange: Double?          // km
    var odometerKm: Double?

    // Windows
    var anyWindowOpen: Bool

    // Location
    var latitude: Double?
    var longitude: Double?

    // Temperature (if available)
    var insideTempC: Double?
    var outsideTempC: Double?

    // Timestamp
    var dataTimestamp: Date?
    var isOnline: Bool

    // Raw pass-through for debug
    var raw: JSON

    // MARK: - Init from SDK JSON object

    init(raw: JSON) {
        self.raw = raw

        // Door lock: 0=locked, 1=unlocked (NTSP/DTSP)
        if let lockVal = raw["doorLock"].number {
            self.doorLock = lockVal == 0
        }
        // STSP path: 1=locked, 2=unlocked
        if let stspLock = raw["stspRawDoorLock"].number {
            self.doorLock = stspLock == 1
        }

        // Engine
        if let engineVal = raw["engineState"].number {
            self.engineOn = engineVal == 1
        }

        // Air
        if let airVal = raw["airState"].number {
            self.airOn = airVal == 0
        }

        // Fuel / energy — try multiple known keys
        let fuelRange = Self.firstDouble(in: raw, keys: ["mileageSurplusFuel", "fuelMileage"])
        let elecRange = Self.firstDouble(in: raw, keys: ["electricitymileage", "electricEnduranceMileage"])
        self.fuelPercent = Self.firstDouble(in: raw, keys: ["oilSurplus", "fuelSurplus"])
        self.electricPercent = Self.firstDouble(in: raw, keys: ["electricitySurplus", "soc"])
        self.fuelRemainingRange = fuelRange
        self.electricRemainingRange = elecRange
        self.odometerKm = Self.firstDouble(in: raw, keys: ["odometer", "mileage"])

        // WLTC total — use local vars, not self (init ordering)
        if let fuel = fuelRange, let elec = elecRange {
            self.wltcTotalRange = fuel + elec
        } else {
            self.wltcTotalRange = elecRange ?? fuelRange
        }

        // Windows — check known window fields
        let windowKeys = ["leftFrontWindow", "rightFrontWindow", "leftBackWindow", "rightBackWindow"]
        self.anyWindowOpen = windowKeys.contains { key in
            if let v = raw[key].number { return v == 1 || v == 2 }
            return raw[key].text == "1" || raw[key].text == "2"
        }

        // Doors open
        let doorKeys = ["frontLeftDoor", "frontRightDoor", "rearLeftDoor", "rearRightDoor", "backDoor"]
        self.doorOpen = doorKeys.contains { key in
            if let v = raw[key].number { return v == 1 }
            return raw[key].text == "1"
        }

        // Location
        self.latitude = raw["lat"].number
        self.longitude = raw["lon"].number

        // Temperature
        self.insideTempC = raw["insideTemp"].number
        self.outsideTempC = raw["outsideTemp"].number

        // Timestamp (SDK may send ms since epoch)
        if let ts = raw["time"].number {
            self.dataTimestamp = Date(timeIntervalSince1970: ts / 1000.0)
        }

        // Online status (best guess from uploadTime/time)
        let uploadTime = raw["uploadTime"].number ?? raw["time"].number ?? 0
        let secondsAgo = Date().timeIntervalSince1970 - uploadTime / 1000.0
        self.isOnline = secondsAgo < 300
    }

    /// Try each key in order; return first numeric value found.
    private static func firstDouble(in raw: JSON, keys: [String]) -> Double? {
        for key in keys {
            if let v = raw[key].number { return v }
        }
        return nil
    }

    // MARK: - Derived

    var lockStatusText: String {
        guard let lock = doorLock else { return "状态未知" }
        return lock ? "已锁车" : "未锁车"
    }

    var lockIconName: String {
        doorLock == true ? "lock.fill" : "lock.open.fill"
    }
}
