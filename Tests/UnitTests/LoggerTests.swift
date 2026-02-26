import XCTest
import os.log
@testable import ClipboardHistory

final class LoggerTests: XCTestCase {
    
    func testLoggerInitialization() {
        let logger = AppLogger.shared
        XCTAssertNotNil(logger)
    }
    
    func testLogInfo() {
        // Test that info logs don't crash
        XCTAssertNoThrow(AppLogger.info("Test info message"))
        XCTAssertNoThrow(AppLogger.info("Test with value: \(42)"))
    }
    
    func testLogWarning() {
        // Test that warning logs don't crash
        XCTAssertNoThrow(AppLogger.warning("Test warning message"))
        XCTAssertNoThrow(AppLogger.warning("Warning with data: \(["key": "value"])"))
    }
    
    func testLogError() {
        // Test that error logs don't crash
        XCTAssertNoThrow(AppLogger.error("Test error message"))
        
        let error = NSError(domain: "TestDomain", code: 100, userInfo: [
            NSLocalizedDescriptionKey: "Test error"
        ])
        XCTAssertNoThrow(AppLogger.error("Error occurred", error: error))
    }
    
    func testLogDebug() {
        // Test that debug logs don't crash
        XCTAssertNoThrow(AppLogger.debug("Test debug message"))
        XCTAssertNoThrow(AppLogger.debug("Debug info: \(Date())"))
    }
    
    func testLogCategories() {
        // Test different categories
        XCTAssertNoThrow(AppLogger.info("Clipboard event", category: .clipboard))
        XCTAssertNoThrow(AppLogger.info("History event", category: .history))
        XCTAssertNoThrow(AppLogger.info("Storage event", category: .storage))
        XCTAssertNoThrow(AppLogger.info("UI event", category: .ui))
    }
    
    func testLogWithLongMessage() {
        let longMessage = String(repeating: "A", count: 1000)
        XCTAssertNoThrow(AppLogger.info(longMessage))
    }
    
    func testLogWithSpecialCharacters() {
        XCTAssertNoThrow(AppLogger.info("Special chars: 日本語 🚀 emoji"))
        XCTAssertNoThrow(AppLogger.info("Quotes: \"test\" 'test'"))
        XCTAssertNoThrow(AppLogger.info("Newlines:\nLine 1\nLine 2"))
    }
    
    func testLogPerformance() {
        measure {
            for _ in 0..<100 {
                AppLogger.info("Performance test log")
            }
        }
    }
}
