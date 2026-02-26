import XCTest
import Foundation
@testable import ClipboardHistory

final class ExtensionsTests: XCTestCase {
    var tempDirectory: URL!
    
    override func setUp() {
        super.setUp()
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ExtensionsTests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectory, 
                                                withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDirectory)
        tempDirectory = nil
        super.tearDown()
    }
    
    // MARK: - FileManager Extensions Tests
    
    func testDirectorySizeCalculation() throws {
        // Create test files
        let file1 = tempDirectory.appendingPathComponent("file1.txt")
        let file2 = tempDirectory.appendingPathComponent("file2.txt")
        
        let content1 = "Hello, World!"
        let content2 = "Test content for size calculation"
        
        try content1.write(to: file1, atomically: true, encoding: .utf8)
        try content2.write(to: file2, atomically: true, encoding: .utf8)
        
        let size = try FileManager.default.sizeOfDirectory(at: tempDirectory)
        
        // Size should be greater than 0
        XCTAssertGreaterThan(size, 0, "Directory size should be greater than 0")
        
        // Size should be approximately the sum of file contents
        let expectedSize = content1.count + content2.count
        XCTAssertGreaterThan(size, Int64(expectedSize) - 100, 
                           "Size should be close to expected")
    }
    
    func testEmptyDirectorySize() throws {
        let emptyDir = tempDirectory.appendingPathComponent("empty")
        try FileManager.default.createDirectory(at: emptyDir, 
                                              withIntermediateDirectories: true)
        
        let size = try FileManager.default.sizeOfDirectory(at: emptyDir)
        
        // Empty directory should have size 0 or very small
        XCTAssertLessThanOrEqual(size, 100, "Empty directory should have minimal size")
    }
    
    func testNestedDirectoriesSize() throws {
        // Create nested structure
        let subDir = tempDirectory.appendingPathComponent("subdir")
        try FileManager.default.createDirectory(at: subDir, 
                                              withIntermediateDirectories: true)
        
        let file1 = tempDirectory.appendingPathComponent("root.txt")
        let file2 = subDir.appendingPathComponent("nested.txt")
        
        try "Root file".write(to: file1, atomically: true, encoding: .utf8)
        try "Nested file".write(to: file2, atomically: true, encoding: .utf8)
        
        let totalSize = try FileManager.default.sizeOfDirectory(at: tempDirectory)
        
        // Should include nested files
        XCTAssertGreaterThan(totalSize, 0)
    }
    
    func testFileSizeCalculation() throws {
        let testFile = tempDirectory.appendingPathComponent("test.txt")
        let content = "Test file content"
        try content.write(to: testFile, atomically: true, encoding: .utf8)
        
        let size = try FileManager.default.sizeOfFile(at: testFile)
        
        XCTAssertGreaterThan(size, 0)
        XCTAssertEqual(size, Int64(content.utf8.count))
    }
    
    func testNonExistentDirectoryThrows() {
        let nonExistent = tempDirectory.appendingPathComponent("nonexistent")
        
        XCTAssertThrowsError(try FileManager.default.sizeOfDirectory(at: nonExistent)) { error in
            XCTAssertTrue(error is NSError)
        }
    }
    
    // MARK: - String Extensions Tests
    
    func testStringTruncation() {
        let longString = "This is a very long string that needs to be truncated"
        let truncated = longString.truncated(to: 20)
        
        XCTAssertLessThanOrEqual(truncated.count, 23) // 20 + "..."
        XCTAssertTrue(truncated.hasSuffix("..."))
    }
    
    func testStringTruncationNoChange() {
        let shortString = "Short"
        let truncated = shortString.truncated(to: 20)
        
        XCTAssertEqual(truncated, shortString)
        XCTAssertFalse(truncated.hasSuffix("..."))
    }
    
    func testStringTruncationExactLength() {
        let exactString = String(repeating: "a", count: 20)
        let truncated = exactString.truncated(to: 20)
        
        XCTAssertEqual(truncated, exactString)
    }
    
    func testEmptyStringTruncation() {
        let empty = ""
        let truncated = empty.truncated(to: 10)
        
        XCTAssertEqual(truncated, "")
    }
    
    // MARK: - Array Extensions Tests
    
    func testArraySafeSubscript() {
        let array = [1, 2, 3, 4, 5]
        
        // Valid indices
        XCTAssertEqual(array[safe: 0], 1)
        XCTAssertEqual(array[safe: 2], 3)
        XCTAssertEqual(array[safe: 4], 5)
        
        // Invalid indices
        XCTAssertNil(array[safe: -1])
        XCTAssertNil(array[safe: 5])
        XCTAssertNil(array[safe: 100])
    }
    
    func testEmptyArraySafeSubscript() {
        let empty: [Int] = []
        
        XCTAssertNil(empty[safe: 0])
        XCTAssertNil(empty[safe: -1])
        XCTAssertNil(empty[safe: 1])
    }
    
    func testArrayRemoveDuplicates() {
        let withDuplicates = [1, 2, 2, 3, 3, 3, 4, 5, 5]
        let unique = withDuplicates.removingDuplicates()
        
        XCTAssertEqual(unique, [1, 2, 3, 4, 5])
    }
    
    func testArrayRemoveDuplicatesNoDuplicates() {
        let noDuplicates = [1, 2, 3, 4, 5]
        let result = noDuplicates.removingDuplicates()
        
        XCTAssertEqual(result, noDuplicates)
    }
    
    func testEmptyArrayRemoveDuplicates() {
        let empty: [Int] = []
        let result = empty.removingDuplicates()
        
        XCTAssertEqual(result, [])
    }
    
    // MARK: - Date Extensions Tests
    
    func testRelativeTimeFormatting() {
        let now = Date()
        
        // Just now
        let justNow = now.addingTimeInterval(-5)
        let formatted = justNow.relativeFormat()
        XCTAssertFalse(formatted.isEmpty)
        
        // Minutes ago
        let minutesAgo = now.addingTimeInterval(-120)
        let formattedMinutes = minutesAgo.relativeFormat()
        XCTAssertFalse(formattedMinutes.isEmpty)
    }
    
    func testFutureDate() {
        let future = Date().addingTimeInterval(3600)
        let formatted = future.relativeFormat()
        
        // Should handle future dates gracefully
        XCTAssertFalse(formatted.isEmpty)
    }
}
