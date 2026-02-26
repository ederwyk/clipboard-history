import Foundation

/// Helper para acessar informações do Info.plist
enum AppInfo {
    private static let bundle = Bundle.main
    private static let infoDictionary = bundle.infoDictionary ?? [:]
    
    // MARK: - Informações Padrão do Bundle
    
    static var appName: String {
        infoDictionary["CFBundleName"] as? String ?? "Clipboard History"
    }
    
    static var appVersion: String {
        infoDictionary["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    static var buildNumber: String {
        infoDictionary["CFBundleVersion"] as? String ?? "1"
    }
    
    static var bundleIdentifier: String {
        bundle.bundleIdentifier ?? "com.clipboard.history"
    }
    
    static var copyright: String {
        infoDictionary["NSHumanReadableCopyright"] as? String ?? "© 2026 All rights reserved"
    }
    
    // MARK: - Informações Customizadas
    
    static var supportEmail: String {
        infoDictionary["SupportEmail"] as? String ?? "ederwyk@gmail.com"
    }
    
    static var developerName: String {
        infoDictionary["DeveloperName"] as? String ?? "Eder"
    }
    
    // MARK: - Informações do Sistema
    
    static var macOSVersion: String {
        ProcessInfo.processInfo.operatingSystemVersionString
    }
    
    static var deviceName: String {
        ProcessInfo.processInfo.hostName
    }
    
    // MARK: - Versão Completa
    
    static var fullVersion: String {
        "\(appVersion) (\(buildNumber))"
    }
}
