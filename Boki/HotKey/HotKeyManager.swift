import Carbon
import AppKit

protocol HotKeyManagerDelegate: AnyObject {
    func hotKeyManagerDidTrigger(_ action: HotKeyAction)
}

/// Registers global hotkeys using Carbon RegisterEventHotKey.
/// Option+D → .selectedText  (keyCode 0x02, kVK_ANSI_D)
/// Option+S → .ocr           (keyCode 0x01, kVK_ANSI_S)
final class HotKeyManager {

    weak var delegate: HotKeyManagerDelegate?

    private var hotKeyRefD: EventHotKeyRef?
    private var hotKeyRefS: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    // Unique IDs for our hotkeys
    private let idD = EventHotKeyID(signature: fourCharCode("BKD1"), id: 1)
    private let idS = EventHotKeyID(signature: fourCharCode("BKS1"), id: 2)

    init(delegate: HotKeyManagerDelegate) {
        self.delegate = delegate
        HotKeyManager.shared = self
    }

    func register() {
        let eventTypes = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                          eventKind: OSType(kEventHotKeyPressed))
        ]

        InstallEventHandler(
            GetApplicationEventTarget(),
            hotKeyEventHandler,
            1,
            eventTypes,
            nil,
            &eventHandlerRef
        )

        // Option+D  (kVK_ANSI_D = 0x02)
        let idDCopy = idD
        RegisterEventHotKey(UInt32(kVK_ANSI_D),
                            UInt32(optionKey),
                            idDCopy,
                            GetApplicationEventTarget(),
                            0,
                            &hotKeyRefD)

        // Option+S  (kVK_ANSI_S = 0x01)
        let idSCopy = idS
        RegisterEventHotKey(UInt32(kVK_ANSI_S),
                            UInt32(optionKey),
                            idSCopy,
                            GetApplicationEventTarget(),
                            0,
                            &hotKeyRefS)
    }

    func unregister() {
        if let ref = hotKeyRefD { UnregisterEventHotKey(ref) }
        if let ref = hotKeyRefS { UnregisterEventHotKey(ref) }
        if let ref = eventHandlerRef { RemoveEventHandler(ref) }
        hotKeyRefD = nil
        hotKeyRefS = nil
        eventHandlerRef = nil
    }

    // MARK: - Shared instance for C callback bridge
    static var shared: HotKeyManager?

    func handleEvent(id: UInt32) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            switch id {
            case self.idD.id: self.delegate?.hotKeyManagerDidTrigger(.selectedText)
            case self.idS.id: self.delegate?.hotKeyManagerDidTrigger(.ocr)
            default: break
            }
        }
    }
}

// MARK: - C callback

private func hotKeyEventHandler(
    _ nextHandler: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let event else { return OSStatus(eventNotHandledErr) }
    var hotKeyID = EventHotKeyID()
    GetEventParameter(event,
                      EventParamName(kEventParamDirectObject),
                      EventParamType(typeEventHotKeyID),
                      nil,
                      MemoryLayout<EventHotKeyID>.size,
                      nil,
                      &hotKeyID)
    HotKeyManager.shared?.handleEvent(id: hotKeyID.id)
    return noErr
}

// MARK: - Helpers

private func fourCharCode(_ string: String) -> FourCharCode {
    var result: FourCharCode = 0
    for char in string.utf8.prefix(4) {
        result = (result << 8) | FourCharCode(char)
    }
    return result
}
