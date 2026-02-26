#!/bin/bash

echo "🗑️  Desinstalando Clipboard History..."
echo ""

# Parar e remover LaunchAgent
echo "1️⃣  Removendo LaunchAgent..."
launchctl unload ~/Library/LaunchAgents/com.clipboard.history.helper.plist 2>/dev/null
rm -f ~/Library/LaunchAgents/com.clipboard.history.helper.plist

# Matar processos
echo "2️⃣  Encerrando processos..."
pkill -x ClipboardHistory 2>/dev/null
pkill -x ClipboardHistoryHelper 2>/dev/null

# Remover app
echo "3️⃣  Removendo app..."
rm -rf /Applications/ClipboardHistory.app

# Remover auto-launch se configurado
echo "4️⃣  Removendo auto-launch..."
osascript -e 'tell application "System Events" to delete login item "ClipboardHistory"' 2>/dev/null

echo ""
echo "✅ Desinstalação concluída!"
echo ""
echo "Os dados do histórico permanecem em:"
echo "  ~/Library/Application Support/ClipboardHistory/"
echo ""
echo "Para remover também os dados:"
echo "  rm -rf ~/Library/Application\\ Support/ClipboardHistory/"
