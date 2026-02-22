# Boki — macOS Menu Bar Translation App: Implementation Plan

## Context

Build a lightweight macOS menu bar translation app called **Boki** that lives silently in the menu bar and is invoked via two global hotkeys:
- **Option+S** — OCR mode: draw a selection box on screen, recognize text, translate
- **Option+R** — Selected text mode: translate currently selected text in any app

Primary use case: English → Chinese. User can switch translation provider (DeepL / Claude / Google) and configure API keys in Settings.

A complete working reference implementation already exists at `/Users/evan/Documents/ClaudeCode/translate/Boki/`. The new project at `/Users/evan/Documents/ClaudeCode/boki/` is built by adapting that reference with targeted changes (different hotkey, three translation providers, centered result panel, macOS 14+ target, no Tesseract).

---

## Naming Conventions

| Context | Value |
|---|---|
| App display name, window titles, menu labels, About panel | **Boki** (capitalized) |
| Xcode project file, scheme name, binary name, bundle ID | **boki** (lowercase) |
| Bundle identifier | `com.evan.boki` |
| Keychain service prefix | `com.evan.boki.apikey.*` |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift |
| UI | SwiftUI + AppKit |
| Menu bar | `NSStatusBar` + `NSMenu` (via `MenuBarController`) |
| Global hotkeys | Carbon `RegisterEventHotKey` (no external packages needed) |
| OCR | Apple Vision `VNRecognizeTextRequest` (`.accurate` mode) |
| Screen capture | `ScreenCaptureKit` — `SCScreenshotManager.captureImage` (macOS 14+) |
| Translation | Pluggable: DeepL Free API / Anthropic Claude API / Google Cloud Translation v2 |
| API key storage | macOS Keychain (`SecItemAdd` / `SecItemCopyMatching`) |
| Build | `xcodebuild` + `Makefile` |
| macOS minimum target | **14.0** (Sonoma) |

---

## File Structure

```
/Users/evan/Documents/ClaudeCode/boki/
├── .git/
├── .gitignore
├── Makefile
├── PLAN.md
├── boki.xcodeproj/
└── Boki/
    ├── App/
    │   ├── BokiApp.swift
    │   └── AppDelegate.swift
    ├── HotKey/
    │   ├── HotKeyAction.swift
    │   └── HotKeyManager.swift
    ├── OCR/
    │   ├── ScreenRegionSelector.swift
    │   ├── RegionSelectorView.swift
    │   └── OCREngine.swift
    ├── TextCapture/
    │   └── SelectedTextCapture.swift
    ├── Translation/
    │   ├── TranslationService.swift
    │   ├── TranslatorFactory.swift
    │   ├── DeepLService.swift
    │   ├── ClaudeService.swift
    │   └── GoogleTranslateService.swift
    ├── UI/
    │   ├── ResultPanel/
    │   │   ├── ResultPanel.swift
    │   │   └── ResultPanelView.swift
    │   ├── Settings/
    │   │   ├── SettingsWindowController.swift
    │   │   └── SettingsView.swift
    │   └── MenuBarController.swift
    ├── Permissions/
    │   └── PermissionsManager.swift
    ├── Persistence/
    │   ├── AppSettings.swift
    │   └── KeychainHelper.swift
    └── Resources/
        ├── Assets.xcassets/
        ├── Info.plist
        └── boki.entitlements
```

---

## Key Changes from Reference Implementation

### 1. `HotKeyManager.swift` — Option+D → Option+R
- `hotKeyRefD` → `hotKeyRefR`
- `kVK_ANSI_D` (0x02) → `kVK_ANSI_R` (0x0F)
- Signatures: `"TBD1"` / `"TBS1"` → `"BKR1"` / `"BKS1"`

### 2. `ResultPanel.swift` — centered on active screen
`centerOnActiveScreen()` replaces bottom-right positioning. Called from `AppDelegate.showResultPanel(...)`.

### 3. `AppSettings.swift` — `TranslationProvider` enum
Replaces `APIProvider` / `OCRProvider`. Three cases: `.deepl`, `.claude`, `.google`.

### 4. `KeychainHelper.swift` — updated service IDs
```
com.evan.boki.apikey.deepl
com.evan.boki.apikey.claude
com.evan.boki.apikey.google
```

### 5. Translation providers
- `DeepLService.swift` — DeepL v2 REST API (free/pro endpoint selection)
- `ClaudeService.swift` — Anthropic claude-haiku-4-5
- `GoogleTranslateService.swift` — Google Cloud Translation v2

### 6. `ScreenRegionSelector.swift` — no `#available` guard
macOS 14+ only; always uses `SCScreenshotManager.captureImage`.

### 7. `SettingsView.swift` — updated UI
DeepL/Claude/Google provider picker, three API key fields, no OCR section, ⌥R shortcut.

### 8. `OCREngine.swift` — Vision only
No Tesseract switch; always calls `recognizeWithVision`.

---

## Architecture Notes

- **Non-activating panel**: `orderFront(nil)` + `.nonactivatingPanel` — source app keeps focus
- **ARC retention**: `screenRegionSelector` held as `private var` on AppDelegate
- **Carbon hotkey bridge**: file-scope C callback calls `HotKeyManager.shared?.handleEvent(id:)`
- **150ms delay**: after dismissing overlay before screenshot capture
- **Coordinate systems**: NSEvent (Cocoa Y-up) → Quartz (Y-down) conversion for SCKit

---

## Build

```bash
make build    # Release binary at .build/Build/Products/Release/Boki.app
make install  # Copy to ~/Applications/Boki.app
make run      # Build and launch directly
```

Bundle ID: `com.evan.boki` | Min macOS: 14.0 | Sandbox: OFF
