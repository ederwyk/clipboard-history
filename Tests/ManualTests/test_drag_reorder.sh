#!/bin/bash

echo "🧪 Testing Drag-to-Reorder Feature for Pinned Items"
echo "===================================================="
echo ""

# Kill existing instance
pkill -x ClipboardHistory 2>/dev/null
sleep 1

# Clear UserDefaults to start fresh
echo "🗑️  Clearing previous history..."
defaults delete com.clipboard.history 2>/dev/null
sleep 0.5

# Copy 5 distinct test items
echo "📋 Copying 5 test items..."
echo "Item A - First" | pbcopy
sleep 0.6
echo "Item B - Second" | pbcopy
sleep 0.6
echo "Item C - Third" | pbcopy
sleep 0.6
echo "Item D - Fourth" | pbcopy
sleep 0.6
echo "Item E - Fifth" | pbcopy
sleep 0.6

echo "✅ 5 items copied to clipboard"
echo ""

# Open the app
echo "🚀 Opening Clipboard History app..."
open build/ClipboardHistory.app
sleep 3

echo ""
echo "📝 MANUAL TEST INSTRUCTIONS:"
echo "============================"
echo ""
echo "1️⃣  Press Cmd+Option+V to open the history window"
echo ""
echo "2️⃣  Pin items C, D, and E (click the yellow pin icon on each)"
echo "    You should see them move to the 'Pinned' section at the top"
echo ""
echo "3️⃣  Now TEST DRAG-TO-REORDER:"
echo "    ┌─────────────────────────────────────┐"
echo "    │ Expected Initial Order (Pinned):    │"
echo "    │  1. Item E (most recent pinned)     │"
echo "    │  2. Item D                           │"
echo "    │  3. Item C                           │"
echo "    └─────────────────────────────────────┘"
echo ""
echo "4️⃣  DRAG TEST 1: Move Item E to bottom"
echo "    - Click and hold on 'Item E'"
echo "    - Drag it DOWN below Item C"
echo "    - Release"
echo "    ✓ Expected result: C, D, E"
echo ""
echo "5️⃣  DRAG TEST 2: Move Item C to bottom"
echo "    - Click and hold on 'Item C'"
echo "    - Drag it DOWN below Item E"
echo "    - Release"
echo "    ✓ Expected result: D, E, C"
echo ""
echo "6️⃣  DRAG TEST 3: Move Item C to top"
echo "    - Click and hold on 'Item C'"
echo "    - Drag it UP to the top"
echo "    - Release"
echo "    ✓ Expected result: C, D, E"
echo ""
echo "7️⃣  DRAG TEST 4: Move Item D to bottom"
echo "    - Click and hold on 'Item D'"
echo "    - Drag it DOWN below Item E"
echo "    - Release"
echo "    ✓ Expected result: C, E, D"
echo ""
echo "8️⃣  PERSISTENCE TEST:"
echo "    - Close the history window (press Cmd+Option+V)"
echo "    - Quit the app (Cmd+Q)"
echo "    - Reopen the app"
echo "    - Press Cmd+Option+V"
echo "    ✓ The order should be preserved: C, E, D"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Press Enter when you've completed the tests..."
read

echo ""
echo "🔍 Checking saved data..."
echo ""

# Check UserDefaults to see the order
SAVED_DATA=$(defaults read com.clipboard.history clipboardHistory 2>/dev/null)
if [ $? -eq 0 ]; then
    echo "✅ Data found in UserDefaults"
    echo ""
    echo "Saved items order (checking isPinned=true items):"
    echo "$SAVED_DATA" | grep -A2 "isPinned = 1" | grep "content =" | cut -d'"' -f2
else
    echo "⚠️  No data found in UserDefaults"
fi

echo ""
echo "🏁 Test complete!"
echo ""
echo "Did all drag operations work correctly? (y/n)"
read RESPONSE

if [ "$RESPONSE" = "y" ] || [ "$RESPONSE" = "Y" ]; then
    echo "✅ All tests PASSED! Drag-to-reorder is working! 🎉"
else
    echo "❌ Tests FAILED. Please report the issue."
fi
