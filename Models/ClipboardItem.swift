import Foundation
import AppKit
import SwiftUI

enum ClipboardItemType: String, Codable {
    case text
    case image
    case file
}

enum ClipboardCategory: String, CaseIterable, Codable {
    case all       // Filtro: mostrar todos
    case text      // Texto simples
    case link      // URLs
    case email     // Endereços de email
    case code      // Trechos de código
    case table     // Tabelas HTML (Excel, etc.)
    case image     // Imagens
    case file      // Arquivos e pastas
    case richText  // Texto com formatação rica
    
    var icon: String {
        switch self {
        case .all:      return "square.grid.2x2"
        case .text:     return "doc.text"
        case .link:     return "link"
        case .email:    return "envelope"
        case .code:     return "chevron.left.forwardslash.chevron.right"
        case .table:    return "tablecells"
        case .image:    return "photo"
        case .file:     return "doc.fill"
        case .richText: return "textformat"
        }
    }
    
    var localizationKey: String {
        switch self {
        case .all:      return "category_all"
        case .text:     return "category_text"
        case .link:     return "category_link"
        case .email:    return "category_email"
        case .code:     return "category_code"
        case .table:    return "category_table"
        case .image:    return "category_image"
        case .file:     return "category_file"
        case .richText: return "category_rich_text"
        }
    }
    
    /// Categorias que representam itens reais (excluindo "all")
    static var itemCategories: [ClipboardCategory] {
        return Self.allCases.filter { $0 != .all }
    }
}

struct ClipboardItem: Identifiable, Codable, Equatable {
    let id: UUID
    var content: String
    let timestamp: Date
    let type: ClipboardItemType
    let imageData: Data?
    let fileURLs: [String]?
    let fileDataList: [FileData]?
    let fileTooLarge: Bool?
    var isPinned: Bool
    
    // Suporte para múltiplos formatos (RTF, HTML, etc)
    var pasteboardTypes: [String]?
    var pasteboardData: [String: Data]?
    
    // App de origem da cópia
    let sourceAppName: String?
    let sourceAppBundleId: String?
    
    struct FileData: Codable, Equatable {
        let name: String
        let data: Data?
        let isDirectory: Bool
        let children: [FileData]?
        let skippedDueToSize: Bool?
    }
    
    init(content: String, sourceAppName: String? = nil, sourceAppBundleId: String? = nil) {
        self.id = UUID()
        self.content = content
        self.timestamp = Date()
        self.type = .text
        self.imageData = nil
        self.fileURLs = nil
        self.fileDataList = nil
        self.fileTooLarge = nil
        self.isPinned = false
        self.pasteboardTypes = nil
        self.pasteboardData = nil
        self.sourceAppName = sourceAppName
        self.sourceAppBundleId = sourceAppBundleId
    }
    
    // Novo inicializador que captura todos os formatos do pasteboard
    init(content: String, pasteboardTypes: [String], pasteboardData: [String: Data], sourceAppName: String? = nil, sourceAppBundleId: String? = nil) {
        self.id = UUID()
        self.content = content
        self.timestamp = Date()
        self.type = .text
        self.imageData = nil
        self.fileURLs = nil
        self.fileDataList = nil
        self.fileTooLarge = nil
        self.isPinned = false
        self.pasteboardTypes = pasteboardTypes
        self.pasteboardData = pasteboardData
        self.sourceAppName = sourceAppName
        self.sourceAppBundleId = sourceAppBundleId
    }
    
    init(image: NSImage, localizer: Localizing = LocalizationManager.shared, sourceAppName: String? = nil, sourceAppBundleId: String? = nil) {
        self.id = UUID()
        self.content = "\(localizer.localizedString("image")) \(Int(image.size.width))x\(Int(image.size.height))"
        self.timestamp = Date()
        self.type = .image
        self.imageData = image.tiffRepresentation
        self.fileURLs = nil
        self.fileDataList = nil
        self.fileTooLarge = nil
        self.isPinned = false
        self.pasteboardTypes = nil
        self.pasteboardData = nil
        self.sourceAppName = sourceAppName
        self.sourceAppBundleId = sourceAppBundleId
    }
    
