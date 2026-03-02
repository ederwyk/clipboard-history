#!/bin/bash

echo "🧪 Testando Badge Rich..."
echo ""
echo "1️⃣ Copie este texto SIMPLES (sem formatação)"
echo "   Texto simples sem formatação"
echo ""
echo "2️⃣ Aguarde 2 segundos..."
sleep 2

echo ""
echo "3️⃣ Agora vou copiar texto com formatação RTF..."

# Criar um arquivo RTF temporário com texto formatado
cat > /tmp/test_rich.rtf << 'EOF'
{\rtf1\ansi\deff0
{\colortbl;\red255\green0\blue0;\red0\green0\blue255;}
\b Bold Text\b0\par
\i Italic Text\i0\par
\cf1 Red Text\cf0\par
\cf2 Blue Text\cf0\par
}
EOF

# Copiar o RTF para o clipboard
osascript -e 'set the clipboard to (read POSIX file "/tmp/test_rich.rtf" as «class RTF »)'

echo "   ✅ RTF copiado!"
echo ""
echo "4️⃣ Agora abra o histórico (Cmd+Option+V) e verifique:"
echo "   • Primeiro item (RTF) deve ter badge 'Rich' 🟣"
echo "   • Segundo item (texto simples) NÃO deve ter badge"
echo ""
echo "5️⃣ Verificando logs do sistema..."
sleep 2

log show --predicate 'subsystem == "com.clipboard.history" AND category == "clipboard"' --last 10s --info --debug 2>&1 | grep -E "Captured|Creating|types" | tail -10

echo ""
echo "✨ Teste concluído!"
