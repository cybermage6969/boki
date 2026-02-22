import SwiftUI
import AppKit

@main
struct BokiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We use Settings scene so SwiftUI doesn't create a default window.
        // The actual settings window is managed by AppDelegate via NSWindowController.
        Settings {
            EmptyView()
        }
    }
}
