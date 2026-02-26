import Foundation
@testable import ClipboardHistory

// MARK: - Mock Storage for Testing

final class MockHistoryStorage: HistoryPersistence {
    var savedItems: [ClipboardItem] = []
    var shouldFailSave = false
    var shouldFailLoad = false
    var saveCallCount = 0
    var loadCallCount = 0
    
    func save(_ items: [ClipboardItem]) {
        saveCallCount += 1
        if shouldFailSave {
            return
        }
        savedItems = items
    }
    
    func load() -> [ClipboardItem] {
        loadCallCount += 1
        if shouldFailLoad {
            return []
        }
        return savedItems
    }
}
