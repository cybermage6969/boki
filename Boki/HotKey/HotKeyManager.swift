import Carbon
import AppKit

protocol HotKeyManagerDelegate: AnyObject {
    func hotKeyManagerDidTrigger(_ action: HotKeyAction)
}

/// Registers global hotkeys using Carbon RegisterEventHotKey.
/// Option+R → .selectedText  (keyCode 0x0F, kVK_ANSI_R)
/// Option+S → .ocr           (keyCode 0x01, kVK_ANSI_S)
final class HotKeyManager {

    weak var delegate: HotKeyManagerDelegate?

    private var hotKeyRefR: EventHotKeyRef?
    private var hotKeyRefS: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    // Unique IDs for our hotkeys
    private let idR = EventHotKeyID(signature: fourCharCode("BKR1"), id: 1)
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

        // Option+R  (kVK_ANSI_R = 0x0F)
        var idRCopy = idR
        RegisterEventHotKey(UInt32(kVK_ANSI_R),
                            UInt32(optionKey),
                            idRCopy,
                            GetApplicationEventTarget(),
                            0,
                            &hotKeyRefR)

        // Option+S  (kVK_ANSI_S = 0x01)
        var idSCopy = idS
        RegisterEventHotKey(UInt32(kVK_ANSI_S),
                            UInt32(optionKey),
                            idSCopy,
                            GetApplicationEventTarget(),
                            0,
                            &hotKeyRefS)
    }

    func unregister() {
        if let ref = hotKeyRefR { UnregisterEventHotKey(ref) }
        if let ref = hotKeyRefS { UnregisterEventHotKey(ref) }
        if let ref = eventHandlerRef { RemoveEventHandler(ref) }
        hotKeyRefR = nil
        hotKeyRefS = nil
        eventHandlerRef = nil
    }

    // MARK: - Shared instance for C callback bridge
    static var shared: HotKeyManager?

    func handleEvent(id: UInt32) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            switch id {
            case self.idR.id: self.delegate?.hotKeyManagerDidTrigger(.selectedText)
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
