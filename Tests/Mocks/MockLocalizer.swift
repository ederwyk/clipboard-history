import Foundation
@testable import ClipboardHistory

// MARK: - Mock Localizer for Testing

final class MockLocalizer: Localizing {
    var mockStrings: [String: String] = [
        "image": "Image",
        "files": "files"
    ]
    var localizedStringCallCount = 0
    var currentLanguage: Language = .english
    
    func localizedString(_ key: String) -> String {
        localizedStringCallCount += 1
        return mockStrings[key] ?? key
    }
    
    var locale: Locale {
        return Locale(identifier: "en_US")
    }
}
