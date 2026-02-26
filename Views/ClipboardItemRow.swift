import SwiftUI

struct ClipboardItemRow: View {
    let item: ClipboardItem
    @Binding var expandedItemId: UUID?
    let onCopy: (ClipboardItem) -> Void
    let onCopyPlain: ((ClipboardItem) -> Void)?
    let onDelete: (ClipboardItem) -> Void
    let onTogglePin: (ClipboardItem) -> Void
    let onEdit: ((ClipboardItem, String) -> Void)?
    @EnvironmentObject var localization: LocalizationManager
    @ObservedObject private var undoRedoManager = UndoRedoManager.shared
    @State private var isHovered = false
    @State private var isEditing = false
    @State private var editText = ""
    @State private var showFolderTree = false
    
    private var isExpanded: Bool {
        expandedItemId == item.id
    }
    
    private var isLongText: Bool {
        item.type == .text && (item.content.count > 150 || item.content.components(separatedBy: "\n").count > 3 || item.hasHTMLTable)
    }
    
    private var canCopy: Bool {
        // Se é arquivo grande e foi excluído, não pode copiar
        if item.type == .file && item.fileTooLarge == true {
            if let urls = item.urls {
                return urls.allSatisfy({ FileManager.default.fileExistsAndIsAccessible(at: $0) })
            }
            return false
        }
        
        // Se é arquivo sem dados salvos e foi excluído, não pode copiar
        if item.type == .file {
            let hasNoData = item.fileDataList == nil || item.fileDataList?.isEmpty == true
            if hasNoData {
                if let urls = item.urls {
                    return urls.allSatisfy({ FileManager.default.fileExistsAndIsAccessible(at: $0) })
                }
                return false
            }
        }
        
        return true
    }
    
    private var iconName: String {
        return item.categoryIcon
    }
    
    private var iconColor: Color {
        return item.categoryColor
    }
    
    /// Verifica se o item é pasta e tem conteúdo para exibir em árvore
    private var hasFolderContent: Bool {
        guard item.type == .file else { return false }
        if let dataList = item.fileDataList, dataList.contains(where: { $0.isDirectory && $0.children != nil && !($0.children!.isEmpty) }) {
            return true
        }
        if let urls = item.urls, urls.contains(where: { $0.hasDirectoryPath && FileManager.default.fileExists(atPath: $0.path) }) {
            return true
        }
        return false
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                // Seta de expandir/colapsar árvore de pasta
                if hasFolderContent {
                    Image(systemName: showFolderTree ? "chevron.down" : "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 10)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showFolderTree.toggle()
                            }
                        }
                }
                
                // Ícone
                Image(systemName: iconName)
                    .foregroundColor(iconColor)
                    .frame(width: 20)
                
