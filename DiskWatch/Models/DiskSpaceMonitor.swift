import Foundation
import AppKit
import UserNotifications

class DiskSpaceMonitor: ObservableObject {
    @Published var freeSpaceGB: Double = 0
    @Published var totalSpaceGB: Double = 0
    @Published var warningShown: Bool = false

    private var timer: Timer?
    private let config = ConfigManager.shared

    var menuBarTitle: String {
        let icon = freeSpaceGB < config.thresholdGB ? "⚠️" : "💾"
        return "\(icon) \(String(format: "%.1f", freeSpaceGB)) GB"
    }

    var diskPath: String {
        config.diskPath
    }

    var thresholdGB: Double {
        get { config.thresholdGB }
        set {
            config.thresholdGB = newValue
            warningShown = false
            checkDiskSpace()
        }
    }

    var checkIntervalSeconds: Double {
        get { config.checkIntervalSeconds }
        set {
            config.checkIntervalSeconds = newValue
            restartTimer()
        }
    }

    init() {
        checkDiskSpace()
        startTimer()
    }

    deinit {
        timer?.invalidate()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: config.checkIntervalSeconds, repeats: true) { [weak self] _ in
            self?.checkDiskSpace()
        }
    }

    private func restartTimer() {
        timer?.invalidate()
        startTimer()
    }

    func checkDiskSpace() {
        do {
            let url = URL(fileURLWithPath: config.diskPath)
            let resourceValues = try url.resourceValues(forKeys: [
                .volumeAvailableCapacityForImportantUsageKey,
                .volumeTotalCapacityKey
            ])

            if let freeSpace = resourceValues.volumeAvailableCapacityForImportantUsage {
                freeSpaceGB = Double(freeSpace) / 1_000_000_000  // decimal GB to match macOS
            }

            if let totalSpace = resourceValues.volumeTotalCapacity {
                totalSpaceGB = Double(totalSpace) / 1_000_000_000  // decimal GB to match macOS
            }

            // Check threshold and show warning
            if freeSpaceGB < config.thresholdGB {
                if !warningShown {
                    warningShown = true
                    showWarningAlert()
                }
            } else {
                warningShown = false
            }
        } catch {
            print("Error getting disk space: \(error)")
        }
    }

    func checkNow() {
        warningShown = false
        checkDiskSpace()

        if freeSpaceGB >= config.thresholdGB {
            showNotification(title: "DiskWatch", message: "Disk space OK: \(String(format: "%.1f", freeSpaceGB)) GB free")
        }
    }

    private func showWarningAlert() {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.messageText = "⚠️ Low Disk Space Warning"
            alert.informativeText = "Free disk space is \(String(format: "%.1f", self.freeSpaceGB)) GB, which is below your threshold of \(String(format: "%.0f", self.config.thresholdGB)) GB.\n\nPlease free up some space!"
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }

    private func showNotification(title: String, message: String) {
        let center = UNUserNotificationCenter.current()

        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = title
            content.body = message
            content.sound = .default

            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
            center.add(request)
        }
    }

    func promptForThreshold() {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.messageText = "Set Threshold"
            alert.informativeText = "Enter disk space threshold in GB:"
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.addButton(withTitle: "Cancel")

            let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 100, height: 24))
            input.stringValue = String(format: "%.0f", self.config.thresholdGB)
            alert.accessoryView = input

            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                if let newThreshold = Double(input.stringValue), newThreshold > 0 {
                    self.thresholdGB = newThreshold
                    self.showNotification(title: "DiskWatch", message: "Threshold set to \(String(format: "%.0f", newThreshold)) GB")
                }
            }
        }
    }
}
