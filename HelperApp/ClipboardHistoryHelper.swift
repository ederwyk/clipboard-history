import Cocoa
import Carbon

@main
class ClipboardHistoryHelper: NSObject, NSApplicationDelegate {
    private var eventTap: CFMachPort?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Esconder do Dock
        NSApplication.shared.setActivationPolicy(.accessory)
        
        print("🚀 Helper iniciado!")
        
        // Verificar permissão de acessibilidade
        if !checkAccessibilityPermission() {
            return
        }
        
        // Registrar event tap para capturar atalho
        registerEventTap()
        
        // Verificar status do app principal
        checkMainAppStatus()
        
        print("✅ Helper configurado e pronto!")
    }
    
    private func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if !isTrusted {
            print("⚠️  Permissão de acessibilidade necessária!")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                let alert = NSAlert()
                alert.messageText = "Permissão de Acessibilidade Necessária"
                alert.informativeText = "O ClipboardHistory Helper precisa de permissão de acessibilidade para capturar o atalho global Cmd+Option+V.\n\nPor favor, habilite o acesso em:\nConfigurações do Sistema > Privacidade e Segurança > Acessibilidade\n\nDepois, reinicie o helper."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "Abrir Configurações")
                alert.addButton(withTitle: "Sair")
                
                let response = alert.runModal()
                if response == .alertFirstButtonReturn {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                }
                NSApplication.shared.terminate(nil)
            }
            return false
        }
        
        print("✅ Permissão de acessibilidade concedida!")
        return true
    }
    
    private func registerEventTap() {
        print("🔧 Registrando event tap para Cmd+Option+V...")
        
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                guard type == .keyDown else {
                    return Unmanaged.passRetained(event)
                }
                
                let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
                let flags = event.flags
                
                // V key = 9, Cmd+Option
                if keyCode == 9 && flags.contains(.maskCommand) && flags.contains(.maskAlternate) {
                    print("🔥 Atalho Cmd+Option+V capturado!")
                    
                    if let helper = Unmanaged<ClipboardHistoryHelper>.fromOpaque(refcon!).takeUnretainedValue() as ClipboardHistoryHelper? {
                        DispatchQueue.main.async {
                            helper.handleHotKey()
                        }
                    }
                    
                    // Consumir o evento para que não seja processado por outras apps
                    return nil
                }
                
                return Unmanaged.passRetained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            print("❌ Falha ao criar event tap!")
            showError("Falha ao criar event tap. Verifique as permissões de acessibilidade.")
            return
        }
        
        self.eventTap = eventTap
        
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
        
        print("✅ Event tap registrado com sucesso!")
    }
    
    private func handleHotKey() {
        print("🎯 handleHotKey chamado!")
        
        // Verificar se o app principal está rodando
        let isRunning = NSWorkspace.shared.runningApplications.contains { app in
            app.bundleIdentifier == "com.clipboard.history"
        }
        
        print("📱 Main app running: \(isRunning)")
        
        if !isRunning {
            print("🚀 Lançando app principal...")
            launchMainApp()
        } else {
            print("💬 Enviando notificação para toggle...")
            DistributedNotificationCenter.default().post(
                name: NSNotification.Name("ToggleClipboardHistory"),
                object: nil
            )
        }
    }
    
    private func launchMainApp() {
        let appPath = "/Applications/ClipboardHistory.app"
        
        if FileManager.default.fileExists(atPath: appPath) {
            print("✅ Abrindo app de: \(appPath)")
            NSWorkspace.shared.openApplication(
                at: URL(fileURLWithPath: appPath),
                configuration: NSWorkspace.OpenConfiguration()
            ) { app, error in
                if let error = error {
                    print("❌ Erro ao lançar app: \(error)")
                } else {
                    print("✅ App lançado com sucesso!")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        DistributedNotificationCenter.default().post(
                            name: NSNotification.Name("ToggleClipboardHistory"),
                            object: nil
                        )
                    }
                }
            }
        } else {
            print("❌ App não encontrado em: \(appPath)")
            showError("App principal não encontrado em /Applications")
        }
    }
    
    private func checkMainAppStatus() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(appTerminated),
            name: NSWorkspace.didTerminateApplicationNotification,
            object: nil
        )
    }
    
    @objc private func appTerminated(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else {
            return
        }
        
        if app.bundleIdentifier == "com.clipboard.history" {
            print("📱 App principal foi encerrado, helper continua ativo")
        }
    }
    
    private func showError(_ message: String) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Erro no ClipboardHistory Helper"
            alert.informativeText = message
            alert.alertStyle = .critical
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
    
    deinit {
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
        }
    }
}
