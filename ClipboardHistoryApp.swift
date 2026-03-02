import SwiftUI

// NSHostingView subclass que aceita primeiro clique do mouse sem precisar ativar a janela primeiro
class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        return true
    }
}

// NSHostingController customizado que usa FirstMouseHostingView
class FirstMouseHostingController<Content: View>: NSHostingController<Content> {
    override func loadView() {
        let hostingView = FirstMouseHostingView(rootView: rootView)
        self.view = hostingView
    }
}

@main
struct ClipboardHistoryApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
        @objc private func showBugReportSheetFromCrash(_ notification: Notification) {
            guard bugReportWindow == nil else { return } // Evita múltiplas janelas
            let crashMessage = (notification.userInfo?["crashMessage"] as? String) ?? ""
            let crashContext = (notification.userInfo?["crashContext"] as? String) ?? ""
            bugReportCrashMessage = crashMessage
            bugReportCrashContext = crashContext

            let contentView = BugReportSheetWithPrefill(localization: LocalizationManager.shared, prefill: "[CRITICAL ERROR]\n\(crashMessage)\nContext: \(crashContext)") {
                self.bugReportWindow?.close()
                self.bugReportWindow = nil
            }
            let hosting = NSHostingController(rootView: contentView)
            let window = NSWindow(contentViewController: hosting)
            window.title = LocalizationManager.shared.localizedString("report_bug")
            window.setContentSize(NSSize(width: 420, height: 340))
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.isReleasedWhenClosed = false
            window.center()
            window.makeKeyAndOrderFront(nil)
            self.bugReportWindow = window
        }
    private var bugReportWindow: NSWindow?
    @objc private func showBugReportSheetFromMain(_ notification: Notification) {
        guard bugReportWindow == nil else { return }
        let contentView = BugReportSheet(localization: LocalizationManager.shared)
        let hosting = NSHostingController(rootView: contentView)
        let window = NSWindow(contentViewController: hosting)
        window.title = LocalizationManager.shared.localizedString("report_bug")
        window.setContentSize(NSSize(width: 420, height: 340))
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.center()
        window.makeKeyAndOrderFront(nil)
        bugReportWindow = window
    }
    private var bugReportCrashMessage: String? = nil
    private var bugReportCrashContext: String? = nil
    private var statusItem: NSStatusItem?
    private(set) var clipboardManager: ClipboardManager!
    private(set) var hotKeyManager: HotKeyManager!
    private(set) var popover: NSPopover!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(self, selector: #selector(showBugReportSheetFromMain(_:)), name: Notification.Name("ShowBugReportSheetFromMain"), object: nil)
        // Inicializar CrashReporter
        _ = CrashReporter.shared

        // Escutar notificação de erro crítico para abrir BugReportSheet
        NotificationCenter.default.addObserver(self, selector: #selector(showBugReportSheetFromCrash(_:)), name: Notification.Name("ShowBugReportSheetFromCrash"), object: nil)
        
        // Esconder do Dock
        NSApplication.shared.setActivationPolicy(.accessory)
        
        // Criar ícone na barra de menu
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard History")
            button.action = #selector(togglePopover)
            button.target = self
        }
        
        // Inicializar managers
        clipboardManager = ClipboardManager.shared
        hotKeyManager = HotKeyManager.shared
        
        // Configurar popover
        popover = NSPopover()
        let hostingController = FirstMouseHostingController(
            rootView: ClipboardHistoryView()
                .environmentObject(ClipboardManager.shared)
                .environmentObject(LocalizationManager.shared)
        )
        popover.contentViewController = hostingController
        popover.contentSize = NSSize(width: 400, height: 500)
        popover.behavior = .transient
        popover.delegate = self
        
        // Observar mudanças de tamanho
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("UpdatePopoverSize"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updatePopoverSize()
        }
        
        // Registrar atalho Cmd+Option+V (mantido para compatibilidade quando helper não está rodando)
        hotKeyManager.registerHotKey { [weak self] in
            self?.togglePopover()
        }
        
        // Escutar notificação distribuída do helper app
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleToggleFromHelper),
            name: NSNotification.Name("ToggleClipboardHistory"),
            object: nil
        )
        
        // Iniciar monitoramento do clipboard
        clipboardManager.startMonitoring()
        
        // Iniciar helper app se não estiver rodando
        launchHelperAppIfNeeded()
        
        // Configurar auto-launch na primeira execução
        setupAutoLaunchIfNeeded()
    }
    
    private func setupAutoLaunchIfNeeded() {
        let hasLaunchedBefore = UserDefaults.standard.bool(forKey: AppConstants.UserDefaultsKeys.hasLaunchedBefore)
        
        if !hasLaunchedBefore {
            // Habilitar auto-launch por padrão na primeira execução
            AutoLaunchManager.shared.enable()
            // Ativar exibição do app de origem por padrão
            UserDefaults.standard.set(true, forKey: AppConstants.UserDefaultsKeys.showSourceApp)
            UserDefaults.standard.set(true, forKey: AppConstants.UserDefaultsKeys.hasLaunchedBefore)
        }
    }
    
    private func launchHelperAppIfNeeded() {
        // Verificar se o helper já está rodando
        let isHelperRunning = NSWorkspace.shared.runningApplications.contains { app in
            app.bundleIdentifier == "com.clipboard.history.helper"
        }
        
        if !isHelperRunning {
            // Tentar lançar helper da pasta Resources do app principal
            if let helperPath = Bundle.main.path(forResource: "ClipboardHistoryHelper", ofType: "app") {
                let helperURL = URL(fileURLWithPath: helperPath)
                NSWorkspace.shared.openApplication(
                    at: helperURL,
                    configuration: NSWorkspace.OpenConfiguration()
                ) { app, error in
                    if let error = error {
                        print("Erro ao lançar helper app: \(error)")
                    } else {
                        print("Helper app iniciado com sucesso")
                    }
                }
            }
        }
    }
    
    @objc private func handleToggleFromHelper() {
        DispatchQueue.main.async { [weak self] in
            self?.togglePopover()
        }
    }
    
    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }
        
        if popover.isShown {
            popover.performClose(nil)
        } else {
            // Position popover below the menu bar icon
            let buttonWindow = button.window
            let buttonFrame = button.convert(button.bounds, to: nil)
            let screenFrame = buttonWindow?.convertToScreen(buttonFrame) ?? .zero
            
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            
            // Adjust popover window position to ensure it's visible
            if let popoverWindow = popover.contentViewController?.view.window {
                var frame = popoverWindow.frame
                frame.origin.y = screenFrame.origin.y - frame.height - 5
                frame.origin.x = screenFrame.origin.x - (frame.width / 2) + (buttonFrame.width / 2)
                popoverWindow.setFrame(frame, display: true)
            }
            
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
    }
    
    private func updatePopoverSize() {
        let hasPinnedItems = !clipboardManager.pinnedItems.isEmpty
        let newWidth: CGFloat = hasPinnedItems ? 750 : 400
        let newSize = NSSize(width: newWidth, height: 500)
        
        popover.contentSize = newSize
    }
}

extension AppDelegate: NSPopoverDelegate {
    func popoverWillClose(_ notification: Notification) {
        // Notificar views para resetar estado
        NotificationCenter.default.post(name: NSNotification.Name("PopoverWillClose"), object: nil)
    }
}
