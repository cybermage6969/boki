import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var menuBarController: MenuBarController?
    private var hotKeyManager: HotKeyManager?
    private var resultPanel: ResultPanel?
    private var settingsWindowController: SettingsWindowController?
    private var permissionsManager = PermissionsManager()
    private var screenRegionSelector: ScreenRegionSelector?  // strong ref to prevent ARC release

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon (belt-and-suspenders; LSUIElement=YES handles it at launch)
        NSApp.setActivationPolicy(.accessory)

        // Menu bar
        menuBarController = MenuBarController(delegate: self)

        // Global hotkeys
        hotKeyManager = HotKeyManager(delegate: self)
        hotKeyManager?.register()

        // First-launch permissions guidance
        if !UserDefaults.standard.bool(forKey: "hasShownPermissionsOnboarding") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.showPermissionsOnboardingIfNeeded()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotKeyManager?.unregister()
    }

    // MARK: - Actions

    func openSettings() {
        if settingsWindowController == nil {
            settingsWindowController = SettingsWindowController()
        }
        settingsWindowController?.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func quit() {
        NSApp.terminate(nil)
    }

    // MARK: - Translation flow

    func handleHotKey(_ action: HotKeyAction) {
        // Dismiss any existing result panel before starting a new translation
        resultPanel?.orderOut(nil)
        Task {
            await performTranslation(for: action)
        }
    }

    private func performTranslation(for action: HotKeyAction) async {
        let sourceText: String

        switch action {
        case .selectedText:
            guard permissionsManager.checkAccessibilityPermission() else {
                permissionsManager.requestAccessibilityPermission()
                return
            }
            guard let text = await SelectedTextCapture.capture(), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                showErrorAlert("No text selected", message: "Please select some text before pressing Option+D.")
                return
            }
            sourceText = text

        case .ocr:
            guard await permissionsManager.checkScreenRecordingPermissionAsync() else {
                permissionsManager.requestScreenRecordingPermission()
                return
            }
            guard let text = await captureOCRText() else { return }
            guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                showErrorAlert("No text recognized", message: "Could not recognize any text in the selected region.")
                return
            }
            sourceText = text
        }

        // Show panel with loading state
        showResultPanel(original: sourceText, translation: nil, isLoading: true)

        // Translate
        do {
            let translator = TranslatorFactory.makeTranslator()
            let translated = try await translator.translate(sourceText)
            showResultPanel(original: sourceText, translation: translated, isLoading: false)
        } catch TranslationError.missingAPIKey {
            let providerName = AppSettings.shared.translationProvider.displayName
            showResultPanel(original: sourceText, translation: "⚠️ \(providerName) API key not configured. Open Settings → select \(providerName) as provider and add its API key.", isLoading: false)
        } catch {
            showResultPanel(original: sourceText, translation: "⚠️ Translation failed: \(error.localizedDescription)", isLoading: false)
        }
    }

    private func captureOCRText() async -> String? {
        return await withCheckedContinuation { continuation in
            let selector = ScreenRegionSelector()
            self.screenRegionSelector = selector  // retain strong reference
            selector.start { [weak self] image in
                self?.screenRegionSelector = nil
                guard let image else {
                    continuation.resume(returning: nil)
                    return
                }
                Task {
                    let text = try? await OCREngine.recognize(image: image)
                    continuation.resume(returning: text)
                }
            }
        }
    }

    // MARK: - Result Panel

    func showResultPanel(original: String, translation: String?, isLoading: Bool) {
        if resultPanel == nil {
            resultPanel = ResultPanel()
        }
        resultPanel?.update(original: original, translation: translation, isLoading: isLoading)
        resultPanel?.centerOnActiveScreen()
        resultPanel?.orderFront(nil)
    }

    // MARK: - Alerts

    private func showErrorAlert(_ title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    private func showPermissionsOnboardingIfNeeded() {
        UserDefaults.standard.set(true, forKey: "hasShownPermissionsOnboarding")
        let alert = NSAlert()
        alert.messageText = "Welcome to Boki"
        alert.informativeText = """
Boki uses two system permissions:

• Accessibility — to read selected text without copying (Option+D)
• Screen Recording — to capture screen regions for OCR (Option+S)

A system dialog will appear next to grant Accessibility access.
"""
        alert.addButton(withTitle: "Got It")
        alert.runModal()

        permissionsManager.requestAccessibilityPermission()
    }
}

// MARK: - MenuBarControllerDelegate

extension AppDelegate: MenuBarControllerDelegate {
    func menuBarDidSelectSettings() { openSettings() }
    func menuBarDidSelectQuit() { quit() }
}

// MARK: - HotKeyManagerDelegate

extension AppDelegate: HotKeyManagerDelegate {
    func hotKeyManagerDidTrigger(_ action: HotKeyAction) {
        handleHotKey(action)
    }
}