                // Conteúdo (sempre preview colapsado na linha principal)
                VStack(alignment: .leading, spacing: 4) {
                    if item.type == .file {
                        Text(item.content)
                            .font(.system(size: 13))
                            .foregroundColor(.primary)
                            .lineLimit(isExpanded ? nil : 1)
                        
                        // Árvore de conteúdo da pasta (abaixo do nome, acima do timestamp)
                        if showFolderTree && hasFolderContent {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 2) {
                                    if let dataList = item.fileDataList, !dataList.isEmpty {
                                        ForEach(Array(dataList.enumerated()), id: \.offset) { _, fileData in
                                            if fileData.isDirectory {
                                                if let children = fileData.children, !children.isEmpty {
                                                    ForEach(Array(children.enumerated()), id: \.offset) { _, child in
                                                        FileTreeNode(fileData: child, depth: 0)
                                                    }
                                                }
                                            }
                                        }
                                    } else if let urls = item.urls {
                                        ForEach(urls, id: \.path) { url in
                                            if url.hasDirectoryPath {
                                                let children = (try? FileManager.default.contentsOfDirectory(
                                                    at: url,
                                                    includingPropertiesForKeys: [.isDirectoryKey],
                                                    options: [.skipsHiddenFiles]
                                                ))?.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) ?? []
                                                ForEach(children, id: \.path) { childURL in
                                                    LiveFolderTreeNode(url: childURL, depth: 0)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: 300)
                            .padding(.leading, 12)
                        }
                    } else if item.type == .image {
                        if !isExpanded, let image = item.image {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: 300, maxHeight: 100)
                                .cornerRadius(6)
                        } else if !isExpanded {
                            Text(item.content)
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                        }
                    } else if !isExpanded && !isEditing {
                        // Texto colapsado (preview)
                        if item.hasHTMLTable, let html = item.rawHTMLContent {
                            HTMLTableView(htmlContent: html, maxHeight: 80)
                                .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 80)
                                .cornerRadius(4)
                                .clipped()
                        } else if let richText = item.swiftUIAttributedString {
                            Text(richText)
                                .lineLimit(3)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            Text(item.content)
                                .lineLimit(3)
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Text(item.formattedTimestamp)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        // App de origem (configurável)
                        if UserDefaults.standard.bool(forKey: AppConstants.UserDefaultsKeys.showSourceApp),
                           let appName = item.sourceAppDisplayName {
                            HStack(spacing: 2) {
                                Image(systemName: "app.fill")
                                    .font(.system(size: 7))
                                Text(appName)
                                    .font(.system(size: 9))
                            }
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(4)
                        }
                        
                        // Badge de categoria (configurável)
                        if UserDefaults.standard.bool(forKey: AppConstants.UserDefaultsKeys.showCategoryBadge) {
                            HStack(spacing: 2) {
                                Image(systemName: item.category.icon)
                                    .font(.system(size: 8))
                                Text(localization.localizedString(item.category.localizationKey))
                                    .font(.system(size: 9))
                            }
                            .foregroundColor(item.categoryColor)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(item.categoryColor.opacity(0.12))
                            .cornerRadius(4)
                        }
                        
                        if isLongText || (item.type == .image) || (item.type == .file && (item.urls?.count ?? 0) > 1) {
                            HStack(spacing: 2) {
                                Text(isExpanded ? localization.localizedString("view_less") : localization.localizedString("view_more"))
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.caption2)
                                    .foregroundColor(.blue)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    expandedItemId = isExpanded ? nil : item.id
                                    showFolderTree = false
                                }
                            }
                        }
                        

                    }
                    
