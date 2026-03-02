#!/bin/bash

echo "🧪 Testando funcionalidade de Drag para itens Pinados"
echo "════════════════════════════════════════════════════════"
echo ""
echo "📋 INSTRUÇÕES PARA TESTE:"
echo ""
echo "1️⃣  Abra o app com Cmd+Option+V"
echo ""
echo "2️⃣  Copie os seguintes textos (um por vez com Cmd+C):"
echo "    • Item A"
echo "    • Item B"
echo "    • Item C"
echo "    • Item D"
echo "    • Item E"
echo ""
echo "3️⃣  Abra o histórico (Cmd+Option+V) e fixe os itens A, B, C, D, E"
echo "    (passe o mouse sobre cada item e clique no ícone de pin)"
echo ""
echo "4️⃣  Verifique se na coluna da direita aparece:"
echo "    • Ícone de pin amarelo"
echo "    • Texto 'Fixados'"
echo "    • Texto '(arraste para reordenar)' em cinza"
echo ""
echo "5️⃣  TESTE DE DRAG:"
echo "    • Clique e segure sobre o Item E na coluna da direita"
echo "    • ARRASTE ele para baixo (abaixo do Item C)"
echo "    • Solte o mouse"
echo "    • Ordem esperada: A, B, C, E, D"
echo ""
echo "6️⃣  TESTE DE DRAG 2:"
echo "    • Clique e segure sobre o Item A"
echo "    • ARRASTE ele para baixo (abaixo do Item D)"
echo "    • Solte o mouse"
echo "    • Ordem esperada: B, C, E, D, A"
echo ""
echo "7️⃣  TESTE DE DRAG 3:"
echo "    • Clique e segure sobre o Item A (último)"
echo "    • ARRASTE ele para cima (topo da lista)"
echo "    • Solte o mouse"
echo "    • Ordem esperada: A, B, C, E, D"
echo ""
echo "════════════════════════════════════════════════════════"
echo ""

# Copiar textos de teste automaticamente
echo "Item A" | pbcopy
sleep 0.5
echo "Item B" | pbcopy
sleep 0.5
echo "Item C" | pbcopy
sleep 0.5
echo "Item D" | pbcopy
sleep 0.5
echo "Item E" | pbcopy

echo "✅ 5 itens foram copiados automaticamente!"
echo ""
echo "Agora:"
echo "1. Abra o app com Cmd+Option+V"
echo "2. Fixe os 5 itens"
echo "3. Teste arrastando os itens na coluna da direita"
echo ""
echo "O drag funciona? (s/n)"
read -r resposta

if [[ $resposta == "s" || $resposta == "S" ]]; then
    echo "✅ TESTE PASSOU! Drag funcionando! 🎉"
    exit 0
else
    echo "❌ TESTE FALHOU! Drag não está funcionando corretamente"
    exit 1
fi
