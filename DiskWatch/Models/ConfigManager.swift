import Foundation

class ConfigManager {
    static let shared = ConfigManager()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let thresholdGB = "thresholdGB"
        static let checkIntervalSeconds = "checkIntervalSeconds"
        static let diskPath = "diskPath"
    }

    var thresholdGB: Double {
        get {
            let value = defaults.double(forKey: Keys.thresholdGB)
            return value > 0 ? value : 20.0  // Default: 20 GB
        }
        set {
            defaults.set(newValue, forKey: Keys.thresholdGB)
        }
    }

    var checkIntervalSeconds: Double {
        get {
            let value = defaults.double(forKey: Keys.checkIntervalSeconds)
            return value > 0 ? value : 60.0  // Default: 60 seconds
        }
        set {
            defaults.set(newValue, forKey: Keys.checkIntervalSeconds)
        }
    }

    var diskPath: String {
        get {
            defaults.string(forKey: Keys.diskPath) ?? "/"
        }
        set {
            defaults.set(newValue, forKey: Keys.diskPath)
        }
    }

    private init() {}
}
