import XCTest
@testable import ClipboardHistory

final class CrashReporterTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        CrashReporter.initialize()
    }
    
    func testInitialization() {
        // Initialization should not crash
        XCTAssertNoThrow(CrashReporter.initialize())
    }
    
    func testLogError() {
        let error = NSError(
            domain: "TestDomain",
            code: 123,
            userInfo: [NSLocalizedDescriptionKey: "Test error"]
        )
        
        // Should not crash
        XCTAssertNoThrow(CrashReporter.logError(error))
    }
    
    func testLogErrorWithContext() {
        let error = NSError(
            domain: "TestDomain",
            code: 456,
            userInfo: [NSLocalizedDescriptionKey: "Test error with context"]
        )
        
        let context = "Testing error logging with additional context"
        
        // Should not crash
        XCTAssertNoThrow(CrashReporter.logError(error, context: context))
    }
    
    func testLogMultipleErrors() {
        let errors = [
            NSError(domain: "Domain1", code: 1, userInfo: [NSLocalizedDescriptionKey: "Error 1"]),
            NSError(domain: "Domain2", code: 2, userInfo: [NSLocalizedDescriptionKey: "Error 2"]),
            NSError(domain: "Domain3", code: 3, userInfo: [NSLocalizedDescriptionKey: "Error 3"])
        ]
        
        for error in errors {
            XCTAssertNoThrow(CrashReporter.logError(error))
        }
    }
    
    func testGenerateCrashReportEmail() {
        let error = NSError(
            domain: "TestDomain",
            code: 789,
            userInfo: [
                NSLocalizedDescriptionKey: "Test crash",
                NSLocalizedFailureReasonErrorKey: "Testing"
            ]
        )
        
        let emailURL = CrashReporter.generateCrashReportEmail(for: error)
        
        // Should generate a valid mailto URL
        XCTAssertNotNil(emailURL, "Should generate email URL")
        XCTAssertTrue(emailURL?.scheme == "mailto", "Should be mailto URL")
        XCTAssertTrue(emailURL?.absoluteString.contains("ederwyk@gmail.com") ?? false, 
                     "Should contain developer email")
        XCTAssertTrue(emailURL?.absoluteString.contains("subject=") ?? false, 
                     "Should contain subject")
        XCTAssertTrue(emailURL?.absoluteString.contains("body=") ?? false, 
                     "Should contain body")
    }
    
    func testCrashReportEmailContainsAppInfo() {
        let error = NSError(domain: "TestDomain", code: 1, 
                          userInfo: [NSLocalizedDescriptionKey: "Test"])
        
        let emailURL = CrashReporter.generateCrashReportEmail(for: error)
        
        guard let url = emailURL else {
            XCTFail("Should generate email URL")
            return
        }
        
        let urlString = url.absoluteString
        
        // Should contain app version info
        XCTAssertTrue(urlString.contains("Version") || urlString.contains("version"),
                     "Should contain version info")
    }
    
    func testCrashReportEmailWithLongError() {
        let longDescription = String(repeating: "Error description ", count: 100)
        let error = NSError(
            domain: "TestDomain",
            code: 999,
            userInfo: [NSLocalizedDescriptionKey: longDescription]
        )
        
        // Should handle long error descriptions
        XCTAssertNoThrow(CrashReporter.generateCrashReportEmail(for: error))
    }
    
    func testCrashReportEmailWithSpecialCharacters() {
        let description = "Error with special chars: 日本語 🚀 \"quotes\" & symbols"
        let error = NSError(
            domain: "TestDomain",
            code: 111,
            userInfo: [NSLocalizedDescriptionKey: description]
        )
        
        let emailURL = CrashReporter.generateCrashReportEmail(for: error)
        
        // Should encode special characters properly
        XCTAssertNotNil(emailURL, "Should generate URL even with special chars")
    }
    
    func testLogErrorDoesNotThrow() {
        // Even with nil or invalid data, should not throw
        let invalidError = NSError(domain: "", code: 0, userInfo: nil)
        XCTAssertNoThrow(CrashReporter.logError(invalidError))
    }
    
    func testMultipleInitializationCalls() {
        // Multiple initialization calls should be safe
        CrashReporter.initialize()
        CrashReporter.initialize()
        CrashReporter.initialize()
        
        // Should not crash
        XCTAssertTrue(true)
    }
}
