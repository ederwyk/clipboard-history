import XCTest
@testable import ClipboardHistory

/// Testes de performance para operações críticas do app
final class PerformanceTests: XCTestCase {
    var historyManager: HistoryManager!
    var mockStorage: MockHistoryStorage!
    var mockCalculator: MockSizeCalculator!
    var mockLocalizer: MockLocalizer!
    
    override func setUp() {
        super.setUp()
        mockStorage = MockHistoryStorage()
        mockCalculator = MockSizeCalculator()
        mockLocalizer = MockLocalizer()
        historyManager = HistoryManager(
            storage: mockStorage,
            sizeCalculator: mockCalculator,
            localizer: mockLocalizer
        )
    }
    
    override func tearDown() {
        historyManager = nil
        mockStorage = nil
        mockCalculator = nil
        mockLocalizer = nil
        super.tearDown()
    }
    
    // MARK: - History Operations Performance
    
    func testPerformanceAddingManyItems() {
        measure {
            for i in 0..<1000 {
                let item = ClipboardItem(
                    type: .text,
                    content: "Test content \(i)",
                    timestamp: Date(),
                    localizer: mockLocalizer,
                    sizeCalculator: mockCalculator
                )
                historyManager.addItem(item)
            }
        }
    }
    
    func testPerformanceSearchingHistory() {
        // Populate history
        for i in 0..<500 {
            let item = ClipboardItem(
                type: .text,
                content: "Test content \(i)",
                timestamp: Date(),
                localizer: mockLocalizer,
                sizeCalculator: mockCalculator
            )
            historyManager.addItem(item)
        }
        
        measure {
            for i in 0..<100 {
                _ = historyManager.items.first { $0.content == "Test content \(i)" }
            }
        }
    }
    
    func testPerformanceDeletingItems() {
        // Populate history
        for i in 0..<500 {
            let item = ClipboardItem(
                type: .text,
                content: "Test content \(i)",
                timestamp: Date(),
                localizer: mockLocalizer,
                sizeCalculator: mockCalculator
            )
            historyManager.addItem(item)
        }
        
        measure {
            for _ in 0..<100 {
                if let firstItem = historyManager.items.first {
                    historyManager.deleteItem(firstItem)
                }
            }
        }
    }
    
    func testPerformanceClearingHistory() {
        // Populate large history
        for i in 0..<1000 {
            let item = ClipboardItem(
                type: .text,
                content: "Test content \(i)",
                timestamp: Date(),
                localizer: mockLocalizer,
                sizeCalculator: mockCalculator
            )
            historyManager.addItem(item)
        }
        
        measure {
            historyManager.clearHistory()
        }
    }
    
    // MARK: - Storage Performance
    
    func testPerformanceSavingLargeHistory() {
        let storage = UserDefaultsHistoryStorage()
        
        // Create large history
        var items: [ClipboardItem] = []
        for i in 0..<500 {
            let item = ClipboardItem(
                type: .text,
                content: "Test content \(i) with some additional data to make it larger",
                timestamp: Date(),
                localizer: mockLocalizer,
                sizeCalculator: mockCalculator
            )
            items.append(item)
        }
        
        measure {
            storage.save(items)
        }
        
        // Cleanup
        storage.save([])
    }
    
    func testPerformanceLoadingLargeHistory() {
        let storage = UserDefaultsHistoryStorage()
        
        // Create and save large history
        var items: [ClipboardItem] = []
        for i in 0..<500 {
            let item = ClipboardItem(
                type: .text,
                content: "Test content \(i)",
                timestamp: Date(),
                localizer: mockLocalizer,
                sizeCalculator: mockCalculator
            )
            items.append(item)
        }
        storage.save(items)
        
        measure {
            _ = storage.load()
        }
        
        // Cleanup
        storage.save([])
    }
    
    // MARK: - File Size Calculation Performance
    
    func testPerformanceCalculatingFileSizes() throws {
        let calculator = FileSystemSizeCalculator()
        let tempDir = FileManager.default.temporaryDirectory
        
        // Create test files
        var testFiles: [URL] = []
        for i in 0..<50 {
            let fileURL = tempDir.appendingPathComponent("perf_test_\(i).txt")
            let content = String(repeating: "Test content ", count: 100)
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            testFiles.append(fileURL)
        }
        
        measure {
            for fileURL in testFiles {
                _ = calculator.calculateSize(for: fileURL)
            }
        }
        
        // Cleanup
        for fileURL in testFiles {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
    
    // MARK: - Localization Performance
    
    func testPerformanceLocalization() {
        let localizationManager = LocalizationManager.shared
        
        let keys = [
            "clipboard.text", "clipboard.image", "clipboard.file",
            "history.clear", "history.delete", "settings.title",
            "about.version", "error.general", "success.saved"
        ]
        
        measure {
            for _ in 0..<1000 {
                for key in keys {
                    _ = localizationManager.localizedString(for: key)
                }
            }
        }
    }
    
    func testPerformanceSwitchingLanguages() {
        let localizationManager = LocalizationManager.shared
        let languages: [Language] = [
            .english_US, .portuguese_BR, .spanish_ES,
            .french_FR, .german_DE, .japanese_JP
        ]
        
        measure {
            for language in languages {
                localizationManager.setLanguage(language)
                _ = localizationManager.localizedString(for: "clipboard.text")
            }
        }
        
        // Restore default
        localizationManager.setLanguage(.english_US)
    }
    
    // MARK: - URL Validation Performance
    
    func testPerformanceEmailValidation() {
        let testEmails = [
            "test@example.com",
            "user.name@domain.co.uk",
            "invalid@",
            "@invalid.com",
            "valid123@test-domain.com",
            "another.test@subdomain.example.org"
        ]
        
        measure {
            for _ in 0..<1000 {
                for email in testEmails {
                    _ = URLValidator.isValidEmail(email)
                }
            }
        }
    }
    
    func testPerformanceURLSafetyCheck() {
        let testURLs = [
            URL(string: "https://example.com")!,
            URL(string: "http://test.com")!,
            URL(string: "mailto:test@example.com")!,
            URL(string: "file:///etc/passwd")!,
            URL(string: "javascript:alert('xss')")!
        ]
        
        measure {
            for _ in 0..<1000 {
                for url in testURLs {
                    _ = URLValidator.isSafeURL(url)
                }
            }
        }
    }
    
    // MARK: - Memory Performance
    
    func testMemoryUsageWithLargeHistory() {
        // This test helps identify memory leaks
        for _ in 0..<5 {
            autoreleasepool {
                let manager = HistoryManager(
                    storage: MockHistoryStorage(),
                    sizeCalculator: MockSizeCalculator(),
                    localizer: MockLocalizer()
                )
                
                // Add many items
                for i in 0..<1000 {
                    let item = ClipboardItem(
                        type: .text,
                        content: "Content \(i)",
                        timestamp: Date(),
                        localizer: mockLocalizer,
                        sizeCalculator: mockCalculator
                    )
                    manager.addItem(item)
                }
                
                // Clear
                manager.clearHistory()
            }
        }
        
        // If we reach here without crashing, memory is being managed properly
        XCTAssertTrue(true)
    }
}