    init(fileURLs: [URL], sizeCalculator: FileSizeCalculating = FileSystemSizeCalculator(), localizer: Localizing = LocalizationManager.shared, sourceAppName: String? = nil, sourceAppBundleId: String? = nil) {
        self.id = UUID()
        
        // Calcular tamanho total
        let totalSize = fileURLs.reduce(0) { total, url in
            return total + sizeCalculator.calculateSize(at: url)
        }
        
        let fileNames = fileURLs.map { $0.lastPathComponent }.joined(separator: ", ")
        let sizeStr = sizeCalculator.formatSize(totalSize)
        
        if fileURLs.count == 1 {
            self.content = "\(fileNames) (\(sizeStr))"
        } else {
            self.content = "\(fileURLs.count) \(localizer.localizedString("files")) (\(sizeStr))"
        }
        
        self.timestamp = Date()
        self.type = .file
        self.imageData = nil
        self.fileURLs = fileURLs.map { $0.path }
        
        // Obter limites de tamanho
        let maxFileSize = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.maxFileSize)
        let fileSizeLimit = maxFileSize > 0 ? maxFileSize : AppConstants.defaultFileSizeLimit
        let maxFolderSize = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.maxFolderSize)
        let folderSizeLimit = maxFolderSize > 0 ? maxFolderSize : AppConstants.defaultFolderSizeLimit
        
        // Guardar dados dos arquivos recursivamente
        var filesData: [FileData] = []
        var anyTooLarge = false
        for url in fileURLs {
            if let fileData = Self.readFileRecursively(at: url, fileSizeLimit: fileSizeLimit, folderSizeLimit: folderSizeLimit, isTooLarge: &anyTooLarge) {
                filesData.append(fileData)
            }
        }
        self.fileDataList = filesData.isEmpty ? nil : filesData
        self.fileTooLarge = anyTooLarge ? true : nil
        self.isPinned = false
        self.pasteboardTypes = nil
        self.pasteboardData = nil
        self.sourceAppName = sourceAppName
        self.sourceAppBundleId = sourceAppBundleId
    }
    
    private static func readFileRecursively(at url: URL, fileSizeLimit: Int, folderSizeLimit: Int, isTooLarge: inout Bool) -> FileData? {
        // Verificar se é um symlink (proteção contra ataques)
        if let resourceValues = try? url.resourceValues(forKeys: [.isSymbolicLinkKey]),
           resourceValues.isSymbolicLink == true {
            AppLogger.error("Symlink detected and skipped: \(url.path)", log: AppLogger.fileOperations)
            return nil
        }
        
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else {
            return nil
        }
        
        if isDir.boolValue {
            // É uma pasta - verificar tamanho total primeiro
            let folderSize = calculateFolderSize(at: url)
            if folderSize > folderSizeLimit {
                isTooLarge = true
                return FileData(name: url.lastPathComponent, data: nil, isDirectory: true, children: nil, skippedDueToSize: true)
            }
            
            // Ler conteúdo recursivamente
            guard let contents = try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil) else {
                return FileData(name: url.lastPathComponent, data: nil, isDirectory: true, children: nil, skippedDueToSize: nil)
            }
            
            var children: [FileData] = []
            for item in contents {
                if let child = readFileRecursively(at: item, fileSizeLimit: fileSizeLimit, folderSizeLimit: folderSizeLimit, isTooLarge: &isTooLarge) {
                    children.append(child)
                }
            }
            
            return FileData(name: url.lastPathComponent, data: nil, isDirectory: true, children: children.isEmpty ? nil : children, skippedDueToSize: nil)
        } else {
            // É um arquivo - verificar tamanho
            if let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
               let fileSize = attributes[.size] as? Int {
                if fileSize > fileSizeLimit {
                    isTooLarge = true
                    return FileData(name: url.lastPathComponent, data: nil, isDirectory: false, children: nil, skippedDueToSize: true)
                }
            }
            
            // Ler dados do arquivo
            if let data = try? Data(contentsOf: url) {
                return FileData(name: url.lastPathComponent, data: data, isDirectory: false, children: nil, skippedDueToSize: nil)
            }
            return nil
        }
    }
    
    private static func calculateFolderSize(at url: URL) -> Int {
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        var totalSize = 0
        for case let fileURL as URL in enumerator {
            if let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
               let fileSize = attributes[.size] as? Int {
                totalSize += fileSize
            }
        }
        return totalSize
    }
    
    var formattedTimestamp: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = LocalizationManager.shared.locale
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
    
    /// Nome amigável do app de origem (remove ".app" e simplifica nomes longos)
    var sourceAppDisplayName: String? {
        guard let name = sourceAppName, !name.isEmpty else { return nil }
        // Remover ".app" se presente
        var display = name.replacingOccurrences(of: ".app", with: "")
        // Limitar tamanho para não poluir a UI
        if display.count > 20 {
            display = String(display.prefix(18)) + "…"
        }
        return display
    }
    
    // MARK: - Categorização automática
    
    var category: ClipboardCategory {
        // 1. Imagens
        if type == .image { return .image }
        
        // 2. Arquivos
        if type == .file { return .file }
        
        // 3. Tabelas HTML (Excel, Google Sheets, etc.)
        if hasHTMLTable { return .table }
        
        // 4. Links (URLs)
        if looksLikeURL { return .link }
        
        // 5. Emails
        if looksLikeEmail { return .email }
        
        // 6. Código
        if looksLikeCode { return .code }
        
        // 7. Texto com formatação rica
        if hasRichFormatting { return .richText }
        
        // 8. Texto simples (padrão)
        return .text
    }
    
    var categoryIcon: String {
        // Para arquivos, manter ícone específico de pasta vs arquivo
        if type == .file {
            if let urls = urls, let firstURL = urls.first {
                var isDirectory: ObjCBool = false
                if FileManager.default.fileExists(atPath: firstURL.path, isDirectory: &isDirectory), isDirectory.boolValue {
                    return "folder.fill"
                }
            }
            return "doc.fill"
        }
        return category.icon
    }
    
    var categoryColor: Color {
        switch category {
        case .all:      return .gray
        case .text:     return .blue
        case .link:     return .purple
        case .email:    return .teal
        case .code:     return .indigo
        case .table:    return .green
        case .image:    return .green
        case .file:
            if let urls = urls, let firstURL = urls.first {
                var isDirectory: ObjCBool = false
                if FileManager.default.fileExists(atPath: firstURL.path, isDirectory: &isDirectory), isDirectory.boolValue {
                    return .yellow
                }
            }
            return .orange
        case .richText: return .pink
        }
    }
    
    // Detecta se o conteúdo parece ser uma URL
    private var looksLikeURL: Bool {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        // URL simples em uma linha
        if !trimmed.contains("\n") || trimmed.components(separatedBy: "\n").count <= 3 {
            let urlPattern = #"^(https?://|www\.)\S+$"#
            if let regex = try? NSRegularExpression(pattern: urlPattern, options: [.caseInsensitive]),
               regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) != nil {
                return true
            }
            // Múltiplas URLs (uma por linha)
            let lines = trimmed.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            if lines.count > 1 {
                let urlLines = lines.filter { line in
                    let l = line.trimmingCharacters(in: .whitespaces)
                    return l.hasPrefix("http://") || l.hasPrefix("https://") || l.hasPrefix("www.")
                }
                if urlLines.count == lines.count {
                    return true
                }
            }
        }
        return false
    }
    
    // Detecta se o conteúdo parece ser um email
    private var looksLikeEmail: Bool {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains("\n") && trimmed.components(separatedBy: "\n").count > 3 { return false }
        let emailPattern = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        if let regex = try? NSRegularExpression(pattern: emailPattern),
           regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) != nil {
            return true
        }
        return false
    }
    
    // Detecta se o conteúdo parece ser código-fonte
    private var looksLikeCode: Bool {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Precisa ter pelo menos 2 linhas ou padrões claros de código
        let lines = trimmed.components(separatedBy: "\n")
        
        var codeScore = 0
        
        // Palavras-chave de programação fortes
        let strongKeywords = [
            "func ", "function ", "def ", "class ", "struct ", "enum ",
            "import ", "from ", "require(", "include ", "#include",
            "public ", "private ", "protected ", "static ",
            "return ", "if (", "if(", "else {", "else{",
            "for (", "for(", "while (", "while(",
            "switch ", "case ", "const ", "let ", "var ",
            "interface ", "protocol ", "extension ",
            "async ", "await ", "fn ", "impl ", "pub ",
            "package ", "namespace ", "using ",
            "SELECT ", "INSERT ", "UPDATE ", "DELETE ", "FROM ",
            "console.log", "print(", "println", "System.out",
            "#!/bin/", "#!/usr/"
        ]
        
        for keyword in strongKeywords {
            if trimmed.contains(keyword) {
                codeScore += 2
            }
        }
        
        // Padrões de sintaxe
        if trimmed.contains("=>") { codeScore += 1 } // Arrow functions
        if trimmed.contains("->") { codeScore += 1 } // Return types / pointer
        if trimmed.contains("::") { codeScore += 1 } // Scope resolution
        if trimmed.contains("//") { codeScore += 1 } // Comentários
        if trimmed.contains("/*") { codeScore += 1 } // Comentários bloco
        if trimmed.contains("*/") { codeScore += 1 } // Comentários bloco
        
        // Chaves e colchetes balanceados
        let openBraces = trimmed.filter({ $0 == "{" }).count
        let closeBraces = trimmed.filter({ $0 == "}" }).count
        if openBraces >= 1 && closeBraces >= 1 {
            codeScore += 2
        }
        
        // Linhas terminando com ; (C-like)
        let semicolonLines = lines.filter { $0.trimmingCharacters(in: .whitespaces).hasSuffix(";") }
        if semicolonLines.count >= 2 { codeScore += 2 }
        
        // Indentação consistente (espaços ou tabs no início)
        let indentedLines = lines.filter { line in
            let l = line
            return l.hasPrefix("    ") || l.hasPrefix("\t") || l.hasPrefix("  ")
        }
        if indentedLines.count >= 2 && lines.count >= 3 { codeScore += 2 }
        
        // Regex-like: atribuições com = (mas não == ou ===)
        let assignmentPattern = #"^\s*\w+\s*=\s*"#
        if let regex = try? NSRegularExpression(pattern: assignmentPattern, options: .anchorsMatchLines) {
            let matches = regex.numberOfMatches(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed))
            if matches >= 2 { codeScore += 1 }
        }
        
        // Score threshold: pelo menos 4 pontos para considerar como código
        return codeScore >= 4
    }
    
    static func calculateSize(at url: URL) -> Int64 {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else {
            return 0
        }
        
        if isDirectory.boolValue {
            var totalSize: Int64 = 0
            guard let enumerator = FileManager.default.enumerator(
                at: url,
                includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey],
                options: [.skipsHiddenFiles]
            ) else {
                return 0
            }
            
            for case let fileURL as URL in enumerator {
                // Usar resourceValues para melhor performance
                guard let resourceValues = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
                      let isRegularFile = resourceValues.isRegularFile,
                      isRegularFile,
                      let fileSize = resourceValues.fileSize else {
                    continue
                }
                totalSize += Int64(fileSize)
            }
            return totalSize
        } else {
            // Para arquivo individual, usar resourceValues
            guard let resourceValues = try? url.resourceValues(forKeys: [.fileSizeKey]),
                  let fileSize = resourceValues.fileSize else {
                return 0
            }
            return Int64(fileSize)
        }
    }
    
    static func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    var image: NSImage? {
        guard let data = imageData else { return nil }
        return NSImage(data: data)
    }
    
    var urls: [URL]? {
        guard let paths = fileURLs else { return nil }
        return paths.map { URL(fileURLWithPath: $0) }
    }
    
    // Verifica se o conteúdo HTML contém tabelas (ex: copiado do Excel)
    var hasHTMLTable: Bool {
        guard let data = pasteboardData else { return false }
        let htmlKeys = [
            "public.html",
            NSPasteboard.PasteboardType.html.rawValue,
            "Apple HTML pasteboard type"
        ]
        for key in htmlKeys {
            if let htmlData = data[key], let html = String(data: htmlData, encoding: .utf8) {
                if html.lowercased().contains("<table") {
                    return true
                }
            }
        }
        // Fallback: qualquer chave com html
        for (key, value) in data {
            if key.lowercased().contains("html") {
                if let html = String(data: value, encoding: .utf8), html.lowercased().contains("<table") {
                    return true
                }
            }
        }
        return false
    }
    
    // Obtém o HTML bruto para renderização com WKWebView
    var rawHTMLContent: String? {
        guard let data = pasteboardData else { return nil }
        let htmlKeys = [
            "public.html",
            NSPasteboard.PasteboardType.html.rawValue,
            "Apple HTML pasteboard type"
        ]
        for key in htmlKeys {
            if let htmlData = data[key], let html = String(data: htmlData, encoding: .utf8) {
                if html.lowercased().contains("<table") {
                    return html
                }
            }
        }
        // Fallback
        for (key, value) in data {
            if key.lowercased().contains("html") {
                if let html = String(data: value, encoding: .utf8), html.lowercased().contains("<table") {
                    return html
                }
            }
        }
        return nil
    }
    
    // Verifica se tem formatação rica (RTF, HTML, etc)
    var hasRichFormatting: Bool {
        guard let types = pasteboardTypes else { return false }
        
        // Lista de tipos que indicam formatação rica
        let richTypes = [
            "rtf", "rtfd", "html", "richtext", "rich text",
            "word", "excel", "teams",
            "public.rtf", "public.html",
            "com.apple.flat-rtfd", "com.apple.rtf",
            "com.microsoft"
        ]
        
        return types.contains(where: { type in
            let lowercaseType = type.lowercased()
            return richTypes.contains(where: { richType in
                lowercaseType.contains(richType.lowercased())
            })
        })
    }
    
    // Tenta obter NSAttributedString a partir dos dados RTF ou HTML
    var attributedString: NSAttributedString? {
        guard let data = pasteboardData, !data.isEmpty else { return nil }
        
        // Prioridade: RTF > RTFD > HTML
        
        // Tentar RTF (tipo mais comum para texto rico)
        // Inclui UTI moderno, UTI Apple, e o valor real do legado NSRTFPboardType
        let rtfKeys = [
            "public.rtf",
            NSPasteboard.PasteboardType.rtf.rawValue,
            "com.apple.rtf",
            "NeXT Rich Text Format v1.0 pasteboard type"
        ]
        for key in rtfKeys {
            if let rtfData = data[key],
               let attributed = NSAttributedString(rtf: rtfData, documentAttributes: nil),
               attributed.length > 0 {
                return attributed
            }
        }
        
        // Tentar RTFD (texto rico com attachments/imagens)
        let rtfdKeys = [
            "com.apple.flat-rtfd",
            "NeXT RTFD pasteboard type"
        ]
        for key in rtfdKeys {
            if let rtfdData = data[key],
               let attributed = NSAttributedString(rtfd: rtfdData, documentAttributes: nil),
               attributed.length > 0 {
                return attributed
            }
        }
        
        // Tentar HTML
        let htmlKeys = [
            "public.html",
            NSPasteboard.PasteboardType.html.rawValue,
            "Apple HTML pasteboard type"
        ]
        for key in htmlKeys {
            if let htmlData = data[key] {
                // NSAttributedString(html:) precisa rodar na main thread
                if Thread.isMainThread {
                    if let attributed = NSAttributedString(html: htmlData, documentAttributes: nil),
                       attributed.length > 0 {
                        return attributed
                    }
                } else {
                    var result: NSAttributedString?
                    DispatchQueue.main.sync {
                        result = NSAttributedString(html: htmlData, documentAttributes: nil)
                    }
                    if let attributed = result, attributed.length > 0 {
                        return attributed
                    }
                }
            }
        }
        
        // Fallback: tentar qualquer tipo que contenha rtf ou html no nome da chave
        for (key, value) in data {
            let lowKey = key.lowercased()
            if lowKey.contains("rtf") && !lowKey.contains("rtfd") {
                if let attributed = NSAttributedString(rtf: value, documentAttributes: nil),
                   attributed.length > 0 {
                    return attributed
                }
            }
        }
        for (key, value) in data {
            let lowKey = key.lowercased()
            if lowKey.contains("rtfd") {
                if let attributed = NSAttributedString(rtfd: value, documentAttributes: nil),
                   attributed.length > 0 {
                    return attributed
                }
            }
        }
        for (key, value) in data {
            let lowKey = key.lowercased()
            if lowKey.contains("html") {
                if Thread.isMainThread {
                    if let attributed = NSAttributedString(html: value, documentAttributes: nil),
                       attributed.length > 0 {
                        return attributed
                    }
                }
            }
        }
        
        return nil
    }
    
    // Converte para AttributedString do SwiftUI (macOS 12+)
    // Usa Text() nativo ao invés de NSViewRepresentable para renderização confiável
    var swiftUIAttributedString: AttributedString? {
        guard let nsAttr = attributedString else { return nil }
        
        // Adaptar cores para dark mode antes de converter para SwiftUI
        // Fazemos isso no NSAttributedString (mais estável que iterar AttributedString.runs)
        let mutable = NSMutableAttributedString(attributedString: nsAttr)
        mutable.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: mutable.length)) { value, range, _ in
            if let color = value as? NSColor {
                if let rgb = color.usingColorSpace(.deviceRGB) {
                    let brightness = (rgb.redComponent + rgb.greenComponent + rgb.blueComponent) / 3.0
                    if brightness < 0.1 {
                        // Substituir preto puro por cor do label (adapta a light/dark)
                        mutable.addAttribute(.foregroundColor, value: NSColor.labelColor, range: range)
                    }
                }
            }
        }
        
        return AttributedString(mutable)
    }
}
