import AppKit
import SwiftUI

/// A floating, non-activating panel that shows translation results.
/// Uses orderFront(nil) so it never steals focus from the source application.
final class ResultPanel: NSPanel {

    private var hostingView: NSHostingView<ResultPanelView>?
    var panelViewModel = ResultPanelViewModel()

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    convenience init() {
        self.init(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 300),
            styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        title = "Boki"
        isFloatingPanel = true
        level = .floating
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let view = ResultPanelView(viewModel: panelViewModel)
        let hosting = NSHostingView(rootView: view)
        hosting.frame = contentView?.bounds ?? .zero
        hosting.autoresizingMask = [.width, .height]
        contentView?.addSubview(hosting)
        self.hostingView = hosting
    }

    func update(original: String, translation: String?, isLoading: Bool) {
        panelViewModel.originalText = original
        panelViewModel.translatedText = translation ?? ""
        panelViewModel.isLoading = isLoading
    }

    func centerOnActiveScreen() {
        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first {
            NSMouseInRect(mouseLocation, $0.frame, false)
        } ?? NSScreen.main ?? NSScreen.screens[0]
        let sf = screen.visibleFrame
        let origin = NSPoint(
            x: sf.midX - frame.width / 2,
            y: sf.midY - frame.height / 2
        )
        setFrameOrigin(origin)
    }
}

// MARK: - ViewModel

final class ResultPanelViewModel: ObservableObject {
    @Published var originalText: String = ""
    @Published var translatedText: String = ""
    @Published var isLoading: Bool = false
}
