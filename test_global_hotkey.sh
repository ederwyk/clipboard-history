#!/bin/bash

echo "🧪 Testando atalho global com app fechado"
echo "════════════════════════════════════════════"
echo ""
echo "📋 TESTE 1: Atalho com app rodando"
echo "1️⃣  O app está aberto agora"
echo "2️⃣  Pressione Cmd+Option+V para abrir o histórico"
echo "3️⃣  Pressione Cmd+Option+V novamente para fechar"
echo ""
read -p "Funcionou? (s/n): " resposta1

if [[ $resposta1 != "s" && $resposta1 != "S" ]]; then
    echo "❌ TESTE 1 FALHOU"
    exit 1
fi

echo "✅ TESTE 1 PASSOU!"
echo ""
echo "📋 TESTE 2: Atalho com app principal fechado"
echo "1️⃣  Vou fechar o app principal (mas o helper continua rodando)"
echo ""

# Fechar apenas o app principal, não o helper
pkill -x ClipboardHistory
sleep 1

echo "2️⃣  App principal fechado!"
echo "3️⃣  Verificando processos:"
ps aux | grep -i ClipboardHistoryHelper | grep -v grep

echo ""
echo "4️⃣  Agora pressione Cmd+Option+V"
echo "    O app deve ser RELANÇADO automaticamente pelo helper!"
echo ""
read -p "O app foi relançado e o histórico abriu? (s/n): " resposta2

if [[ $resposta2 != "s" && $resposta2 != "S" ]]; then
    echo "❌ TESTE 2 FALHOU - O app não foi relançado"
    exit 1
fi

echo "✅ TESTE 2 PASSOU!"
echo ""
echo "📋 TESTE 3: Verificando processos finais"
ps aux | grep -E "ClipboardHistory|ClipboardHistoryHelper" | grep -v grep
echo ""

echo "════════════════════════════════════════════"
echo "✅ TODOS OS TESTES PASSARAM! 🎉"
echo ""
echo "O atalho Cmd+Option+V agora funciona como:"
echo "• App rodando → toggle popover"
echo "• App fechado → relança app e abre popover"
echo "• Helper sempre rodando em background"
echo ""
echo "Para instalar:"
echo "  cp -r build/ClipboardHistory.app /Applications/"
echo "  open /Applications/ClipboardHistory.app"
