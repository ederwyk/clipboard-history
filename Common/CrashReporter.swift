import Foundation
import AppKit

// MARK: - Error Handler para capturar erros críticos

class CrashReporter {
    static let shared = CrashReporter()
    private var errorLog: [ErrorEntry] = []
    private let maxLogEntries = 50
    
    struct ErrorEntry {
        let timestamp: Date
        let message: String
        let context: String
        let stackTrace: String?
    }
    
    private init() {
        setupExceptionHandler()
    }
    
    private func setupExceptionHandler() {
        NSSetUncaughtExceptionHandler { exception in
            CrashReporter.shared.handleCriticalError(
                message: exception.name.rawValue,
                context: exception.reason ?? "Unknown reason",
                stackTrace: exception.callStackSymbols.joined(separator: "\n")
            )
        }
    }
    
    func logError(message: String, context: String = "", stackTrace: String? = nil) {
        let entry = ErrorEntry(
            timestamp: Date(),
            message: message,
            context: context,
            stackTrace: stackTrace
        )
        
        errorLog.append(entry)
        
        // Manter apenas as últimas N entradas
        if errorLog.count > maxLogEntries {
            errorLog.removeFirst()
        }
        
        AppLogger.error("[\(context)] \(message)", log: AppLogger.general)
    }
    
    func handleCriticalError(message: String, context: String, stackTrace: String? = nil) {
        logError(message: message, context: context, stackTrace: stackTrace)
        
        DispatchQueue.main.async {
            self.showCrashReportDialog(message: message, context: context)
        }
    }
    
    private func showCrashReportDialog(message: String, context: String) {
        let alert = NSAlert()
        alert.messageText = LocalizationManager.shared.localizedString("critical_error")
        alert.informativeText = "\(LocalizationManager.shared.localizedString("critical_error_message"))\n\n\(message)"
        alert.alertStyle = .critical

        alert.addButton(withTitle: LocalizationManager.shared.localizedString("report_bug"))
        alert.addButton(withTitle: LocalizationManager.shared.localizedString("close"))

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            // Dispara notificação para abrir BugReportSheet com mensagem/contexto
            NotificationCenter.default.post(name: Notification.Name("ShowBugReportSheetFromCrash"), object: nil, userInfo: [
                "crashMessage": message,
                "crashContext": context
            ])
        }
    }
    
    // Removido: sendBugReport(crashMessage:crashContext:) - agora o fluxo é via BugReportSheet
    
    private func generateLogReport() -> String {
        var report = ""
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for entry in errorLog {
            report += "\n[\(dateFormatter.string(from: entry.timestamp))] \(entry.context)\n"
            report += "Message: \(entry.message)\n"
            if let stackTrace = entry.stackTrace {
                report += "Stack Trace:\n\(stackTrace)\n"
            }
            report += "---\n"
        }
        
        return report
    }
    
    func getRecentErrors(count: Int = 10) -> [ErrorEntry] {
        return Array(errorLog.suffix(count))
    }
    
    func clearLog() {
        errorLog.removeAll()
    }
}
