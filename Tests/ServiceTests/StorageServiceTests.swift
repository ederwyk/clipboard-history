import XCTest
@testable import ClipboardHistory

final class StorageServiceTests: XCTestCase {
    
    var sut: UserDefaultsHistoryStorage!
    let testKey = "test_clipboard_history"
    
    override func setUp() {
        super.setUp()
        sut = UserDefaultsHistoryStorage(key: testKey)
        // Limpar dados de teste anteriores
        UserDefaults.standard.removeObject(forKey: testKey)
    }
    
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: testKey)
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Save Tests
    
    func testSaveEmptyArray() {
        sut.save([])
        let loaded = sut.load()
        
        XCTAssertEqual(loaded.count, 0)
    }
    
    func testSaveSingleItem() {
        let item = ClipboardItem(content: "test")
        sut.save([item])
        
        let loaded = sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.content, "test")
    }
    
    func testSaveMultipleItems() {
        let items = [
            ClipboardItem(content: "first"),
            ClipboardItem(content: "second"),
            ClipboardItem(content: "third")
        ]
        
        sut.save(items)
        let loaded = sut.load()
        
        XCTAssertEqual(loaded.count, 3)
        XCTAssertEqual(loaded[0].content, "first")
        XCTAssertEqual(loaded[1].content, "second")
        XCTAssertEqual(loaded[2].content, "third")
    }
    
    func testSaveOverwritesPreviousData() {
        sut.save([ClipboardItem(content: "old")])
        sut.save([ClipboardItem(content: "new")])
        
        let loaded = sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.content, "new")
    }
    
    // MARK: - Load Tests
    
    func testLoadWithNoData() {
        let loaded = sut.load()
        XCTAssertEqual(loaded.count, 0)
    }
    
    func testLoadPreservesItemProperties() {
        let original = ClipboardItem(content: "test content")
        sut.save([original])
        
        let loaded = sut.load()
        
        XCTAssertEqual(loaded.count, 1)
        let loadedItem = loaded.first!
        XCTAssertEqual(loadedItem.id, original.id)
        XCTAssertEqual(loadedItem.content, original.content)
        XCTAssertEqual(loadedItem.type, original.type)
    }
    
    // MARK: - Size Calculator Tests
    
    func testFileSystemSizeCalculator() {
        let calculator = FileSystemSizeCalculator()
        
        // Criar arquivo temporário para teste
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test_\(UUID().uuidString).txt")
        let testContent = "Hello World"
        
        try? testContent.write(to: testFile, atomically: true, encoding: .utf8)
        
        let size = calculator.calculateSize(at: testFile)
        
        XCTAssertGreaterThan(size, 0)
        XCTAssertEqual(size, Int64(testContent.utf8.count))
        
        // Cleanup
        try? FileManager.default.removeItem(at: testFile)
    }
    
    func testFormatSize() {
        let calculator = FileSystemSizeCalculator()
        
        let formatted1KB = calculator.formatSize(1024)
        XCTAssertTrue(formatted1KB.contains("KB") || formatted1KB.contains("bytes"))
        
        let formatted1MB = calculator.formatSize(1024 * 1024)
        XCTAssertTrue(formatted1MB.contains("MB"))
        
        let formatted1GB = calculator.formatSize(1024 * 1024 * 1024)
        XCTAssertTrue(formatted1GB.contains("GB"))
    }
    
    func testCalculateSizeForNonExistentFile() {
        let calculator = FileSystemSizeCalculator()
        let fakeURL = URL(fileURLWithPath: "/nonexistent/file.txt")
        
        let size = calculator.calculateSize(at: fakeURL)
        XCTAssertEqual(size, 0)
    }
}
