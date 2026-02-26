import Foundation
import ServiceManagement

class AutoLaunchManager {
    static let shared = AutoLaunchManager()
    
    private let launchAgentIdentifier = "com.clipboard.history.launcher"
    
    private init() {}
    
    // Verifica se o auto-launch está habilitado
    var isEnabled: Bool {
        get {
            return UserDefaults.standard.bool(forKey: "autoLaunchEnabled")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "autoLaunchEnabled")
        }
    }
    
    // Habilita auto-launch
    func enable() {
        createLaunchAgent()
        isEnabled = true
    }
    
    // Desabilita auto-launch
    func disable() {
        removeLaunchAgent()
        isEnabled = false
    }
    
    // Cria o Launch Agent plist
    private func createLaunchAgent() {
        let launchAgentsPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
        
        // Criar diretório se não existir
        do {
            try FileManager.default.createDirectory(at: launchAgentsPath, withIntermediateDirectories: true)
        } catch {
            AppLogger.error("Failed to create LaunchAgents directory: \(error.localizedDescription)", log: AppLogger.general)
            return
        }
        
        let plistPath = launchAgentsPath.appendingPathComponent("\(launchAgentIdentifier).plist")
        
        guard let appPath = Bundle.main.bundlePath as String? else { return }
        
        // Usar PropertyListSerialization em vez de string interpolation (previne XML injection)
        let plistDict: [String: Any] = [
            "Label": launchAgentIdentifier,
            "ProgramArguments": [
                "/usr/bin/open",
                "-a",
                appPath
            ],
            "RunAtLoad": true,
            "KeepAlive": false
        ]
        
        do {
            let plistData = try PropertyListSerialization.data(fromPropertyList: plistDict, format: .xml, options: 0)
            try plistData.write(to: plistPath)
            AppLogger.log("Launch agent plist created successfully", log: AppLogger.general)
        } catch {
            AppLogger.error("Failed to create launch agent plist: \(error.localizedDescription)", log: AppLogger.general)
            return
        }
        
        // Carregar o Launch Agent usando Process de forma segura
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        task.arguments = ["load", plistPath.path]
        
        do {
            try task.run()
        } catch {
            AppLogger.error("Failed to load launch agent: \(error.localizedDescription)", log: AppLogger.general)
        }
    }
    
    // Remove o Launch Agent
    private func removeLaunchAgent() {
        let launchAgentsPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
        let plistPath = launchAgentsPath.appendingPathComponent("\(launchAgentIdentifier).plist")
        
        // Descarregar o Launch Agent
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        task.arguments = ["unload", plistPath.path]
        
        do {
            try task.run()
        } catch {
            AppLogger.error("Failed to unload launch agent: \(error.localizedDescription)", log: AppLogger.general)
        }
        
        // Remover arquivo
        do {
            try FileManager.default.removeItem(at: plistPath)
            AppLogger.log("Launch agent removed successfully", log: AppLogger.general)
        } catch {
            AppLogger.error("Failed to remove launch agent plist: \(error.localizedDescription)", log: AppLogger.general)
        }
    }
}
