import AppKit
import Foundation

// MARK: - Clipboard Monitor (Single Responsibility)

final class ClipboardMonitor: ClipboardMonitoring {
    var onClipboardChange: ((ClipboardItem) -> Void)?
    
    private var timer: Timer?
    private var lastChangeCount: Int
    private let pasteboard = NSPasteboard.general
    private let sizeCalculator: FileSizeCalculating
    private let localizer: Localizing
    
    init(sizeCalculator: FileSizeCalculating, localizer: Localizing) {
        self.sizeCalculator = sizeCalculator
        self.localizer = localizer
        self.lastChangeCount = pasteboard.changeCount
    }
    
    func startMonitoring() {
        timer = Timer.scheduledTimer(
            withTimeInterval: AppConstants.clipboardCheckInterval,
            repeats: true
        ) { [weak self] _ in
            self?.checkClipboard()
        }
        AppLogger.log("Clipboard monitoring started", log: AppLogger.clipboard)
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
        AppLogger.log("Clipboard monitoring stopped", log: AppLogger.clipboard)
    }
    
    private func checkClipboard() {
        let currentChangeCount = pasteboard.changeCount
        
        guard currentChangeCount != lastChangeCount else { return }
        lastChangeCount = currentChangeCount
        
        // Capturar app de origem (app ativo no momento da cópia)
        let frontApp = NSWorkspace.shared.frontmostApplication
        let sourceAppName = frontApp?.localizedName
        let sourceAppBundleId = frontApp?.bundleIdentifier
        
        // Detectar tipo de conteúdo
        // Se o pasteboard tem texto (potencialmente com rich text), preferir texto sobre imagem
        // Browsers e apps como Word colocam TIFF/PNG no pasteboard junto com RTF/HTML
        // Se detectarmos imagem primeiro, perdemos a formatação rica
        let hasText = pasteboard.string(forType: .string) != nil
        
        let item: ClipboardItem?
        if hasText {
            // Prioridade: Arquivos > Texto (com rich text) > Imagem
            item = detectFiles(sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId) ?? detectText(sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId) ?? detectImage(sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
        } else {
            // Sem texto: Arquivos > Imagem
            item = detectFiles(sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId) ?? detectImage(sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
        }
        
        if let item = item {
            onClipboardChange?(item)
        }
    }
    
    private func detectFiles(sourceAppName: String?, sourceAppBundleId: String?) -> ClipboardItem? {
        guard let filePaths = pasteboard.propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String],
              !filePaths.isEmpty else {
            return nil
        }
        
        let fileURLs = filePaths.map { URL(fileURLWithPath: $0) }
        return ClipboardItem(fileURLs: fileURLs, sizeCalculator: sizeCalculator, localizer: localizer, sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
    }
    
    private func detectImage(sourceAppName: String?, sourceAppBundleId: String?) -> ClipboardItem? {
        guard let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)?.first as? NSImage else {
            return nil
        }
        return ClipboardItem(image: image, localizer: localizer, sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
    }
    
    private func detectText(sourceAppName: String?, sourceAppBundleId: String?) -> ClipboardItem? {
        guard let content = pasteboard.string(forType: .string),
              !content.isEmpty else {
            return nil
        }
        
        // Proteção contra clipboard bomb (DoS)
        guard content.count <= AppConstants.maxClipboardTextSize else {
            AppLogger.error("Clipboard text too large (\(content.count) bytes), skipping", log: AppLogger.clipboard)
            return nil
        }
        
        // Capturar TODOS os formatos disponíveis no pasteboard
        var pasteboardTypes: [String] = []
        var pasteboardData: [String: Data] = [:]
        
        if let types = pasteboard.types {
            for type in types {
                let typeString = type.rawValue
                
                // Verificar se é um tipo de texto rico (nunca filtrar estes)
                let lowType = typeString.lowercased()
                let isRichTextType = lowType.contains("rtf") || lowType.contains("rtfd") || lowType.contains("html") || lowType.contains("rich text")
                
                // Ignorar tipos internos do sistema e temporários, mas NUNCA filtrar rich text
                if !isRichTextType && (typeString.contains("NeXT") || 
                   typeString.contains("CorePasteboardFlavorType") ||
                   typeString.contains("dyn.")) {
                    continue
                }
                
                // Tentar obter os dados para este tipo
                if let data = pasteboard.data(forType: type) {
                    if data.count <= AppConstants.maxClipboardTextSize {
                        pasteboardTypes.append(typeString)
                        pasteboardData[typeString] = data
                        AppLogger.log("Captured pasteboard type: \(typeString) (\(data.count) bytes)", log: AppLogger.clipboard)
                    }
                }
            }
        }
        
        // Fallback: garantir captura explícita de RTF e HTML usando tipos conhecidos
        let knownRichTypes: [(NSPasteboard.PasteboardType, String)] = [
            (.rtf, "public.rtf"),
            (.html, "public.html"),
            (NSPasteboard.PasteboardType("com.apple.flat-rtfd"), "com.apple.flat-rtfd")
        ]
        
        for (pbType, key) in knownRichTypes {
            if pasteboardData[key] == nil, let data = pasteboard.data(forType: pbType), data.count > 0 {
                if data.count <= AppConstants.maxClipboardTextSize {
                    pasteboardTypes.append(key)
                    pasteboardData[key] = data
                    AppLogger.log("Fallback captured: \(key) (\(data.count) bytes)", log: AppLogger.clipboard)
                }
            }
        }
        
        // Se capturamos múltiplos formatos, usar o novo inicializador
        if !pasteboardTypes.isEmpty {
            AppLogger.log("Creating ClipboardItem with \(pasteboardTypes.count) types: \(pasteboardTypes.joined(separator: ", "))", log: AppLogger.clipboard)
            return ClipboardItem(content: content, pasteboardTypes: pasteboardTypes, pasteboardData: pasteboardData, sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
        }
        
        AppLogger.log("Creating simple ClipboardItem (no rich formats)", log: AppLogger.clipboard)
        return ClipboardItem(content: content, sourceAppName: sourceAppName, sourceAppBundleId: sourceAppBundleId)
    }
}
