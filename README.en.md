# VimTip

**See your input mode at a glance. Get Esc and Ctrl on one key.**

- **Shift and the input overlay** · Tap Shift on its own. A translucent, macOS-style **中** (Chinese) or **英** (English) appears in the center of each display for 650 ms by default, without taking focus. Your IME handles switching. VimTip shows the state it can detect. On macOS this reflects the input source, which may differ from a third-party IME’s internal mode.
- **CapsLock as Esc and Ctrl** · Tap to send Esc and request English input. Hold for left Ctrl. A quick chord never adds a trailing Esc.

[中文](README.md) · [Try Shift and CapsLock](https://lywcoder.github.io/VimTip/) · [Release history](CHANGELOG.md) · [Source](https://github.com/lywcoder/VimTip)

[![Simulated Chinese and English overlays, then CapsLock taps and chords](docs/images/demo/demo.gif)](https://lywcoder.github.io/VimTip/)

## Install

- **Windows 10 or 11, x64** · [Setup 1.2.0](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Setup-x64.exe) · [SHA-256](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/SHA256SUMS.txt) · [Complete source](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Source.zip). Quit any preview copy first. Select 更新 to upgrade. This installer is unsigned. Keep Windows protections enabled and check the hash against the same release.
- **macOS 13+, Apple Silicon and Intel** · [Universal PKG 0.1.0](dist-macos/0.1.0/VimTip-0.1.0-macOS-universal.pkg?raw=true) · [SHA-256](dist-macos/0.1.0/SHA256SUMS.txt). The app is ad hoc signed and the package is not notarized. Allow Accessibility and Input Monitoring, then reopen the app.

The desktop UI and simulator use Chinese labels. The simulator only handles its own controls.

## Try it

Click Shift twice in the web demo to see both indicators. Tap CapsLock to leave insert mode, then hold it to see Ctrl engage. The demo does not change your system settings.

| Gesture | Result |
| --- | --- |
| Tap CapsLock within 260 ms | Send Esc and optionally request English input |
| Hold CapsLock with another key or a click | Left Ctrl from key-down, without an extra Esc |
| Press Shift first, then CapsLock | Toggle system capitalization |
| Tap Shift alone | Show the input mode when the IME reports it |
| Press physical Esc | Pass Esc through and optionally request English input |

On macOS, Ctrl means Control, not Command. Use ⌘C to copy in most Mac apps. Input switching depends on your IME. Open the tray or menu bar icon to adjust the tap interval (50–1000 ms), overlay duration (100–5000 ms), login behavior or pause mapping. On Windows, click 外观 to cycle dark, light and system themes. 应用设置 saves other edits.

The app uses OS input hooks and stores settings locally. The current desktop code does not transmit typed content. Avoid posting private text in screenshots. [Privacy](PRIVACY.md) · [Contributing](CONTRIBUTING.md) · [Third-party notices](THIRD_PARTY_NOTICES.md). No new license is granted for project-owned code.
