<div align="center">

<img src="Boki/Resources/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="128" alt="Boki">

# Boki

**轻量级 macOS 菜单栏翻译工具 · Lightweight macOS Menu Bar Translator**

[English](#english) · [中文](#中文)

</div>

---

## 中文

### 简介

Boki 是一款 macOS 菜单栏翻译应用，静默运行于后台，通过全局快捷键随时翻译——无需切换应用，无需复制粘贴。

- **⌥D**：翻译当前选中的文字（任意应用均可）
- **⌥S**：框选屏幕任意区域，OCR 识别后翻译

### 功能特点

- 🔑 支持三种翻译引擎：**DeepL**、**Anthropic Claude**、**Google 翻译**
- 🖱️ 划词翻译：通过系统无障碍 API 直接读取选中文字，不影响剪贴板
- 📷 截图 OCR：框选屏幕区域，Apple Vision 识别文字后翻译
- 🪟 结果浮窗：居中显示于当前鼠标所在屏幕，不抢占焦点
- 🔒 API Key 本地存储：使用 macOS Keychain 保存，不上传任何数据
- 🖥️ 多屏幕支持

### 系统要求

- macOS 14.0 (Sonoma) 或更高版本
- 至少一个翻译服务的 API Key（DeepL / Claude / Google）

### 安装

#### 方式一：DMG 安装包（推荐）

1. 从 [Releases](../../releases) 下载最新的 `Boki.dmg`
2. 双击打开 DMG，将 **Boki.app** 拖入 **Applications** 文件夹
3. **首次运行**：右键点击 Boki.app → **打开** → **打开**（绕过 Gatekeeper）

#### 方式二：从源码构建

```bash
git clone https://github.com/你的用户名/boki.git
cd boki
make dmg        # 构建并生成 Boki.dmg
# 或者
make install    # 直接安装到 ~/Applications
```

> 需要安装 Xcode（命令行工具即可）

### 配置

首次运行后，点击菜单栏图标 → **Settings…**：

1. **选择翻译引擎**：DeepL / Anthropic Claude / Google 翻译
2. **填写对应 API Key** 并点击 Save
3. 授予所需系统权限

> ⚠️ 注意：翻译引擎的选择和 API Key 必须对应。
> 例如选了 Claude，就需要填写 Anthropic API Key，而不是 DeepL Key。

#### 获取 API Key

| 服务 | 地址 | 说明 |
|------|------|------|
| DeepL | https://www.deepl.com/pro-api | 免费版每月 50 万字符，Key 末尾为 `:fx` |
| Anthropic Claude | https://console.anthropic.com/ | 按用量计费 |
| Google 翻译 | https://console.cloud.google.com/ | 需开启 Cloud Translation API |

### 使用方法

| 操作 | 说明 |
|------|------|
| **⌥D**（Option+D） | 在任意应用中选中文字，按下快捷键即可翻译 |
| **⌥S**（Option+S） | 按下后屏幕变暗，拖拽框选目标区域，松手后自动识别翻译 |
| **ESC** | 取消 OCR 框选 |

### 系统权限

| 权限 | 用途 |
|------|------|
| **辅助功能（Accessibility）** | ⌥D 读取其他应用选中的文字 |
| **屏幕录制（Screen Recording）** | ⌥S 截取屏幕区域用于 OCR |

首次使用时 macOS 会弹出授权提示，也可以在 Settings → Permissions 中手动请求。

---

## English

### Introduction

Boki is a macOS menu bar translation app that runs silently in the background. Translate text from any app using global hotkeys — no switching windows, no clipboard needed.

- **⌥D**: Translate currently selected text (works in any app)
- **⌥S**: Draw a selection box on screen, OCR the region, then translate

### Features

- 🔑 Three translation providers: **DeepL**, **Anthropic Claude**, **Google Translate**
- 🖱️ Selected-text translation via Accessibility API — clipboard untouched
- 📷 Screen OCR via Apple Vision with drag-to-select overlay
- 🪟 Floating result panel — centered on the active screen, never steals focus
- 🔒 API keys stored in macOS Keychain — nothing is sent anywhere except the translation API
- 🖥️ Multi-display support

### Requirements

- macOS 14.0 (Sonoma) or later
- An API key for at least one translation provider (DeepL / Claude / Google)

### Installation

#### Option 1: DMG (recommended)

1. Download the latest `Boki.dmg` from [Releases](../../releases)
2. Open the DMG and drag **Boki.app** to **Applications**
3. **First launch**: right-click Boki.app → **Open** → **Open** (to bypass Gatekeeper)

#### Option 2: Build from source

```bash
git clone https://github.com/your-username/boki.git
cd boki
make dmg        # build and produce Boki.dmg
# or
make install    # build and install directly to ~/Applications
```

> Requires Xcode (Command Line Tools are sufficient)

### Configuration

Click the menu bar icon → **Settings…** after first launch:

1. **Select a translation provider**: DeepL / Anthropic Claude / Google Translate
2. **Enter the matching API key** and click Save
3. Grant the required system permissions

> ⚠️ The selected provider and the API key must match.
> For example, if Claude is selected, you need an Anthropic API key — not a DeepL key.

#### Getting API Keys

| Service | URL | Notes |
|---------|-----|-------|
| DeepL | https://www.deepl.com/pro-api | Free tier: 500K chars/month; free keys end in `:fx` |
| Anthropic Claude | https://console.anthropic.com/ | Pay-as-you-go |
| Google Translate | https://console.cloud.google.com/ | Enable Cloud Translation API |

### Usage

| Action | Description |
|--------|-------------|
| **⌥D** (Option+D) | Select text in any app, press the hotkey to translate |
| **⌥S** (Option+S) | Screen dims; drag to select a region; OCR + translate on release |
| **ESC** | Cancel the OCR selection |

### Permissions

| Permission | Purpose |
|------------|---------|
| **Accessibility** | Read selected text from other apps for ⌥D |
| **Screen Recording** | Capture screen regions for OCR with ⌥S |

macOS will prompt for these on first use. You can also request them manually from Settings → Permissions.

### Build Targets

```bash
make build    # Release build → .build/Build/Products/Release/Boki.app
make install  # Build + install to ~/Applications
make dmg      # Build + create Boki.dmg (drag-to-install)
make run      # Build + launch directly
make clean    # Remove all build artifacts and Boki.dmg
```

### Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Swift |
| UI | SwiftUI + AppKit |
| Global hotkeys | Carbon `RegisterEventHotKey` |
| OCR | Apple Vision (`VNRecognizeTextRequest`) |
| Screen capture | ScreenCaptureKit (`SCScreenshotManager`) |
| API key storage | macOS Keychain |
| Min deployment | macOS 14.0 |

### License

MIT
