#!/bin/bash

echo "📦 Instalando Clipboard History..."
echo ""

# Verificar se o app foi construído
if [ ! -d "build/ClipboardHistory.app" ]; then
    echo "❌ App não encontrado! Execute ./build_with_helper.sh primeiro"
    exit 1
fi

# Copiar app para Applications
echo "1️⃣  Copiando app para /Applications..."
cp -r build/ClipboardHistory.app /Applications/

# Criar diretório para LaunchAgents se não existir
mkdir -p ~/Library/LaunchAgents

# Copiar e ajustar plist do LaunchAgent
echo "2️⃣  Configurando LaunchAgent para o helper..."
cp LaunchAgents/com.clipboard.history.helper.plist ~/Library/LaunchAgents/

# Carregar o LaunchAgent
echo "3️⃣  Carregando LaunchAgent..."
launchctl unload ~/Library/LaunchAgents/com.clipboard.history.helper.plist 2>/dev/null
launchctl load ~/Library/LaunchAgents/com.clipboard.history.helper.plist

# Aguardar um pouco
sleep 2

# Verificar se o helper está rodando
echo "4️⃣  Verificando processos..."
if ps aux | grep -v grep | grep ClipboardHistoryHelper > /dev/null; then
    echo "✅ Helper está rodando em background!"
else
    echo "⚠️  Helper não está rodando, tentando iniciar manualmente..."
    open /Applications/ClipboardHistory.app/Contents/Resources/ClipboardHistoryHelper.app
    sleep 2
fi

# Abrir o app principal
echo "5️⃣  Abrindo app principal..."
open /Applications/ClipboardHistory.app

echo ""
echo "✅ Instalação concluída!"
echo ""
echo "Como usar:"
echo "• Pressione Cmd+Option+V para abrir/fechar o histórico"
echo "• O atalho funciona mesmo com o app fechado!"
echo "• O helper roda automaticamente em background"
echo ""
echo "Para desinstalar:"
echo "  ./uninstall.sh"
