import Foundation
@testable import ClipboardHistory

// MARK: - Mock Clipboard Monitor for Testing

final class MockClipboardMonitor: ClipboardMonitoring {
    var onClipboardChange: ((ClipboardItem) -> Void)?
    var isMonitoring = false
    var startCallCount = 0
    var stopCallCount = 0
    
    func startMonitoring() {
        startCallCount += 1
        isMonitoring = true
    }
    
    func stopMonitoring() {
        stopCallCount += 1
        isMonitoring = false
    }
    
    // Helper para simular mudança no clipboard
    func simulateClipboardChange(_ item: ClipboardItem) {
        onClipboardChange?(item)
    }
}
