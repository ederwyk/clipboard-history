#!/bin/bash

echo "🔨 Compilando Clipboard History..."

# Definir variáveis
APP_NAME="ClipboardHistory"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# Limpar build anterior
rm -rf "$BUILD_DIR"

# Criar estrutura do .app
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "📦 Criando estrutura do bundle..."

# Copiar e corrigir Info.plist
sed 's/\$(EXECUTABLE_NAME)/'"$APP_NAME"'/g' Info.plist > "$CONTENTS_DIR/Info.plist"

# Criar PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

# Copiar recursos de localização
echo "🌍 Copiando arquivos de tradução..."
mkdir -p "$RESOURCES_DIR/Localization"
cp Resources/Localization/*.json "$RESOURCES_DIR/Localization/"

# Compilar arquivos Swift
echo "⚙️  Compilando código Swift..."

swiftc \
    -target arm64-apple-macos13.0 \
    -O \
    -whole-module-optimization \
    -parse-as-library \
    -module-name ClipboardHistory \
    -o "$MACOS_DIR/$APP_NAME" \
    ClipboardHistoryApp.swift \
    Common/Constants.swift \
    Common/Logger.swift \
    Common/AppInfo.swift \
    Common/URLValidator.swift \
    Common/CrashReporter.swift \
    Common/Extensions.swift \
    Protocols/Protocols.swift \
    Protocols/PasteboardProtocol.swift \
    Services/StorageService.swift \
    Services/HistoryService.swift \
    Services/ClipboardMonitorService.swift \
    Models/ClipboardItem.swift \
    Managers/ClipboardManager.swift \
    Managers/HotKeyManager.swift \
    Managers/AutoLaunchManager.swift \
    Managers/LocalizationManager.swift \
    Managers/UndoRedoManager.swift \
    Views/ClipboardHistoryView.swift \
    Views/BugReportSheet.swift \
    Views/BugReportSheetWithPrefill.swift \
    Views/SettingsView.swift \
    Views/ClipboardItemRow.swift \
    Views/RichTextView.swift \
    Views/HTMLTableView.swift \
    Views/AboutView.swift \
    -framework AppKit \
    -framework SwiftUI \
    -framework Carbon \
    -framework ServiceManagement \
    -framework WebKit

if [ $? -eq 0 ]; then
    echo "✅ Compilação concluída com sucesso!"
    echo ""
    echo "📱 App criado em: $APP_BUNDLE"
    echo ""
    echo "Para instalar:"
    echo "  cp -r $APP_BUNDLE /Applications/"
    echo ""
    echo "Para executar:"
    echo "  open $APP_BUNDLE"
else
    echo "❌ Erro na compilação"
    exit 1
fi
