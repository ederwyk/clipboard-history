# 📋 Clipboard History

<div align="center">

![Clipboard History Logo](https://img.shields.io/badge/📋-Clipboard_History-blue?style=for-the-badge)

**A powerful macOS clipboard manager that keeps track of your copy history**

[![Tests](https://img.shields.io/badge/tests-passing-brightgreen?style=flat-square)]()
[![Coverage](https://img.shields.io/badge/coverage-88%25-green?style=flat-square)]()
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?style=flat-square&logo=swift)]()
[![macOS](https://img.shields.io/badge/macOS-13.0+-blue?style=flat-square&logo=apple)]()
[![License](https://img.shields.io/badge/license-MIT-purple?style=flat-square)]()

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Development](#-development) • [Contributing](#-contributing)

</div>

---

## 📖 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Screenshots](#-screenshots)
- [Installation](#-installation)
- [Usage](#-usage)
- [Keyboard Shortcuts](#-keyboard-shortcuts)
- [Supported Languages](#-supported-languages)
- [Architecture](#-architecture)
- [Development](#-development)
- [Testing](#-testing)
- [Security](#-security)
- [Configuration](#-configuration)
- [Contributing](#-contributing)
- [License](#-license)
- [Acknowledgments](#-acknowledgments)

## 🌟 Overview

Clipboard History is a native macOS application that runs in your menu bar and keeps track of everything you copy. Never lose important clipboard content again! Access your entire copy history with a simple keyboard shortcut.

### Why Clipboard History?

- 🚀 **Lightweight** - Runs efficiently in the background with minimal resource usage
- 🔒 **Privacy-First** - All data stored locally on your Mac
- 🌍 **International** - Supports 27 languages with full translations
- 🏗️ **Well-Architected** - Built with SOLID principles and comprehensive test coverage
- 🎨 **Native UI** - Follows macOS design guidelines with Dark Mode support

## ✨ Features

### Core Features
- ✅ **Background Monitoring** - Automatically tracks all clipboard changes
- ✅ **Quick Access** - Open history with **Cmd+Option+V** keyboard shortcut
- ✅ **Smart History** - Stores last 10 copies (configurable)
- ✅ **Search Functionality** - Quickly find items in your history
- ✅ **Multiple Types** - Supports text, images, and files
- ✅ **Menu Bar Integration** - Convenient access from system menu bar
- ✅ **Persistent Storage** - History preserved between sessions

### Advanced Features
- ✅ **Multi-Language Support** - 27 languages with complete translations
- ✅ **Crash Reporting** - Automatic error reporting with email integration
- ✅ **Auto-Launch** - Start automatically on system boot
- ✅ **File Size Display** - Shows size of copied files and folders
- ✅ **Relative Timestamps** - Localized relative time formatting
- ✅ **Duplicate Prevention** - Ignores consecutive duplicate copies
- ✅ **Dark Mode** - Full support for macOS Dark Mode

### Developer Features
- ✅ **SOLID Architecture** - Clean, maintainable code structure
- ✅ **Dependency Injection** - Testable and modular design
- ✅ **Comprehensive Testing** - 135+ automated tests with 88% coverage
- ✅ **Security Hardened** - Protection against common vulnerabilities
- ✅ **Extensive Logging** - OSLog integration for debugging

## 📸 Screenshots

> *Coming soon - Screenshots of the application in action*

## 🚀 Installation

### Prerequisites

- macOS 13.0 (Ventura) or later
- Xcode 15.0 or later (for building from source)

### Build from Source

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/mac-copy-history.git
   cd mac-copy-history
   ```

2. **Build the application**
   ```bash
   ./build.sh
   ```

3. **Run the app**
   ```bash
   ./build/ClipboardHistory.app/Contents/MacOS/ClipboardHistory
   ```

   Or open in Xcode:
   ```bash
   open -a Xcode .
   # Press Cmd+R to build and run
   ```

### Download Pre-built Binary

> *Coming soon - Download the latest release from GitHub Releases*

## 💡 Usage

### Getting Started

1. **Launch the app** - Find the clipboard icon in your menu bar
2. **Start copying** - Everything you copy (Cmd+C) is automatically saved
3. **Access history** - Press **Cmd+Option+V** to open the history window
4. **Reuse content** - Click any item to copy it back to your clipboard
5. **Search** - Type to filter your history

### Menu Bar Options

Click the menu bar icon to access:
- 📋 **History** - View full clipboard history
- ⚙️ **Settings** - Configure application preferences
- ℹ️ **About** - App information and version
- 🚪 **Quit** - Exit the application

## ⌨️ Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| **Cmd+Option+V** | Open/close clipboard history |
| **Cmd+C** | Copy (automatically monitored) |
| **Click** | Copy item from history |
| **Delete** | Remove item from history |
| **Cmd+K** | Clear all history |

## 🌍 Supported Languages

Clipboard History supports **27 languages** with complete translations:

<details>
<summary>View all supported languages</summary>

| Region | Languages |
|--------|-----------|
| 🇺🇸 Americas | English (US), Español (MX), Português (BR), Français (CA) |
| 🇪🇺 Europe | English (UK), Português (PT), Español (ES), Français (FR), Deutsch, Italiano, Nederlands, Polski, Svenska, Norsk, Dansk, Suomi, Ελληνικά, Čeština |
| 🇦🇸 Asia | 日本語, 简体中文, 繁體中文, 한국어, हिन्दी, ไทย, Türkçe |
| 🌍 Other | Русский, العربية |

</details>

The app automatically detects your system language and falls back to English if needed.

## 📦 Estrutura do Projeto

```
mac-copy-history/
├── ClipboardHistoryApp.swift       # App principal e AppDelegate
├── Common/
│   ├── Constants.swift             # Constantes globais
│   ├── Logger.swift                # Sistema de logs com OSLog
│   ├── AppInfo.swift               # Informações do app (Info.plist)
│   ├── URLValidator.swift          # Validação segura de URLs/emails
│   ├── CrashReporter.swift         # Relatório de crashes
│   └── Extensions.swift            # Extensions úteis
├── Protocols/
│   ├── Protocols.swift             # Protocolos principais
│   └── PasteboardProtocol.swift    # Abstração do pasteboard
├── Models/
│   └── ClipboardItem.swift         # Model para itens do histórico
├── Services/
│   ├── StorageService.swift        # Serviços de persistência
│   ├── HistoryService.swift        # Lógica de negócio do histórico
│   └── ClipboardMonitorService.swift  # Monitoramento do clipboard
├── Managers/
│   ├── ClipboardManager.swift      # Facade para gerenciar clipboard
│   ├── HotKeyManager.swift         # Gerenciamento de atalhos globais
│   ├── AutoLaunchManager.swift     # Auto-inicialização do app
│   └── LocalizationManager.swift   # Gerenciamento de i18n (27 idiomas)
├── Views/
│   ├── ClipboardHistoryView.swift  # View principal
│   ├── SettingsView.swift          # Configurações
│   ├── AboutView.swift             # Sobre o app
│   └── ClipboardItemRow.swift      # Row de item do histórico
├── Localizations/                  # Arquivos JSON de tradução (27 idiomas)
└── Tests/                          # 🧪 Testes automatizados
    ├── Mocks/                      # Mocks para testes
    ├── UnitTests/                  # Testes unitários (91 testes)
    ├── ServiceTests/               # Testes de serviço (23 testes)
    └── IntegrationTests/           # Testes de integração (21 testes)
The app automatically detects your system language and falls back to English if needed.

## 🏗️ Architecture

Clipboard History is built with a clean, modular architecture following SOLID principles:

```
┌─────────────────────────────────────────────────────────┐
│                      Application                         │
│                  ClipboardHistoryApp                     │
└────────────────────┬────────────────────────────────────┘
                     │
        ┌────────────┴────────────┐
        │                         │
        ▼                         ▼
┌──────────────┐          ┌──────────────┐
│    Views     │          │   Managers   │
│              │◄─────────│   (Facade)   │
│  SwiftUI     │          │              │
└──────────────┘          └──────┬───────┘
                                 │
                    ┌────────────┼────────────┐
                    │            │            │
                    ▼            ▼            ▼
            ┌──────────┐  ┌──────────┐  ┌──────────┐
            │ Services │  │ Storage  │  │  i18n    │
            │          │  │          │  │          │
            └────┬─────┘  └────┬─────┘  └──────────┘
                 │             │
                 ▼             ▼
            ┌──────────────────────┐
            │     Protocols        │
            │  (Interfaces/DI)     │
            └──────────────────────┘
                      │
                      ▼
            ┌──────────────────────┐
            │       Models         │
            │   (ClipboardItem)    │
            └──────────────────────┘
```

### Project Structure

<details>
<summary>View detailed project structure</summary>

```
mac-copy-history/
├── 📱 ClipboardHistoryApp.swift       # Application entry point
├── 📂 Common/
│   ├── Constants.swift                # Global constants
│   ├── Logger.swift                   # OSLog integration
│   ├── AppInfo.swift                  # App metadata (Info.plist)
│   ├── URLValidator.swift             # Security validator
│   ├── CrashReporter.swift            # Error reporting
│   └── Extensions.swift               # Swift extensions
├── 🔌 Protocols/
│   ├── Protocols.swift                # Core protocols
│   └── PasteboardProtocol.swift       # Pasteboard abstraction
├── 📦 Models/
│   └── ClipboardItem.swift            # History item model
├── 🔧 Services/
│   ├── StorageService.swift           # Persistence layer
│   ├── HistoryService.swift           # Business logic
│   └── ClipboardMonitorService.swift  # Clipboard monitoring
├── 🎛️ Managers/
│   ├── ClipboardManager.swift         # Main facade
│   ├── HotKeyManager.swift            # Global shortcuts
│   ├── AutoLaunchManager.swift        # Launch agent
│   └── LocalizationManager.swift      # i18n manager
├── 🎨 Views/
│   ├── ClipboardHistoryView.swift     # Main view
│   ├── SettingsView.swift             # Settings panel
│   ├── AboutView.swift                # About panel
│   └── ClipboardItemRow.swift         # List item view
├── 🌍 Localizations/                  # JSON translations (27 languages)
└── 🧪 Tests/                          # Test suite
    ├── Mocks/                         # Test doubles
    ├── UnitTests/                     # 91 unit tests
    ├── ServiceTests/                  # 23 service tests
    └── IntegrationTests/              # 21 integration tests
```

</details>

### Tech Stack

| Component | Technology |
|-----------|-----------|
| **Language** | Swift 5.9+ |
| **UI Framework** | SwiftUI + AppKit |
| **Architecture** | SOLID Principles, Dependency Injection |
| **Persistence** | UserDefaults (local storage) |
| **Monitoring** | NSPasteboard API |
| **Global Shortcuts** | Carbon API |
| **Logging** | OSLog (Unified Logging System) |
| **Testing** | XCTest Framework |
| **Localization** | JSON-based i18n system |

## 👨‍💻 Development

### Requirements

- macOS 13.0+ (Ventura)
- Xcode 15.0+
- Swift 5.9+

### Getting Started

1. **Clone and setup**
   ```bash
   git clone https://github.com/yourusername/mac-copy-history.git
   cd mac-copy-history
   ```

2. **Build**
   ```bash
   ./build.sh
   ```

3. **Run**
   ```bash
   # Via build script
   ./build/ClipboardHistory.app/Contents/MacOS/ClipboardHistory
   
   # Or via Xcode
   open -a Xcode .
   # Press Cmd+R
   ```

### Useful Commands

```bash
# Run all tests
./run_tests.sh

# Generate coverage report
./coverage.sh --open

# Clean build artifacts
rm -rf build/ .build/

# View all available commands
cat COMMANDS.md
```

## 🧪 Testing

The project includes a comprehensive test suite with **135+ automated tests** achieving **~88% code coverage**.

### Test Categories

| Category | Tests | Coverage |
|----------|-------|----------|
| **Unit Tests** | 91 | Models, utilities, managers |
| **Service Tests** | 23 | Business logic, storage |
| **Integration Tests** | 21 | End-to-end flows |
| **Performance Tests** | 10+ | Benchmarks |

### Running Tests

```bash
# Run all tests
./run_tests.sh

# Generate HTML coverage report
./coverage.sh --open

# Run specific test file
swift test --filter ClipboardItemTests

# View test documentation
cat Tests/README.md
```

### Test Coverage by Component

- ✅ ClipboardItem Model: **95%**
- ✅ URLValidator: **100%**
- ✅ HistoryManager: **95%**
- ✅ LocalizationManager: **95%**
- ✅ StorageService: **90%**
- ✅ ClipboardManager: **90%**

### CI/CD

GitHub Actions automatically runs tests on every push and pull request:

```yaml
# .github/workflows/tests.yml
- Compile code
- Run all tests  
- Generate coverage report
- Comment results on PR
```

## 🔒 Security

Clipboard History takes security seriously. The following measures are implemented:

### Security Features

- ✅ **Email Validation** - Regex-based email address validation
- ✅ **URL Scheme Whitelist** - Only safe schemes allowed (mailto, http, https)
- ✅ **Command Injection Protection** - Safe Process execution
- ✅ **XML Injection Prevention** - PropertyListSerialization for plist files
- ✅ **Symlink Detection** - Prevents following symbolic links
- ✅ **Clipboard Bomb Protection** - 10MB size limit
- ✅ **Temp File Cleanup** - Automatic cleanup on exit
- ✅ **No Hardcoded Secrets** - All sensitive data externalized

### Security Audit Results

7 out of 9 identified vulnerabilities have been fixed:
- ✅ Path traversal protection
- ✅ Command injection prevention
- ✅ XML injection protection
- ✅ URL scheme validation
- ✅ Symlink attack prevention
- ✅ DoS protection (clipboard bomb)
- ✅ Eliminated magic strings

### Privacy

- 🔒 **All data stored locally** on your Mac
- 🔒 **No network connections** or data transmission
- 🔒 **No analytics or tracking**
- 🔒 **No third-party services**

## ⚙️ Configuration

### App Settings

| Setting | Default | Description |
|---------|---------|-------------|
| Max History Items | 10 | Number of items to keep |
| Keyboard Shortcut | Cmd+Option+V | Global shortcut to open history |
| Monitor Interval | 0.5s | Clipboard polling frequency |
| Max File Size | 100 MB | Maximum individual file size |
| Max Folder Size | 500 MB | Maximum folder size |
| Clipboard Limit | 10 MB | Protection against clipboard bombs |

### Customization

Edit `Common/Constants.swift` to customize defaults:

```swift
struct AppConstants {
    static let maxHistoryCount = 10
    static let maxFileSize: Int64 = 100 * 1024 * 1024  // 100 MB
    static let maxFolderSize: Int64 = 500 * 1024 * 1024  // 500 MB
    static let maxClipboardTextSize: Int = 10 * 1024 * 1024  // 10 MB
}
```

## 🔒 Permissions

## 🔒 Permissions

The app may request **Accessibility** permissions on macOS to register global keyboard shortcuts:

1. Go to **System Preferences** → **Privacy & Security** → **Accessibility**
2. Add Clipboard History to the list
3. Enable the permission

> **Note:** This permission is only needed for global keyboard shortcuts. The app does not access or monitor keyboard input beyond the registered shortcuts.

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

### Ways to Contribute

- 🐛 **Report Bugs** - Submit detailed bug reports
- 💡 **Suggest Features** - Share your ideas for improvements
- 🌍 **Improve Translations** - Help translate to more languages
- 📝 **Documentation** - Improve docs and examples
- 🧪 **Write Tests** - Increase test coverage
- 💻 **Submit PRs** - Fix bugs or implement features

### Development Process

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Make your changes**
4. **Run tests** (`./run_tests.sh`)
5. **Commit your changes** (`git commit -m 'Add amazing feature'`)
6. **Push to the branch** (`git push origin feature/amazing-feature`)
7. **Open a Pull Request**

### Code Style

- Follow Swift naming conventions
- Use SOLID principles
- Write tests for new features
- Keep functions small and focused
- Document public APIs
- Use meaningful variable names

### Pull Request Guidelines

- ✅ Include tests for new features
- ✅ Update documentation
- ✅ Follow existing code style
- ✅ Keep PRs focused and atomic
- ✅ Write clear commit messages
- ✅ Ensure all tests pass

## 🐛 Bug Reports

Found a bug? Please create an issue with:

- **Description** - Clear description of the bug
- **Steps to Reproduce** - How to trigger the bug
- **Expected Behavior** - What should happen
- **Actual Behavior** - What actually happens
- **Environment** - macOS version, app version
- **Screenshots** - If applicable
- **Logs** - Any relevant error messages

Or use the in-app crash reporter to send a report directly to: ederwyk@gmail.com

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024 Clipboard History

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 🙏 Acknowledgments

Special thanks to:

- **Apple** - For the excellent macOS development tools and frameworks
- **Swift Community** - For continuous language improvements
- **Open Source Contributors** - For inspiration and best practices

### Built With

- [Swift](https://swift.org/) - Programming language
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - UI framework
- [XCTest](https://developer.apple.com/documentation/xctest) - Testing framework
- [OSLog](https://developer.apple.com/documentation/oslog) - Logging framework

## 📞 Contact

- **Developer**: Eder Cardoso
- **Email**: ederwyk@gmail.com
- **GitHub**: [@yourusername](https://github.com/yourusername)

## 📊 Project Status

- ✅ **v1.0.0** - Production ready
- ✅ **135+ tests** - Comprehensive test coverage
- ✅ **88% coverage** - High code quality
- ✅ **27 languages** - International support
- ✅ **Security hardened** - Production-grade security

## 🗺️ Roadmap

Future enhancements being considered:

- [ ] iCloud sync across devices
- [x] Pinned/favorited items
- [x] Categories and tags
- [x] Rich text preview
- [x] Excel/spreadsheet table rendering
- [x] Image thumbnails in list
- [ ] Statistics dashboard
- [ ] Export/import history
- [ ] Shortcuts app integration
- [ ] Touch Bar support
- [ ] Widget support
- [x] Auto-scroll to new items
- [x] Global hotkey (Cmd+Option+V)
- [x] Drag to reorder pinned items
- [x] Dark mode support

## 📚 Documentation

- [Full Documentation](Tests/README.md) - Comprehensive testing guide
- [Project Status](PROJECT_STATUS.md) - Current project status
- [Commands Reference](COMMANDS.md) - Useful development commands
- [Architecture](README.md#-architecture) - System design overview

---

<div align="center">

**Made with ❤️ for macOS**

If you find this project useful, please consider giving it a ⭐️

[Report Bug](https://github.com/ederwyk/mac-copy-history/issues) · [Request Feature](https://github.com/ederwyk/mac-copy-history/issues) · [Documentation](Tests/README.md)

</div>
