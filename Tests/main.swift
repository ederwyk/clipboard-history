import XCTest

// Entry point para executar testes XCTest via linha de comando
// Descobre e executa automaticamente todos os testes registrados

let testSuite = XCTestSuite.default
testSuite.run()

let failureCount = testSuite.testRun?.totalFailureCount ?? 0
let testCount = testSuite.testRun?.testCaseCount ?? 0
let passCount = testCount - Int(failureCount)

print("")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("Executados: \(testCount) | ✅ \(passCount) | ❌ \(failureCount)")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

exit(failureCount > 0 ? 1 : 0)
