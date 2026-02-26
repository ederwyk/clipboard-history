#!/bin/bash

# Script para executar testes do Clipboard History
# Usage: ./run_tests.sh

set -e

echo "🧪 Executando testes do Clipboard History..."
echo ""

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configurações
APP_NAME="ClipboardHistory"
BUILD_DIR="build/tests"
TEST_RESULTS_DIR="$BUILD_DIR/results"
DEVELOPER_DIR=$(xcode-select -p)
XCTEST_FRAMEWORK_PATH="${DEVELOPER_DIR}/Platforms/MacOSX.platform/Developer/Library/Frameworks"
XCTEST_SWIFT_MODULE="${DEVELOPER_DIR}/Platforms/MacOSX.platform/Developer/usr/lib"

# Criar diretórios
mkdir -p "$BUILD_DIR"
mkdir -p "$TEST_RESULTS_DIR"

echo "📦 Compilando código e testes..."

# Compilar código principal + testes
xcrun swiftc \
    -parse-as-library \
    -module-name $APP_NAME \
    -emit-module \
    -emit-library \
    -enable-testing \
    -F "$XCTEST_FRAMEWORK_PATH" \
    -o "$BUILD_DIR/lib$APP_NAME.dylib" \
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
    -framework AppKit \
    -framework SwiftUI \
    -framework Carbon \
    -framework ServiceManagement \
    -Xlinker -rpath -Xlinker @executable_path

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Falha na compilação${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Compilação concluída${NC}"
echo ""

# Compilar e executar cada teste individualmente
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

run_test_file() {
    local test_file=$1
    local test_name=$(basename "$test_file" .swift)
    
    echo "🧪 Executando: $test_name"
    
    # Compilar teste
    xcrun swiftc \
        -I "$BUILD_DIR" \
        -I "$XCTEST_SWIFT_MODULE" \
        -L "$BUILD_DIR" \
        -L "$XCTEST_SWIFT_MODULE" \
        -l$APP_NAME \
        -lXCTestSwiftSupport \
        -F "$XCTEST_FRAMEWORK_PATH" \
        -Xlinker -rpath -Xlinker "$BUILD_DIR" \
        -Xlinker -rpath -Xlinker "$XCTEST_FRAMEWORK_PATH" \
        -Xlinker -rpath -Xlinker "$XCTEST_SWIFT_MODULE" \
        -framework XCTest \
        -framework AppKit \
        -framework SwiftUI \
        Tests/main.swift \
        "$test_file" \
        Tests/Mocks/*.swift \
        -o "$BUILD_DIR/$test_name" \
        2>&1 | tee "$TEST_RESULTS_DIR/$test_name.compile.log"
    
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo -e "${RED}  ❌ Falha na compilação de $test_name${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
        return 1
    fi
    
    # Executar teste
    "$BUILD_DIR/$test_name" 2>&1 | tee "$TEST_RESULTS_DIR/$test_name.run.log"
    
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        echo -e "${GREEN}  ✅ $test_name passou${NC}"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}  ❌ $test_name falhou${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    echo ""
}

# Executar testes unitários
echo "📝 Testes Unitários:"
for test_file in Tests/UnitTests/*.swift; do
    if [ -f "$test_file" ]; then
        run_test_file "$test_file" || true
    fi
done

# Executar testes de serviço
echo "🔧 Testes de Serviço:"
for test_file in Tests/ServiceTests/*.swift; do
    if [ -f "$test_file" ]; then
        run_test_file "$test_file" || true
    fi
done

# Executar testes de integração
echo "🔗 Testes de Integração:"
for test_file in Tests/IntegrationTests/*.swift; do
    if [ -f "$test_file" ]; then
        run_test_file "$test_file" || true
    fi
done

# Resumo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 RESUMO DOS TESTES"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Total:   $TOTAL_TESTS testes"
echo -e "${GREEN}Passou:  $PASSED_TESTS testes${NC}"
echo -e "${RED}Falhou:  $FAILED_TESTS testes${NC}"

if [ $FAILED_TESTS -eq 0 ]; then
    echo ""
    echo -e "${GREEN}🎉 Todos os testes passaram!${NC}"
    exit 0
else
    echo ""
    echo -e "${RED}❌ Alguns testes falharam${NC}"
    echo "Veja os logs em: $TEST_RESULTS_DIR/"
    exit 1
fi
