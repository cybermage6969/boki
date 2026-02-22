import AppKit
import ApplicationServices
import ScreenCaptureKit

enum PermissionType {
    case accessibility
    case screenRecording
}

final class PermissionsManager {

    // MARK: - Accessibility

    func checkAccessibilityPermission() -> Bool {
        return AXIsProcessTrusted()
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    // MARK: - Screen Recording

    /// Synchronous check via TCC database (fast, no restart required, macOS 14+).
    func checkScreenRecordingPermission() -> Bool {
        return CGPreflightScreenCaptureAccess()
    }

    /// Request screen recording permission (shows native dialog on macOS 14+).
    func requestScreenRecordingPermission() {
        CGRequestScreenCaptureAccess()
    }

    /// Async check using ScreenCaptureKit (accurate, triggers permission prompt on first call).
    func checkScreenRecordingPermissionAsync() async -> Bool {
        do {
            _ = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            return true
        } catch {
            return false
        }
    }

    // MARK: - Open system settings

    func openSystemSettings(for permission: PermissionType) {
        let url: URL
        switch permission {
        case .accessibility:
            url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        case .screenRecording:
            url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
        }
        NSWorkspace.shared.open(url)
    }
}
