import AppKit
import SwiftUI
import ScreenCaptureKit

/// Shows a fullscreen semi-transparent overlay on all screens.
/// User drags a selection box; the selected region is captured and returned via callback.
@MainActor
final class ScreenRegionSelector: NSObject {

    private var windows: [OverlayWindow] = []
    private var completion: ((NSImage?) -> Void)?
    private var previousApp: NSRunningApplication?

    func start(completion: @escaping (NSImage?) -> Void) {
        self.completion = completion
        previousApp = NSWorkspace.shared.frontmostApplication
        showOverlayWindows()
    }

    // MARK: - Overlay windows

    private func showOverlayWindows() {
        for screen in NSScreen.screens {
            let window = makeOverlayWindow(for: screen)
            windows.append(window)
        }
        windows.first?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeOverlayWindow(for screen: NSScreen) -> OverlayWindow {
        let window = OverlayWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.screenSaverWindow)))
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.onEscape = { [weak self] in self?.cancel() }

        let selectorView = RegionSelectorView(
            onSelect: { [weak self] screenRect in
                self?.handleSelection(screenRect: screenRect)
            },
            onCancel: { [weak self] in
                self?.cancel()
            }
        )
        window.contentView = NSHostingView(rootView: selectorView)

        if !windows.isEmpty {
            window.orderFrontRegardless()
        }
        return window
    }

    // MARK: - Region capture

    /// screenRect: Quartz global coordinates (Y-down, origin at main screen top-left)
    private func handleSelection(screenRect: CGRect) {
        removeOverlayWindows()

        Task {
            // Wait for overlay to disappear from screen compositor
            try? await Task.sleep(nanoseconds: 150_000_000) // 150ms

            let image = await captureScreenRegion(screenRect)
            await MainActor.run {
                self.restoreFocus()
                self.completion?(image)
                self.completion = nil
            }
        }
    }

    private func captureScreenRegion(_ rect: CGRect) async -> NSImage? {
        return await captureWithSCScreenshotManager(rect)
    }

    private func captureWithSCScreenshotManager(_ rect: CGRect) async -> NSImage? {
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)

            guard let display = content.displays.first(where: {
                CGDisplayBounds($0.displayID).contains(CGPoint(x: rect.midX, y: rect.midY))
            }) ?? content.displays.first else { return nil }

            let displayBounds = CGDisplayBounds(display.displayID)
            let displayLocalRect = CGRect(
                x: rect.origin.x - displayBounds.origin.x,
                y: rect.origin.y - displayBounds.origin.y,
                width:  rect.width,
                height: rect.height
            )

            let scale: CGFloat = NSScreen.screens.first(where: {
                ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID) == display.displayID
            })?.backingScaleFactor ?? 2.0

            let filter = SCContentFilter(display: display, excludingWindows: [])
            let config = SCStreamConfiguration()
            config.sourceRect = displayLocalRect
            config.width  = Int(rect.width  * scale)
            config.height = Int(rect.height * scale)
            config.scalesToFit = false

            let cgImage = try await SCScreenshotManager.captureImage(
                contentFilter: filter,
                configuration: config
            )
            return NSImage(cgImage: cgImage, size: rect.size)
        } catch {
            return nil
        }
    }

    // MARK: - Cleanup

    private func cancel() {
        removeOverlayWindows()
        restoreFocus()
        completion?(nil)
        completion = nil
    }

    private func restoreFocus() {
        previousApp?.activate()
        previousApp = nil
    }

    private func removeOverlayWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }
}

// MARK: - Custom window: canBecomeKey + keyDown for ESC

private final class OverlayWindow: NSWindow {
    var onEscape: (() -> Void)?

    override var canBecomeKey: Bool { true }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { // kVK_Escape
            onEscape?()
        } else {
            super.keyDown(with: event)
        }
    }
}
