import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ClipboardHistoryView: View {
    @EnvironmentObject var clipboardManager: ClipboardManager
    @EnvironmentObject var localization: LocalizationManager
    @State private var searchText = ""
    @State private var expandedItemId: UUID? = nil
    @State private var draggedPinnedItem: ClipboardItem?
    @State private var draggedItem: ClipboardItem?
    @State private var selectedCategory: ClipboardCategory = .all
    @ObservedObject private var undoRedoManager = UndoRedoManager.shared
    
    private func matchesCategory(_ item: ClipboardItem) -> Bool {
        selectedCategory == .all || item.category == selectedCategory
    }
    
    /// Categorias presentes nos itens atuais (para mostrar só as relevantes)
    private var availableCategories: [ClipboardCategory] {
        let allItems = clipboardManager.history + clipboardManager.pinnedItems
        let cats = Set(allItems.map { $0.category })
        return [.all] + ClipboardCategory.itemCategories.filter { cats.contains($0) }
    }
    
    var filteredHistory: [ClipboardItem] {
        var items = clipboardManager.history
        if !searchText.isEmpty {
            items = items.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }
        if selectedCategory != .all {
            items = items.filter { $0.category == selectedCategory }
        }
        return items
    }
    
    var filteredPinnedItems: [ClipboardItem] {
        var items = clipboardManager.pinnedItems
        if !searchText.isEmpty {
            items = items.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }
        if selectedCategory != .all {
            items = items.filter { $0.category == selectedCategory }
        }
        return items
    }
    
    var allFilteredItems: [ClipboardItem] {
        return filteredPinnedItems + filteredHistory
    }

    private func saveHistoryToTxt() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText, .commaSeparatedText, UTType(filenameExtension: "md") ?? .plainText, .json]
        panel.nameFieldStringValue = localization.localizedString("export_default_filename")

        // Accessory view: format selector to make choosing format explicit
        let formatsPopup = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 220, height: 26), pullsDown: false)
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_text"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_csv"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_md"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_json"))
        formatsPopup.selectItem(at: 0)

        // Helper to update the name field when user changes the selected format
        class FormatHelper: NSObject {
            weak var panel: NSSavePanel?
            init(panel: NSSavePanel) { self.panel = panel }
            @objc func formatChanged(_ sender: NSPopUpButton) {
                guard let panel = panel, let title = sender.titleOfSelectedItem else { return }
                let chosenExt: String
                if title.contains(".csv") { chosenExt = "csv" }
                else if title.contains(".md") { chosenExt = "md" }
                else if title.contains(".json") { chosenExt = "json" }
                else { chosenExt = "txt" }
                var name = panel.nameFieldStringValue
                if name.contains(".") {
                    name = (name as NSString).deletingPathExtension
                }
                panel.nameFieldStringValue = name + "." + chosenExt
            }
        }

        let helper = FormatHelper(panel: panel)
        formatsPopup.target = helper
        formatsPopup.action = #selector(FormatHelper.formatChanged(_:))
        panel.accessoryView = formatsPopup
        panel.title = localization.localizedString("save_history")
        if panel.runModal() == .OK, var url = panel.url {
            // Ensure extension matches chosen format
            let selected = (panel.accessoryView as? NSPopUpButton)?.titleOfSelectedItem ?? "Text (.txt)"
            let chosenExt: String
            if selected.contains(".csv") { chosenExt = "csv" }
            else if selected.contains(".md") { chosenExt = "md" }
            else if selected.contains(".json") { chosenExt = "json" }
            else { chosenExt = "txt" }
            if url.pathExtension.lowercased() != chosenExt {
                let base = url.deletingPathExtension()
                url = base.appendingPathExtension(chosenExt)
            }
            let history = clipboardManager.history
            let ext = url.pathExtension.lowercased()
            let text: String
            if ext == "csv" {
                func csvEscape(_ s: String) -> String {
                    let escaped = s.replacingOccurrences(of: "\"", with: "\"\"")
                    return "\"\(escaped)\""
                }
                let rows = history.map { csvEscape($0.content) }
                text = "content\n" + rows.joined(separator: "\n")
            } else if ext == "md" {
                // Simple markdown list with timestamps
                let formatter = ISO8601DateFormatter()
                let items = history.map { item -> String in
                    let t = formatter.string(from: item.timestamp)
                    return "- **\(t)** — \(item.content.replacingOccurrences(of: "\n", with: " "))"
                }
                text = "# Clipboard History\n\n" + items.joined(separator: "\n")
            } else if ext == "json" {
                // JSON array with metadata
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                encoder.dateEncodingStrategy = .iso8601
                struct Out: Codable { let id: UUID; let content: String; let timestamp: Date; let category: String; let isPinned: Bool; let sourceApp: String? }
                let out = history.map { item in Out(id: item.id, content: item.content, timestamp: item.timestamp, category: item.category.rawValue, isPinned: item.isPinned, sourceApp: item.sourceAppDisplayName) }
                if let data = try? encoder.encode(out), let s = String(data: data, encoding: .utf8) {
                    text = s
                } else {
                    text = "[]"
                }
            } else {
                text = history.map { $0.content }.joined(separator: "\n\n----------------------\n\n")
            }
            do {
                try text.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                let msg = String(format: localization.localizedString("save_error_saving_history"), "\(error)")
                print(msg)
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "doc.on.clipboard")
                    .foregroundColor(.blue)
                Text(localization.localizedString("clipboard_history"))
                    .font(.headline)
                Spacer()
                Button(action: { saveHistoryToTxt() }) {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundColor(.blue)
                        .font(.system(size: 14))
                }
                .buttonStyle(PlainButtonStyle())
                .help(localization.localizedString("save_history"))
                Button(action: {
                    showAboutWindow()
                }) {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                }
                .buttonStyle(PlainButtonStyle())
                .help(localization.localizedString("about"))
                Button(action: {
                    showSettingsWindow()
                }) {
                    Image(systemName: "gearshape")
                        .foregroundColor(.gray)
                }
                .buttonStyle(PlainButtonStyle())
                .help(localization.localizedString("settings"))
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
            
            Divider()
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField(localization.localizedString("search"), text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(6)
            .padding(.horizontal)
            .padding(.vertical, 8)
            
            // Barra de filtro por categoria
            if availableCategories.count > 2 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(availableCategories, id: \.self) { category in
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    selectedCategory = (selectedCategory == category) ? .all : category
                                }
                            }) {
                                HStack(spacing: 3) {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 9))
                                    Text(localization.localizedString(category.localizationKey))
                                        .font(.system(size: 10))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    selectedCategory == category
                                        ? Color.accentColor.opacity(0.2)
                                        : Color(NSColor.controlBackgroundColor)
                                )
                                .foregroundColor(
                                    selectedCategory == category
                                        ? .accentColor
                                        : .secondary
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            selectedCategory == category
                                                ? Color.accentColor.opacity(0.4)
                                                : Color.gray.opacity(0.2),
                                            lineWidth: 0.5
                                        )
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 4)
            }
            
            // Lista de histórico
            if allFilteredItems.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text(searchText.isEmpty ? localization.localizedString("no_copies") : localization.localizedString("no_results"))
                        .foregroundColor(.gray)
                    if searchText.isEmpty {
                        Text(localization.localizedString("copy_to_start"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !filteredPinnedItems.isEmpty {
                // Layout com duas colunas quando há itens pinados
                HStack(spacing: 0) {
                    // Coluna esquerda - itens regulares
                    VStack(spacing: 0) {
                        HStack {
                            Text(localization.localizedString("clipboard_history"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(NSColor.controlBackgroundColor))
                        
                        ScrollViewReader { proxy in
                            List {
                                ForEach(filteredHistory) { item in
                                    ClipboardItemRow(
                                        item: item,
                                        expandedItemId: $expandedItemId,
                                        onCopy: { clipboardManager.copyToClipboard($0) },
                                        onCopyPlain: { clipboardManager.copyPlainText($0) },
                                        onDelete: { clipboardManager.deleteItem($0) },
                                        onTogglePin: { clipboardManager.togglePin($0) },
                                        onEdit: { item, newText in clipboardManager.updateItemContent(item, newContent: newText) }
                                    )
                                    .id("\(item.id)-\(item.isPinned)")
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                                    .onDrag {
                                        self.draggedItem = item
                                        return NSItemProvider(object: item.id.uuidString as NSString)
                                    }
                                    .onDrop(of: [.text], delegate: HistoryItemDropDelegate(
                                        item: item,
                                        items: filteredHistory,
                                        draggedItem: $draggedItem,
                                        onMove: moveItem
                                    ))
                                }
                            }
                            .listStyle(.plain)
                            .onChange(of: clipboardManager.history.first?.id) { _ in
                                if let firstItem = filteredHistory.first {
                                    withAnimation {
                                        proxy.scrollTo("\(firstItem.id)-\(firstItem.isPinned)", anchor: .top)
                                    }
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Coluna direita - itens pinados
                    VStack(spacing: 0) {
                        HStack {
                            Image(systemName: "pin.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                            Text(localization.localizedString("pinned"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("(\(localization.localizedString("drag_to_reorder")))")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(NSColor.controlBackgroundColor))
                        
                        ScrollViewReader { proxy in
                            List {
                                ForEach(Array(filteredPinnedItems.enumerated()), id: \.element.id) { index, item in
                                    ClipboardItemRow(
                                        item: item,
                                        expandedItemId: $expandedItemId,
                                        onCopy: { clipboardManager.copyToClipboard($0) },
                                        onCopyPlain: { clipboardManager.copyPlainText($0) },
                                        onDelete: { clipboardManager.deleteItem($0) },
                                        onTogglePin: { clipboardManager.togglePin($0) },
                                        onEdit: { item, newText in clipboardManager.updateItemContent(item, newContent: newText) }
                                    )
                                    .id("\(item.id)-\(item.isPinned)")
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                                    .onDrag {
                                        self.draggedPinnedItem = item
                                        return NSItemProvider(object: item.id.uuidString as NSString)
                                    }
                                    .onDrop(of: [.text], delegate: PinnedItemDropDelegate(
                                        item: item,
                                        items: filteredPinnedItems,
                                        draggedItem: $draggedPinnedItem,
                                        onMove: movePinnedItem
                                    ))
                                }
                            }
                            .listStyle(.plain)
                            .onChange(of: filteredPinnedItems.count) { _ in
                                if let firstItem = filteredPinnedItems.first {
                                    withAnimation {
                                        proxy.scrollTo("\(firstItem.id)-\(firstItem.isPinned)", anchor: .top)
                                    }
                                }
                            }
                        }
                    }
                    .frame(width: 350)
                }
            } else {
                // Layout simples quando não há itens pinados
                ScrollViewReader { proxy in
                    List {
                        ForEach(filteredHistory) { item in
                            ClipboardItemRow(
                                item: item,
                                expandedItemId: $expandedItemId,
                                onCopy: { clipboardManager.copyToClipboard($0) },
                                onCopyPlain: { clipboardManager.copyPlainText($0) },
                                onDelete: { clipboardManager.deleteItem($0) },
                                onTogglePin: { clipboardManager.togglePin($0) },
                                onEdit: { item, newText in clipboardManager.updateItemContent(item, newContent: newText) }
                            )
                            .id("\(item.id)-\(item.isPinned)")
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .onDrag {
                                self.draggedItem = item
                                return NSItemProvider(object: item.id.uuidString as NSString)
                            }
                            .onDrop(of: [.text], delegate: HistoryItemDropDelegate(
                                item: item,
                                items: filteredHistory,
                                draggedItem: $draggedItem,
                                onMove: moveItem
                            ))
                        }
                    }
                    .listStyle(.plain)
                    .onChange(of: clipboardManager.history.first?.id) { _ in
                        if let firstItem = filteredHistory.first {
                            withAnimation {
                                proxy.scrollTo("\(firstItem.id)-\(firstItem.isPinned)", anchor: .top)
                            }
                        }
                    }
                }
            }
            
            // Footer
            Divider()
            HStack(spacing: 6) {
                Button(action: {
                    showClearConfirmation()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                        Text(localization.localizedString("clear_history"))
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .help(localization.localizedString("clear_history"))
                
                Spacer()
                
                // Botões de Desfazer / Refazer
                HStack(spacing: 2) {
                    Button(action: {
                        clipboardManager.undo()
                    }) {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 12))
                            .foregroundColor(undoRedoManager.canUndo ? .blue : .gray.opacity(0.4))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!undoRedoManager.canUndo)
                    .help(undoRedoManager.canUndo
                          ? "\(localization.localizedString("undo")): \(undoRedoManager.undoDescription ?? "")"
                          : localization.localizedString("undo"))
                    
                    Button(action: {
                        clipboardManager.redo()
                    }) {
                        Image(systemName: "arrow.uturn.forward")
                            .font(.system(size: 12))
                            .foregroundColor(undoRedoManager.canRedo ? .blue : .gray.opacity(0.4))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!undoRedoManager.canRedo)
                    .help(undoRedoManager.canRedo
                          ? "\(localization.localizedString("redo")): \(undoRedoManager.redoDescription ?? "")"
                          : localization.localizedString("redo"))
                }
                
                Spacer()
                
                Text("\(clipboardManager.history.count)/\(clipboardManager.maxHistoryCount) \(localization.localizedString("items"))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(localization.localizedString("hotkey_hint"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(8)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .frame(width: filteredPinnedItems.isEmpty ? 400 : 750, height: 500)
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("PopoverWillClose"))) { _ in
            expandedItemId = nil
        }
        .onChange(of: filteredPinnedItems.count) { _ in
            // Notificar mudança de tamanho
            NotificationCenter.default.post(name: NSNotification.Name("UpdatePopoverSize"), object: nil)
        }
    }
    
    private func showSettingsWindow() {
        NSApplication.shared.activate(ignoringOtherApps: true)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 500),
            styleMask: [.titled, .closable, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = localization.localizedString("settings")
        panel.center()
        panel.contentView = NSHostingView(
            rootView: SettingsView()
                .environmentObject(ClipboardManager.shared)
                .environmentObject(LocalizationManager.shared)
        )
        panel.makeKeyAndOrderFront(nil)
        panel.level = .floating
        
        // Fechar quando clicar fora
        panel.hidesOnDeactivate = true
        
        // Impedir que o app feche quando a janela de configurações for fechada
        panel.isReleasedWhenClosed = false
    }
    
    private func showClearConfirmation() {
        let alert = NSAlert()
        alert.messageText = localization.localizedString("clear_history")
        alert.informativeText = localization.localizedString("clear_history_confirm")
        alert.alertStyle = .warning
        alert.addButton(withTitle: localization.localizedString("clear_all"))
        alert.addButton(withTitle: localization.localizedString("cancel"))
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            clipboardManager.clearHistory()
        }
    }
    
    private func movePinnedItem(from source: IndexSet, to destination: Int) {
        clipboardManager.movePinnedItem(from: source, to: destination)
    }
    
    private func moveItem(from source: IndexSet, to destination: Int) {
        clipboardManager.moveItem(from: source, to: destination)
    }
    
    private func showAboutWindow() {
        NSApplication.shared.activate(ignoringOtherApps: true)
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 350),
            styleMask: [.titled, .closable, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = localization.localizedString("about")
        panel.center()
        panel.contentView = NSHostingView(
            rootView: AboutView(onBugReport: {
                panel.close() // Fecha About ao abrir feedback
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: NSNotification.Name("ShowBugReportSheetFromMain"), object: nil)
                }
            })
                .environmentObject(LocalizationManager.shared)
        )
        panel.makeKeyAndOrderFront(nil)
        panel.level = .floating
        panel.hidesOnDeactivate = true
        panel.isReleasedWhenClosed = false
    }
}

// MARK: - Drop Delegate para reordenar itens pinados
struct PinnedItemDropDelegate: DropDelegate {
    let item: ClipboardItem
    let items: [ClipboardItem]
    @Binding var draggedItem: ClipboardItem?
    let onMove: (IndexSet, Int) -> Void
    
    func dropEntered(info: DropInfo) {
        guard let draggedItem = draggedItem else { return }
        
        if draggedItem.id != item.id {
            let from = items.firstIndex(where: { $0.id == draggedItem.id })
            let to = items.firstIndex(where: { $0.id == item.id })
            
            if let from = from, let to = to, from != to {
                withAnimation(.default) {
                    onMove(IndexSet(integer: from), to > from ? to + 1 : to)
                }
            }
        }
    }
    
    func performDrop(info: DropInfo) -> Bool {
        draggedItem = nil
        return true
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}

// MARK: - Drop Delegate para reordenar itens do histórico
struct HistoryItemDropDelegate: DropDelegate {
    let item: ClipboardItem
    let items: [ClipboardItem]
    @Binding var draggedItem: ClipboardItem?
    let onMove: (IndexSet, Int) -> Void
    
    func dropEntered(info: DropInfo) {
        guard let draggedItem = draggedItem else { return }
        
        if draggedItem.id != item.id {
            let from = items.firstIndex(where: { $0.id == draggedItem.id })
            let to = items.firstIndex(where: { $0.id == item.id })
            
            if let from = from, let to = to, from != to {
                withAnimation(.default) {
                    onMove(IndexSet(integer: from), to > from ? to + 1 : to)
                }
            }
        }
    }
    
    func performDrop(info: DropInfo) -> Bool {
        draggedItem = nil
        return true
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}

#Preview {
    ClipboardHistoryView()
        .environmentObject(ClipboardManager.shared)
        .environmentObject(LocalizationManager.shared)
}
