import Foundation
import AppKit

// MARK: - History Storage (Single Responsibility)

final class UserDefaultsHistoryStorage: HistoryPersistence {
    private let key: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    init(key: String = AppConstants.UserDefaultsKeys.clipboardHistory) {
        self.key = key
    }
    
    func save(_ items: [ClipboardItem]) {
        guard let encoded = try? encoder.encode(items) else {
            AppLogger.error("Failed to encode history", log: AppLogger.clipboard)
            return
        }
        UserDefaults.standard.set(encoded, forKey: key)
        AppLogger.log("History saved: \(items.count) items", log: AppLogger.clipboard)
    }
    
    func load() -> [ClipboardItem] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? decoder.decode([ClipboardItem].self, from: data) else {
            AppLogger.log("No history found or failed to decode", log: AppLogger.clipboard)
            return []
        }
        AppLogger.log("History loaded: \(decoded.count) items", log: AppLogger.clipboard)
        return decoded
    }
}

// MARK: - File Size Calculator (Single Responsibility)

final class FileSystemSizeCalculator: FileSizeCalculating {
    private let fileManager: FileManager
    
    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }
    
    func calculateSize(at url: URL) -> Int64 {
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory) else {
            return 0
        }
        
        if isDirectory.boolValue {
            return calculateDirectorySize(at: url)
        } else {
            return calculateFileSize(at: url)
        }
    }
    
    func formatSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    private func calculateDirectorySize(at url: URL) -> Int64 {
        var totalSize: Int64 = 0
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            guard let resourceValues = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
                  let isRegularFile = resourceValues.isRegularFile,
                  isRegularFile,
                  let fileSize = resourceValues.fileSize else {
                continue
            }
            totalSize += Int64(fileSize)
        }
        return totalSize
    }
    
    private func calculateFileSize(at url: URL) -> Int64 {
        guard let resourceValues = try? url.resourceValues(forKeys: [.fileSizeKey]),
              let fileSize = resourceValues.fileSize else {
            return 0
        }
        return Int64(fileSize)
    }
}
