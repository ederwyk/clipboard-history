#!/bin/bash

set -e

echo "🔨 Compilando Clipboard History com Helper App..."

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

# Compilar app principal
echo "⚙️  Compilando código Swift do app principal..."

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
    Views/ClipboardHistoryView.swift \
    Views/SettingsView.swift \
    Views/ClipboardItemRow.swift \
    Views/AboutView.swift \
    -framework AppKit \
    -framework SwiftUI \
    -framework Carbon \
    -framework ServiceManagement

if [ $? -ne 0 ]; then
    echo "❌ Erro na compilação do app principal"
    exit 1
fi

# Criar estrutura do helper app
echo "🔧 Compilando Helper App..."
HELPER_APP="$RESOURCES_DIR/ClipboardHistoryHelper.app"
HELPER_CONTENTS="$HELPER_APP/Contents"
HELPER_MACOS="$HELPER_CONTENTS/MacOS"
HELPER_RESOURCES="$HELPER_CONTENTS/Resources"

mkdir -p "$HELPER_MACOS"
mkdir -p "$HELPER_RESOURCES"

# Copiar Info.plist do helper
cp HelperApp/Info.plist "$HELPER_CONTENTS/"

# Criar PkgInfo do helper
echo "APPL????" > "$HELPER_CONTENTS/PkgInfo"

# Compilar helper app
swiftc \
    -target arm64-apple-macos13.0 \
    -O \
    -parse-as-library \
    -module-name ClipboardHistoryHelper \
    -o "$HELPER_MACOS/ClipboardHistoryHelper" \
    HelperApp/ClipboardHistoryHelper.swift \
    -framework AppKit \
    -framework Carbon

if [ $? -ne 0 ]; then
    echo "❌ Erro na compilação do helper app"
    exit 1
fi

echo "✅ Compilação concluída com sucesso!"
echo ""
echo "📱 App criado em: $APP_BUNDLE"
echo "🔧 Helper criado em: $HELPER_APP"
echo ""
echo "Para instalar:"
echo "  cp -r $APP_BUNDLE /Applications/"
echo ""
echo "Para executar:"
echo "  open $APP_BUNDLE"
echo ""
echo "ℹ️  O helper app será iniciado automaticamente pelo app principal"
echo "   e ficará rodando em background para capturar o atalho Cmd+Option+V"
echo "   mesmo quando o app principal estiver fechado."
