import XCTest
@testable import ClipboardHistory

final class HistoryManagerTests: XCTestCase {
    
    var sut: HistoryManager!
    var mockStorage: MockHistoryStorage!
    
    override func setUp() {
        super.setUp()
        mockStorage = MockHistoryStorage()
        sut = HistoryManager(storage: mockStorage, maxCount: 10)
    }
    
    override func tearDown() {
        sut = nil
        mockStorage = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitializationLoadsFromStorage() {
        let items = [
            ClipboardItem(content: "item1"),
            ClipboardItem(content: "item2")
        ]
        mockStorage.savedItems = items
        
        let manager = HistoryManager(storage: mockStorage, maxCount: 10)
        
        XCTAssertEqual(manager.items.count, 2)
        XCTAssertEqual(mockStorage.loadCallCount, 1)
    }
    
    func testInitializationWithMaxCount() {
        XCTAssertEqual(sut.maxCount, 10)
    }
    
    // MARK: - Add Item Tests
    
    func testAddItemInsertsAtBeginning() {
        let item = ClipboardItem(content: "test")
        sut.add(item)
        
        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items.first?.content, "test")
    }
    
    func testAddMultipleItems() {
        sut.add(ClipboardItem(content: "first"))
        sut.add(ClipboardItem(content: "second"))
        sut.add(ClipboardItem(content: "third"))
        
        XCTAssertEqual(sut.items.count, 3)
        XCTAssertEqual(sut.items[0].content, "third")
        XCTAssertEqual(sut.items[1].content, "second")
        XCTAssertEqual(sut.items[2].content, "first")
    }
    
    func testAddDuplicateConsecutiveItems() {
        let item1 = ClipboardItem(content: "duplicate")
        sut.add(item1)
        
        let item2 = ClipboardItem(content: "duplicate")
        sut.add(item2)
        
        // Deve evitar duplicatas consecutivas
        XCTAssertEqual(sut.items.count, 1)
    }
    
    func testAddNonConsecutiveDuplicates() {
        sut.add(ClipboardItem(content: "first"))
        sut.add(ClipboardItem(content: "second"))
        sut.add(ClipboardItem(content: "first")) // Não é consecutivo
        
        XCTAssertEqual(sut.items.count, 3)
    }
    
    // MARK: - Remove Item Tests
    
    func testRemoveExistingItem() {
        let item = ClipboardItem(content: "test")
        sut.add(item)
        
        XCTAssertEqual(sut.items.count, 1)
        
        sut.remove(item)
        
        XCTAssertEqual(sut.items.count, 0)
    }
    
    func testRemoveNonExistentItem() {
        sut.add(ClipboardItem(content: "existing"))
        let nonExistent = ClipboardItem(content: "other")
        
        sut.remove(nonExistent)
        
        XCTAssertEqual(sut.items.count, 1)
    }
    
    // MARK: - Clear Tests
    
    func testClearRemovesAllItems() {
        sut.add(ClipboardItem(content: "1"))
        sut.add(ClipboardItem(content: "2"))
        sut.add(ClipboardItem(content: "3"))
        
        sut.clear()
        
        XCTAssertEqual(sut.items.count, 0)
    }
    
    // MARK: - Max Count Tests
    
    func testTrimsToMaxCount() {
        for i in 1...15 {
            sut.add(ClipboardItem(content: "item\(i)"))
        }
        
        XCTAssertEqual(sut.items.count, 10)
        XCTAssertEqual(sut.items.first?.content, "item15")
        XCTAssertEqual(sut.items.last?.content, "item6")
    }
    
    func testChangingMaxCountTrimsItems() {
        for i in 1...10 {
            sut.add(ClipboardItem(content: "item\(i)"))
        }
        
        sut.maxCount = 5
        
        XCTAssertEqual(sut.items.count, 5)
    }
    
    // MARK: - Persistence Tests
    
    func testAddItemTriggersAsyncSave() {
        let expectation = self.expectation(description: "Save called")
        
        sut.add(ClipboardItem(content: "test"))
        
        // Aguardar debounce (300ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            XCTAssertGreaterThan(self.mockStorage.saveCallCount, 0)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0)
    }
    
    func testRemoveItemTriggersAsyncSave() {
        let item = ClipboardItem(content: "test")
        sut.add(item)
        
        let expectation = self.expectation(description: "Save called after remove")
        
        mockStorage.saveCallCount = 0
        sut.remove(item)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            XCTAssertGreaterThan(self.mockStorage.saveCallCount, 0)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0)
    }
}
