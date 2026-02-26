import XCTest
@testable import ClipboardHistory

final class ClipboardManagerIntegrationTests: XCTestCase {
    
    var sut: ClipboardManager!
    var mockMonitor: MockClipboardMonitor!
    var mockStorage: MockHistoryStorage!
    
    override func setUp() {
        super.setUp()
        mockMonitor = MockClipboardMonitor()
        mockStorage = MockHistoryStorage()
        
        sut = ClipboardManager(
            monitor: mockMonitor,
            storage: mockStorage,
            sizeCalculator: MockSizeCalculator(),
            localizer: MockLocalizer()
        )
    }
    
    override func tearDown() {
        sut = nil
        mockMonitor = nil
        mockStorage = nil
        super.tearDown()
    }
    
    // MARK: - Integration Tests
    
    func testEndToEndClipboardFlow() {
        // 1. Iniciar monitoramento
        sut.startMonitoring()
        XCTAssertTrue(mockMonitor.isMonitoring)
        
        // 2. Simular mudança no clipboard
        let item = ClipboardItem(content: "Test content")
        mockMonitor.simulateClipboardChange(item)
        
        // 3. Verificar que item foi adicionado ao histórico
        XCTAssertEqual(sut.history.count, 1)
        XCTAssertEqual(sut.history.first?.content, "Test content")
        
        // 4. Aguardar save assíncrono
        let expectation = self.expectation(description: "Save triggered")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertGreaterThan(self.mockStorage.saveCallCount, 0)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1.0)
        
        // 5. Deletar item
        sut.deleteItem(item)
        XCTAssertEqual(sut.history.count, 0)
        
        // 6. Parar monitoramento
        sut.stopMonitoring()
        XCTAssertFalse(mockMonitor.isMonitoring)
    }
    
    func testMultipleClipboardChanges() {
        sut.startMonitoring()
        
        // Adicionar múltiplos items
        for i in 1...5 {
            let item = ClipboardItem(content: "Item \(i)")
            mockMonitor.simulateClipboardChange(item)
        }
        
        XCTAssertEqual(sut.history.count, 5)
        XCTAssertEqual(sut.history.first?.content, "Item 5")
        XCTAssertEqual(sut.history.last?.content, "Item 1")
    }
    
    func testMaxHistoryCountEnforced() {
        sut.maxHistoryCount = 3
        sut.startMonitoring()
        
        for i in 1...5 {
            let item = ClipboardItem(content: "Item \(i)")
            mockMonitor.simulateClipboardChange(item)
        }
        
        XCTAssertEqual(sut.history.count, 3)
        XCTAssertEqual(sut.history.first?.content, "Item 5")
    }
    
    func testClearHistoryFlow() {
        sut.startMonitoring()
        
        // Adicionar items
        for i in 1...3 {
            mockMonitor.simulateClipboardChange(ClipboardItem(content: "Item \(i)"))
        }
        
        XCTAssertEqual(sut.history.count, 3)
        
        // Limpar histórico
        sut.clearHistory()
        
        XCTAssertEqual(sut.history.count, 0)
    }
    
    func testPersistenceAcrossInstances() {
        // Criar primeira instância e adicionar items
        let firstInstance = ClipboardManager(
            monitor: mockMonitor,
            storage: mockStorage,
            sizeCalculator: MockSizeCalculator(),
            localizer: MockLocalizer()
        )
        
        firstInstance.startMonitoring()
        mockMonitor.simulateClipboardChange(ClipboardItem(content: "Persisted item"))
        
        // Aguardar save
        let expectation = self.expectation(description: "Save completed")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Criar segunda instância com o mesmo storage
            let secondInstance = ClipboardManager(
                monitor: self.mockMonitor,
                storage: self.mockStorage,
                sizeCalculator: MockSizeCalculator(),
                localizer: MockLocalizer()
            )
            
            // Verificar que item foi carregado
            XCTAssertEqual(secondInstance.history.count, 1)
            XCTAssertEqual(secondInstance.history.first?.content, "Persisted item")
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0)
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceAddingManyItems() {
        sut.startMonitoring()
        
        measure {
            for i in 0..<100 {
                let item = ClipboardItem(content: "Item \(i)")
                mockMonitor.simulateClipboardChange(item)
            }
        }
    }
    
    func testPerformanceWithLargeHistory() {
        sut.maxHistoryCount = 100
        sut.startMonitoring()
        
        // Preencher histórico
        for i in 0..<100 {
            mockMonitor.simulateClipboardChange(ClipboardItem(content: "Item \(i)"))
        }
        
        measure {
            // Testar operações com histórico grande
            _ = sut.history.count
            sut.deleteItem(sut.history[50])
        }
    }
}
