import Foundation
@testable import ClipboardHistory

// MARK: - Mock Size Calculator for Testing

final class MockSizeCalculator: FileSizeCalculating {
    var mockSizes: [URL: Int64] = [:]
    var calculateCallCount = 0
    
    func calculateSize(at url: URL) -> Int64 {
        calculateCallCount += 1
        return mockSizes[url] ?? 1024
    }
    
    func formatSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
