import SwiftUI

@main
struct DiskWatchApp: App {
    @StateObject private var monitor = DiskSpaceMonitor()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(monitor: monitor)
        } label: {
            Text(monitor.menuBarTitle)
        }
    }
}
