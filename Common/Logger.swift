import Foundation
import os.log

enum AppLogger {
    private static let subsystem = "com.clipboard.history"
    
    static let general = OSLog(subsystem: subsystem, category: "General")
    static let clipboard = OSLog(subsystem: subsystem, category: "Clipboard")
    static let localization = OSLog(subsystem: subsystem, category: "Localization")
    static let fileOperations = OSLog(subsystem: subsystem, category: "FileOps")
    
    static func log(_ message: String, log: OSLog = AppLogger.general, type: OSLogType = .default) {
        #if DEBUG
        os_log("%{public}@", log: log, type: type, message)
        #endif
    }
    
    static func error(_ message: String, log: OSLog = AppLogger.general) {
        os_log("%{public}@", log: log, type: .error, message)
    }
}
