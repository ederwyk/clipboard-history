#!/bin/bash

echo "📀 Criando instalador DMG..."

APP_NAME="ClipboardHistory"
APP_BUNDLE="build/$APP_NAME.app"
DMG_NAME="ClipboardHistory-Installer"
DMG_FILE="build/$DMG_NAME.dmg"
DMG_TEMP="build/dmg_temp"
VOLUME_NAME="Clipboard History"

# Verificar se o .app existe
if [ ! -d "$APP_BUNDLE" ]; then
    echo "❌ Erro: $APP_BUNDLE não encontrado. Execute ./build.sh primeiro."
    exit 1
fi

# Remover DMG anterior
rm -f "$DMG_FILE"
rm -rf "$DMG_TEMP"

# Criar diretório temporário
mkdir -p "$DMG_TEMP"

# Copiar app para o temp
echo "📦 Copiando aplicativo..."
cp -r "$APP_BUNDLE" "$DMG_TEMP/"

# Criar link simbólico para Applications
echo "🔗 Criando link para Applications..."
ln -s /Applications "$DMG_TEMP/Applications"

# Criar arquivo de instruções
cat > "$DMG_TEMP/LEIA-ME.txt" << EOF
Clipboard History - Instalação

Para instalar:
1. Arraste o ícone "ClipboardHistory" para a pasta "Applications"
2. Abra o app pela primeira vez em Applications
3. O app ficará na barra de menu
4. Use Cmd+Option+V para abrir o histórico

Requisitos:
- macOS 13.0 ou superior

Permissões:
- Pode solicitar permissão de acessibilidade
- Configure em: Preferências do Sistema > Privacidade e Segurança

Versão: 1.0.0
EOF

# Criar DMG
echo "💿 Gerando arquivo DMG..."
hdiutil create \
    -volname "$VOLUME_NAME" \
    -srcfolder "$DMG_TEMP" \
    -ov \
    -format UDZO \
    -fs HFS+ \
    "$DMG_FILE"

# Limpar temp
rm -rf "$DMG_TEMP"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ DMG criado com sucesso!"
    echo ""
    echo "📀 Arquivo: $DMG_FILE"
    echo "📊 Tamanho: $(du -h "$DMG_FILE" | cut -f1)"
    echo ""
    echo "Para testar:"
    echo "  open $DMG_FILE"
else
    echo "❌ Erro ao criar DMG"
    exit 1
fi
