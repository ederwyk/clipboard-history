#!/bin/bash

echo "🧪 Testing Pin Feature..."
echo ""
echo "This script will:"
echo "1. Build the app"
echo "2. Launch it"
echo "3. Simulate copying some text items"
echo "4. Wait for you to manually test: pin → unpin → pin again → unpin again"
echo ""

# Cleanup old instance
pkill -x ClipboardHistory 2>/dev/null

# Build
echo "🔨 Building app..."
./build.sh > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

echo "✅ Build successful"
echo ""

# Launch app
echo "🚀 Launching app..."
open build/ClipboardHistory.app

sleep 2

# Copy some test items
echo "📋 Copying test items to clipboard..."
echo "Test Item 1" | pbcopy
sleep 0.5

echo "Test Item 2" | pbcopy
sleep 0.5

echo "Test Item 3" | pbcopy
sleep 0.5

echo ""
echo "✅ Test items copied!"
echo ""
echo "🔍 Now test the pin feature manually:"
echo "1. Press Cmd+Option+V to open history"
echo "2. Hover over an item and click the PIN button (yellow pin icon)"
echo "   → Icon should change to ORANGE pin.slash"
echo "3. Click the UNPIN button (orange pin.slash icon)"
echo "   → Icon should change back to YELLOW pin"
echo "4. Pin again → should show ORANGE pin.slash"
echo "5. Unpin again → should show YELLOW pin"
echo ""
echo "Press Ctrl+C to stop watching logs or just close the window"
echo ""

# Watch logs
log stream --predicate 'processImagePath contains "ClipboardHistory"' --style compact 2>/dev/null | grep --line-buffered -E "(Pin|Unpin|toggle)" &
LOG_PID=$!

# Wait for user to finish testing
wait $LOG_PID 2>/dev/null

