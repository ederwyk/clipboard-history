# 🛠️ Guia Rápido de Comandos

Este documento lista todos os comandos úteis para trabalhar com o projeto Clipboard History.

## 📦 Build & Execução

### Compilar o app
```bash
./build.sh
```

### Executar o app compilado
```bash
./build/ClipboardHistory.app/Contents/MacOS/ClipboardHistory
```

### Abrir no Xcode
```bash
open -a Xcode .
```

### Executar via Xcode
```
⌘ + R
```

## 🧪 Testes

### Executar todos os testes
```bash
./run_tests.sh
```

### Gerar relatório de cobertura
```bash
./coverage.sh
```

### Abrir relatório de cobertura no navegador
```bash
./coverage.sh --open
```

### Ver logs de um teste específico
```bash
cat build/tests/results/ClipboardItemTests.run.log
```

### Executar um teste específico manualmente
```bash
# Compilar biblioteca
swiftc -parse-as-library -module-name ClipboardHistory -emit-module -emit-library \
  -o build/libClipboardHistory.dylib \
  Common/*.swift Protocols/*.swift Services/*.swift Models/*.swift Managers/*.swift \
  -framework AppKit -framework SwiftUI -framework Carbon -framework ServiceManagement

# Compilar e executar teste
swiftc -I build -L build -lClipboardHistory \
  -framework XCTest \
  Tests/UnitTests/ClipboardItemTests.swift \
  Tests/Mocks/*.swift \
  -o build/ClipboardItemTests

./build/ClipboardItemTests
```

## 📊 Análise de Código

### Contar linhas de código
```bash
find . -name "*.swift" -not -path "./Tests/*" -not -path "./build/*" | xargs wc -l
```

### Contar linhas de teste
```bash
find Tests -name "*.swift" | xargs wc -l
```

### Encontrar TODOs e FIXMEs
```bash
find . -name "*.swift" -not -path "./build/*" | xargs grep -n "TODO\|FIXME\|XXX"
```

### Arquivos com mais de 500 linhas
```bash
find . -name "*.swift" -not -path "./Tests/*" -not -path "./build/*" \
  -type f -exec wc -l {} \; | awk '$1 > 500 {print $0}'
```

## 🔍 Busca no Código

### Buscar por palavra-chave
```bash
grep -r "keyword" --include="*.swift" --exclude-dir=build .
```

### Buscar por função/classe
```bash
grep -rn "class ClassName\|func functionName" --include="*.swift" .
```

### Listar todos os testes
```bash
grep -rn "func test" Tests/ --include="*.swift"
```

## 🌍 Localização

### Ver todos os idiomas suportados
```bash
ls Localizations/*.json
```

### Verificar arquivo de localização
```bash
cat Localizations/en_US.json | jq .
```

### Comparar chaves entre idiomas
```bash
# Ver chaves do inglês
jq 'keys' Localizations/en_US.json

# Ver chaves do português
jq 'keys' Localizations/pt_BR.json
```

## 🧹 Limpeza

### Limpar builds
```bash
rm -rf build/ .build/
```

### Limpar caches do Xcode
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/
```

### Limpar tudo e rebuild
```bash
rm -rf build/ .build/
./build.sh
```

## 📝 Logs & Debug

### Ver logs do sistema (para o app)
```bash
log show --predicate 'subsystem == "com.clipboard.history"' --last 1h
```

### Seguir logs em tempo real
```bash
log stream --predicate 'subsystem == "com.clipboard.history"'
```

### Ver crash logs
```bash
ls ~/Library/Logs/DiagnosticReports/ | grep ClipboardHistory
```

## 🔧 Desenvolvimento

### Formatar código Swift (se tiver swift-format instalado)
```bash
swift-format format -i -r .
```

### Verificar sintaxe de um arquivo
```bash
swiftc -typecheck Common/Logger.swift
```

### Ver estrutura de um módulo
```bash
swiftc -module-name ClipboardHistory -emit-module \
  Common/*.swift Protocols/*.swift \
  -framework AppKit -framework SwiftUI
swift-api-digester -dump-sdk -module ClipboardHistory
```

## 📋 Info.plist

### Ver valores do Info.plist
```bash
defaults read $(pwd)/ClipboardHistory/Info.plist
```

### Extrair valor específico
```bash
/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" ClipboardHistory/Info.plist
```

## 🚀 Distribuição

### Criar versão de release
```bash
# Build otimizado
swiftc -O -whole-module-optimization \
  -parse-as-library -module-name ClipboardHistory \
  $(find . -name "*.swift" -not -path "./Tests/*" -not -path "./build/*") \
  -framework AppKit -framework SwiftUI -framework Carbon -framework ServiceManagement \
  -o build/ClipboardHistory
```

### Assinar app (se tiver Developer ID)
```bash
codesign --force --deep --sign "Developer ID Application: Your Name" \
  build/ClipboardHistory.app
```

### Verificar assinatura
```bash
codesign -vvv --deep --strict build/ClipboardHistory.app
```

### Criar DMG para distribuição
```bash
hdiutil create -volname "Clipboard History" \
  -srcfolder build/ClipboardHistory.app \
  -ov -format UDZO \
  ClipboardHistory.dmg
```

## 📊 Git & CI/CD

### Ver status do repositório
```bash
git status
```

### Executar testes localmente (como CI faria)
```bash
.github/workflows/test_local.sh  # Se existir
# Ou manualmente:
./run_tests.sh && ./coverage.sh
```

### Ver histórico de commits com testes
```bash
git log --oneline --grep="test"
```

## 🔐 Segurança

### Verificar URLs no código
```bash
grep -rn "URL(string:" --include="*.swift" .
```

### Encontrar potenciais force unwraps
```bash
grep -rn "!" --include="*.swift" . | grep -v "//" | grep -v "/*"
```

### Verificar uso de UserDefaults
```bash
grep -rn "UserDefaults" --include="*.swift" .
```

## 📦 Dependências

### Listar frameworks utilizados
```bash
grep -rn "import " --include="*.swift" . | \
  sed 's/.*import //' | sort -u
```

### Ver símbolos importados de um framework
```bash
nm -g /System/Library/Frameworks/AppKit.framework/AppKit | grep " T "
```

## 💡 Dicas Úteis

### Abrir múltiplos arquivos no Xcode
```bash
open -a Xcode Common/Logger.swift Managers/ClipboardManager.swift
```

### Ver tamanho do binário
```bash
du -h build/ClipboardHistory.app/Contents/MacOS/ClipboardHistory
```

### Comparar versões de arquivos
```bash
diff -u <(git show HEAD:Common/Logger.swift) Common/Logger.swift
```

### Ver dependências entre arquivos
```bash
# Encontrar imports
for file in $(find . -name "*.swift" -not -path "./Tests/*"); do
  echo "=== $file ==="
  grep "^import " "$file"
done
```

## 🎯 Atalhos do Xcode

| Ação | Atalho |
|------|--------|
| Build | ⌘ + B |
| Run | ⌘ + R |
| Test | ⌘ + U |
| Clean | ⌘ + Shift + K |
| Build & Run | ⌘ + R |
| Stop | ⌘ + . |
| Show Navigator | ⌘ + 0-9 |
| Quick Open | ⌘ + Shift + O |
| Find in Project | ⌘ + Shift + F |

## 📚 Recursos

- [Swift Documentation](https://swift.org/documentation/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [XCTest Documentation](https://developer.apple.com/documentation/xctest)
- [macOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/macos)

---

**Dica:** Adicione este arquivo aos seus favoritos para acesso rápido aos comandos mais utilizados!
