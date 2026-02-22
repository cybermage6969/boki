import AppKit
import ApplicationServices

/// Captures the currently selected text from the frontmost application.
/// Strategy 1: AXUIElement (zero side effects, requires Accessibility permission)
/// Strategy 2: Simulate Cmd+C, read clipboard, restore clipboard (fallback for Electron etc.)
enum SelectedTextCapture {

    static func capture() async -> String? {
        // Strategy 1: Accessibility API
        if let text = captureViaAccessibility(), !text.isEmpty {
            return text
        }

        // Strategy 2: Clipboard simulation
        return await captureViaClipboard()
    }

    // MARK: - AXUIElement

    private static func captureViaAccessibility() -> String? {
        let systemElement = AXUIElementCreateSystemWide()

        var focusedApp: CFTypeRef?
        guard AXUIElementCopyAttributeValue(systemElement,
                                             kAXFocusedApplicationAttribute as CFString,
                                             &focusedApp) == .success,
              let app = focusedApp else { return nil }

        var focusedElement: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app as! AXUIElement,
                                             kAXFocusedUIElementAttribute as CFString,
                                             &focusedElement) == .success,
              let element = focusedElement else { return nil }

        var selectedText: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element as! AXUIElement,
                                             kAXSelectedTextAttribute as CFString,
                                             &selectedText) == .success,
              let text = selectedText as? String else { return nil }

        return text
    }

    // MARK: - Clipboard simulation

    private static func captureViaClipboard() async -> String? {
        let pasteboard = NSPasteboard.general
        let changeCount = pasteboard.changeCount

        // Save current clipboard contents
        let savedItems = pasteboard.pasteboardItems?.compactMap { item -> PasteboardSnapshot? in
            PasteboardSnapshot(item: item)
        }

        // Simulate Cmd+C
        simulateCopy()

        // Wait for clipboard to update
        try? await Task.sleep(nanoseconds: 80_000_000) // 80ms

        let newText: String?
        if pasteboard.changeCount != changeCount {
            newText = pasteboard.string(forType: .string)
        } else {
            newText = nil
        }

        // Restore clipboard
        pasteboard.clearContents()
        if let savedItems {
            for snapshot in savedItems {
                snapshot.restore(to: pasteboard)
            }
        }

        return newText
    }

    private static func simulateCopy() {
        let source = CGEventSource(stateID: .hidSystemState)

        // Key down: Cmd+C (keyCode 8)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: true)
        keyDown?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)

        // Key up
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: false)
        keyUp?.flags = .maskCommand
        keyUp?.post(tap: .cghidEventTap)
    }
}

// MARK: - Pasteboard snapshot helper

private struct PasteboardSnapshot {
    let type: NSPasteboard.PasteboardType
    let data: Data

    init?(item: NSPasteboardItem) {
        guard let type = item.types.first,
              let data = item.data(forType: type) else { return nil }
        self.type = type
        self.data = data
    }

    func restore(to pasteboard: NSPasteboard) {
        let item = NSPasteboardItem()
        item.setData(data, forType: type)
        pasteboard.writeObjects([item])
    }
}
