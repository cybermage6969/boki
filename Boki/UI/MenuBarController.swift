import AppKit

protocol MenuBarControllerDelegate: AnyObject {
    func menuBarDidSelectSettings()
    func menuBarDidSelectQuit()
}

final class MenuBarController {

    weak var delegate: MenuBarControllerDelegate?
    private var statusItem: NSStatusItem?

    init(delegate: MenuBarControllerDelegate) {
        self.delegate = delegate
        setupStatusItem()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            if let image = NSImage(systemSymbolName: "translate", accessibilityDescription: "Boki") {
                image.isTemplate = true
                button.image = image
            }
            button.toolTip = "Boki"
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Translate Selection (⌥D)", action: nil, keyEquivalent: "")
            .isEnabled = false
        menu.addItem(withTitle: "OCR Translate (⌥S)", action: nil, keyEquivalent: "")
            .isEnabled = false
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
            .target = self
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "About Boki", action: #selector(showAbout), keyEquivalent: "")
            .target = self
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Quit Boki", action: #selector(quit), keyEquivalent: "q")
            .target = self

        statusItem?.menu = menu
    }

    @objc private func openSettings() {
        delegate?.menuBarDidSelectSettings()
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func quit() {
        delegate?.menuBarDidSelectQuit()
    }
}
