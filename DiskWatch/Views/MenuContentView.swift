import SwiftUI

struct MenuContentView: View {
    @ObservedObject var monitor: DiskSpaceMonitor

    var body: some View {
        Text("Free: \(String(format: "%.1f", monitor.freeSpaceGB)) GB / \(String(format: "%.1f", monitor.totalSpaceGB)) GB")

        Divider()

        Text("Threshold: \(String(format: "%.0f", monitor.thresholdGB)) GB")

        Button("Set Threshold...") {
            monitor.promptForThreshold()
        }

        Divider()

        Button("Check Now") {
            monitor.checkNow()
        }

        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
