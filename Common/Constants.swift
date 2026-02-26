import Foundation

enum AppConstants {
    // Tamanhos padrão
    static let defaultMaxHistoryCount = 20
    static let defaultFileSizeLimit = 5 * 1024 * 1024  // 5MB
    static let defaultFolderSizeLimit = 5 * 1024 * 1024  // 5MB
    
    // Limites de configuração
    static let minHistoryCount = 5
    static let maxHistoryCount = 100
    static let minFileSizeMB = 1
    static let maxFileSizeMB = 50
    static let maxClipboardTextSize = 10 * 1024 * 1024  // 10MB limite para texto
    
    // Intervalos de tempo
    static let clipboardCheckInterval: TimeInterval = 0.5
    static let saveDebounceInterval: TimeInterval = 0.3
    static let settingsSavedMessageDuration: TimeInterval = 1.5
    
    // UserDefaults keys
    enum UserDefaultsKeys {
        static let maxHistoryCount = "maxHistoryCount"
        static let maxFileSize = "maxFileSize"
        static let maxFolderSize = "maxFolderSize"
        static let appLanguage = "appLanguage"
        static let hasLaunchedBefore = "hasLaunchedBefore"
        static let clipboardHistory = "clipboardHistory"
        static let showSourceApp = "showSourceApp"
        static let showCategoryBadge = "showCategoryBadge"
    }
    
    // UI Dimensões
    enum UI {
        static let popoverWidth: CGFloat = 400
        static let popoverHeight: CGFloat = 600
        static let settingsWidth: CGFloat = 400
        static let settingsHeight: CGFloat = 500
    }
    
    // Performance
    enum Performance {
        static let maxConcurrentFileReads = 4
        static let fileSizeCacheSize = 100
    }
}