                    // Aviso para arquivos grandes que foram excluídos
                    if item.type == .file && item.fileTooLarge == true {
                        if let urls = item.urls, !urls.allSatisfy({ FileManager.default.fileExists(atPath: $0.path) }) {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.red)
                                Text(localization.localizedString("file_too_large"))
                                    .font(.caption2)
                                    .foregroundColor(.red)
                            }
                            .padding(.top, 4)
                        }
                    }
                    
                    // Aviso para arquivos que não foram salvos e foram excluídos
                    if item.type == .file && item.fileTooLarge != true {
                        // Verificar se não temos dados salvos
                        let hasNoData = item.fileDataList == nil || item.fileDataList?.isEmpty == true
                        if hasNoData {
                            // Verificar se arquivo original não existe mais
                            if let urls = item.urls, !urls.allSatisfy({ FileManager.default.fileExists(atPath: $0.path) }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption2)
                                        .foregroundColor(.orange)
                                    Text(localization.localizedString("file_unavailable"))
                                        .font(.caption2)
                                        .foregroundColor(.orange)
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Ações (aparecem no hover)
                if isHovered && canCopy {
                    HStack(spacing: 8) {
                        Button(action: {
                            onTogglePin(item)
                        }) {
                            Image(systemName: item.isPinned ? "pin.slash.fill" : "pin.fill")
                                .foregroundColor(item.isPinned ? .orange : .yellow)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help(item.isPinned ? localization.localizedString("unpin") : localization.localizedString("pin"))
                        
                        if item.type == .text && item.hasRichFormatting, let copyPlain = onCopyPlain {
                            Button(action: {
                                copyPlain(item)
                                NSApplication.shared.hide(nil)
                            }) {
                                Image(systemName: "eraser")
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .help(localization.localizedString("copy_plain"))
                        }
                        
                        Button(action: {
                            onCopy(item)
                            NSApplication.shared.hide(nil)
                        }) {
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help(localization.localizedString("copy"))
                        
                        if item.type == .text, onEdit != nil {
                            Button(action: {
                                editText = item.content
                                isEditing = true
                            }) {
                                Image(systemName: "square.and.pencil")
                                    .foregroundColor(.green)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .help(localization.localizedString("edit"))
                        }
                        
                        Button(action: {
                            onDelete(item)
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help(localization.localizedString("delete"))
                    }
                } else if isHovered && !canCopy {
                    HStack(spacing: 8) {
                        Button(action: {
                            onTogglePin(item)
                        }) {
                            Image(systemName: item.isPinned ? "pin.slash.fill" : "pin.fill")
                                .foregroundColor(item.isPinned ? .orange : .yellow)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help(item.isPinned ? localization.localizedString("unpin") : localization.localizedString("pin"))
                        
                        Button(action: {
                            onDelete(item)
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help(localization.localizedString("delete"))
                    }
                }
            }
            .padding(12)
            
            // Conteúdo expandido (abaixo dos ícones)
            if isExpanded && !isEditing {
                VStack(alignment: .leading, spacing: 4) {
                    if item.type == .file {
                        // Arquivo: conteúdo expandido já é tratado pela árvore inline
                        EmptyView()
                    } else if item.type == .image {
                        if let image = item.image {
                            Image(nsImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity, maxHeight: 400)
                                .cornerRadius(6)
                        }
                    } else if item.hasHTMLTable, let html = item.rawHTMLContent {
                        HTMLTableView(htmlContent: html, maxHeight: 300)
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 300)
                            .cornerRadius(4)
                    } else if let richText = item.swiftUIAttributedString {
                        ScrollView {
                            Text(richText)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 200)
                    } else {
                        ScrollView {
                            Text(item.content)
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 200)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
            
            // Modo de edição (abaixo dos ícones)
            if isEditing {
                VStack(alignment: .leading, spacing: 6) {
                    TextEditor(text: $editText)
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 200)
                        .padding(4)
                        .background(Color(NSColor.textBackgroundColor))
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color.blue.opacity(0.5), lineWidth: 1)
                        )
                    HStack(spacing: 8) {
                        Spacer()
                        Button(action: {
                            isEditing = false
                        }) {
                            Text(localization.localizedString("cancel"))
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(4)
                        }
                        .buttonStyle(PlainButtonStyle())
                        Button(action: {
                            if let edit = onEdit, !editText.isEmpty {
                                edit(item, editText)
                            }
                            isEditing = false
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.on.doc")
                                    .font(.caption2)
                                Text(localization.localizedString("save_and_copy"))
                                    .font(.caption)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(4)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
        .background(isHovered ? Color(NSColor.selectedControlColor).opacity(0.2) : Color.clear)
        .contentShape(Rectangle())
        .onHover { hovering in
            isHovered = hovering
        }
        .onTapGesture {
            if !isExpanded {
                onCopy(item)
                NSApplication.shared.hide(nil)
            }
        }
        .contextMenu {
            if canCopy {
                Button(action: {
                    onCopy(item)
                    NSApplication.shared.hide(nil)
                }) {
                    Label(localization.localizedString("copy"), systemImage: "doc.on.doc")
                }
                
                if item.type == .text && item.hasRichFormatting, let copyPlain = onCopyPlain {
                    Button(action: {
                        copyPlain(item)
                        NSApplication.shared.hide(nil)
                    }) {
                        Label(localization.localizedString("copy_plain"), systemImage: "eraser")
                    }
                }
                
                Divider()
            }
            
            if item.type == .text, onEdit != nil {
                Button(action: {
                    editText = item.content
                    isEditing = true
                }) {
                    Label(localization.localizedString("edit"), systemImage: "square.and.pencil")
                }
                
                Divider()
            }
            
            Button(action: {
                onTogglePin(item)
            }) {
                Label(
                    item.isPinned ? localization.localizedString("unpin") : localization.localizedString("pin"),
                    systemImage: item.isPinned ? "pin.slash.fill" : "pin.fill"
                )
            }
            
            if isLongText || item.type == .image || (item.type == .file && (item.urls?.count ?? 0) > 1) {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        expandedItemId = isExpanded ? nil : item.id
                    }
                }) {
                    Label(
                        isExpanded ? localization.localizedString("view_less") : localization.localizedString("view_more"),
                        systemImage: isExpanded ? "chevron.up" : "chevron.down"
                    )
                }
            }
            
            Divider()
            
            Button(action: {
                onDelete(item)
            }) {
                Label(localization.localizedString("delete"), systemImage: "trash")
            }
            
            Divider()
            
            Button(action: {
                ClipboardManager.shared.undo()
            }) {
                Label(undoRedoManager.canUndo
                      ? "\(localization.localizedString("undo")): \(undoRedoManager.undoDescription ?? "")"
                      : localization.localizedString("undo"),
                      systemImage: "arrow.uturn.backward")
            }
            .disabled(!undoRedoManager.canUndo)
            
            Button(action: {
                ClipboardManager.shared.redo()
            }) {
                Label(undoRedoManager.canRedo
                      ? "\(localization.localizedString("redo")): \(undoRedoManager.redoDescription ?? "")"
                      : localization.localizedString("redo"),
                      systemImage: "arrow.uturn.forward")
            }
            .disabled(!undoRedoManager.canRedo)
        }
    }
}

// MARK: - Árvore de arquivos (a partir de FileData salvo)

struct FileTreeNode: View {
    let fileData: ClipboardItem.FileData
    let depth: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 4) {
                // Indentação
                if depth > 0 {
                    HStack(spacing: 0) {
                        ForEach(0..<depth, id: \.self) { level in
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 1)
                                .padding(.horizontal, 6)
                        }
                    }
                    .frame(width: CGFloat(depth) * 14)
                }
                
                Image(systemName: fileData.isDirectory ? "folder.fill" : iconForFileName(fileData.name))
                    .font(.system(size: 10))
                    .foregroundColor(fileData.isDirectory ? .orange : .gray)
                    .frame(width: 14)
                
                Text(fileData.name)
                    .font(.system(size: 11))
                    .foregroundColor(fileData.skippedDueToSize == true ? .secondary : .primary)
                    .lineLimit(1)
            }
            
            // Filhos recursivamente
            if let children = fileData.children {
                ForEach(Array(children.enumerated()), id: \.offset) { _, child in
                    FileTreeNode(fileData: child, depth: depth + 1)
                }
            }
        }
    }
    
    private func iconForFileName(_ name: String) -> String {
        let ext = (name as NSString).pathExtension.lowercased()
        switch ext {
        case "swift", "py", "js", "ts", "java", "c", "cpp", "h", "m", "rs", "go", "rb":
            return "chevron.left.forwardslash.chevron.right"
        case "json", "xml", "yaml", "yml", "toml", "plist":
            return "doc.text"
        case "png", "jpg", "jpeg", "gif", "svg", "webp", "ico", "heic":
            return "photo"
        case "pdf":
            return "doc.richtext"
        case "zip", "tar", "gz", "rar", "7z", "dmg":
            return "archivebox"
        case "mp3", "wav", "aac", "flac", "m4a":
            return "music.note"
        case "mp4", "mov", "avi", "mkv", "webm":
            return "film"
        case "md", "txt", "rtf", "csv", "log":
            return "doc.text"
        default:
            return "doc"
        }
    }
}

// MARK: - Árvore de arquivos (leitura ao vivo do disco)

struct LiveFolderTreeNode: View {
    let url: URL
    let depth: Int
    private let maxDepth = 5
    private let maxChildren = 50
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 4) {
                if depth > 0 {
                    HStack(spacing: 0) {
                        ForEach(0..<depth, id: \.self) { level in
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 1)
                                .padding(.horizontal, 6)
                        }
                    }
                    .frame(width: CGFloat(depth) * 14)
                }
                
                Image(systemName: url.hasDirectoryPath ? "folder.fill" : "doc")
                    .font(.system(size: 10))
                    .foregroundColor(url.hasDirectoryPath ? .orange : .gray)
                    .frame(width: 14)
                
                Text(url.lastPathComponent)
                    .font(.system(size: 11))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            
            // Exibir filhos se for diretório e dentro do limite de profundidade
            if url.hasDirectoryPath && depth < maxDepth {
                let children = listDirectory(url)
                if !children.isEmpty {
                    ForEach(children, id: \.path) { childURL in
                        LiveFolderTreeNode(url: childURL, depth: depth + 1)
                    }
                    if directoryCount(url) > maxChildren {
                        HStack(spacing: 4) {
                            HStack(spacing: 0) {
                                ForEach(0..<(depth + 1), id: \.self) { _ in
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 1)
                                        .padding(.horizontal, 6)
                                }
                            }
                            .frame(width: CGFloat(depth + 1) * 14)
                            
                            Text("... +\(directoryCount(url) - maxChildren)")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                }
            }
        }
    }
    
    private func listDirectory(_ url: URL) -> [URL] {
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }
        
        return Array(contents.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }).prefix(maxChildren))
    }
    
    private func directoryCount(_ url: URL) -> Int {
        guard let contents = try? FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return 0 }
        return contents.count
    }
}