import AppKit
import Combine

// MARK: - Facade Pattern (mantém compatibilidade)

class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager()
    
    @Published var history: [ClipboardItem] = []
    @Published var pinnedItems: [ClipboardItem] = []
    
    var maxHistoryCount: Int {
        get { historyManager.maxCount }
        set { historyManager.maxCount = newValue }
    }
    
    // Dependências (Dependency Inversion)
    private var monitor: ClipboardMonitoring
    private let historyManager: HistoryManager
    private let pasteboard = NSPasteboard.general
    private var cancellables = Set<AnyCancellable>()
    private var tempDirectories: [URL] = []
    
    // Injeção de dependências com valores padrão (facilita testes)
    init(
        monitor: ClipboardMonitoring? = nil,
        storage: HistoryPersistence? = nil,
        sizeCalculator: FileSizeCalculating? = nil,
        localizer: Localizing? = nil
    ) {
        // Usar dependências injetadas ou criar padrão
        let calculator = sizeCalculator ?? FileSystemSizeCalculator()
        let loc = localizer ?? LocalizationManager.shared
        
        self.monitor = monitor ?? ClipboardMonitor(sizeCalculator: calculator, localizer: loc)
        self.historyManager = HistoryManager(storage: storage ?? UserDefaultsHistoryStorage())
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Vincular history do HistoryManager ao Published
        historyManager.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.history = items
            }
            .store(in: &cancellables)
        
        // Vincular pinnedItems do HistoryManager ao Published
        historyManager.$pinnedItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.pinnedItems = items
            }
            .store(in: &cancellables)
        
        // Configurar callback do monitor
        monitor.onClipboardChange = { [weak self] item in
            guard let self = self else { return }
            // Se o conteúdo já está fixado (pinned), não adiciona ao histórico
            if self.pinnedItems.contains(where: { $0.content == item.content && $0.type == item.type }) {
                return
            }
            self.historyManager.add(item)
        }
    }
    
    func startMonitoring() {
        monitor.startMonitoring()
    }
    
    func stopMonitoring() {
        monitor.stopMonitoring()
    }
    
    func copyToClipboard(_ item: ClipboardItem) {
        pasteboard.clearContents()
        
        if item.type == .file {
            copyFilesToClipboard(item)
        } else if item.type == .image, let image = item.image {
            pasteboard.writeObjects([image])
        } else {
            // Se o item tem múltiplos formatos salvos, restaurá-los todos
            if let types = item.pasteboardTypes, let data = item.pasteboardData, !types.isEmpty {
                AppLogger.log("Restoring \(types.count) pasteboard formats", log: AppLogger.clipboard)
                
                for typeString in types {
                    if let typeData = data[typeString] {
                        let pasteboardType = NSPasteboard.PasteboardType(typeString)
                        pasteboard.setData(typeData, forType: pasteboardType)
                        AppLogger.log("Restored format: \(typeString) (\(typeData.count) bytes)", log: AppLogger.clipboard)
                    }
                }
            } else {
                // Fallback para texto simples
                pasteboard.setString(item.content, forType: .string)
            }
        }
    }
    
    func copyPlainText(_ item: ClipboardItem) {
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
    }
    
    func deleteItem(_ item: ClipboardItem) {
        // Registrar para undo antes de remover
        if let location = historyManager.indexOfItem(item) {
            let desc = item.type == .image
                ? LocalizationManager.shared.localizedString("undo_delete")
                : LocalizationManager.shared.localizedString("undo_delete")
            UndoRedoManager.shared.recordDelete(
                item: item,
                wasPinned: location.isPinned,
                index: location.index,
                description: desc
            )
        }
        historyManager.remove(item)
    }
    
    func clearHistory() {
        historyManager.clear()
    }
    
    func updateItemContent(_ item: ClipboardItem, newContent: String) {
        // Registrar para undo antes de editar
        if let location = historyManager.indexOfItem(item) {
            UndoRedoManager.shared.recordEdit(
                item: item,
                oldContent: item.content,
                oldPasteboardTypes: item.pasteboardTypes,
                oldPasteboardData: item.pasteboardData,
                wasPinned: location.isPinned,
                index: location.index,
                description: LocalizationManager.shared.localizedString("undo_edit")
            )
        }
        historyManager.updateItemContent(item, newContent: newContent)
        // Copiar o texto editado para a área de transferência
        pasteboard.clearContents()
        pasteboard.setString(newContent, forType: .string)
    }
    
    // MARK: - Undo / Redo
    
    func undo() {
        guard let action = UndoRedoManager.shared.popUndo() else { return }
        
        switch action.type {
        case .delete(let item, let wasPinned, let index):
            // Restaurar o item na posição original
            historyManager.restoreItem(item, isPinned: wasPinned, at: index)
            // Registrar a ação inversa no redo (deletar novamente)
            if let newLocation = historyManager.indexOfItem(item) {
                let redoAction = UndoAction(
                    type: .delete(item: item, wasPinned: newLocation.isPinned, index: newLocation.index),
                    description: action.description
                )
                UndoRedoManager.shared.pushRedo(redoAction)
            }
            
        case .edit(let item, let oldContent, let oldTypes, let oldData, _, _):
            // Salvar o estado atual antes de restaurar (para redo)
            if let currentLocation = historyManager.indexOfItem(item) {
                // Buscar o conteúdo atual do item
                let currentContent = item.content
                let currentItem: ClipboardItem?
                if currentLocation.isPinned {
                    currentItem = historyManager.pinnedItems[safe: currentLocation.index]
                } else {
                    currentItem = historyManager.items[safe: currentLocation.index]
                }
                let curContent = currentItem?.content ?? currentContent
                let curTypes = currentItem?.pasteboardTypes
                let curData = currentItem?.pasteboardData
                
                let redoAction = UndoAction(
                    type: .edit(item: item, oldContent: curContent, oldPasteboardTypes: curTypes, oldPasteboardData: curData, wasPinned: currentLocation.isPinned, index: currentLocation.index),
                    description: action.description
                )
                UndoRedoManager.shared.pushRedo(redoAction)
            }
            // Restaurar conteúdo antigo
            historyManager.restoreItemContent(item.id, content: oldContent, pasteboardTypes: oldTypes, pasteboardData: oldData)
        }
    }
    
    func redo() {
        guard let action = UndoRedoManager.shared.popRedo() else { return }
        
        switch action.type {
        case .delete(let item, _, _):
            // Re-deletar o item
            if let location = historyManager.indexOfItem(item) {
                let undoAction = UndoAction(
                    type: .delete(item: item, wasPinned: location.isPinned, index: location.index),
                    description: action.description
                )
                UndoRedoManager.shared.pushUndo(undoAction)
            }
            historyManager.remove(item)
            
        case .edit(let item, let oldContent, let oldTypes, let oldData, _, _):
            // Re-aplicar a edição
            if let currentLocation = historyManager.indexOfItem(item) {
                let currentItem: ClipboardItem?
                if currentLocation.isPinned {
                    currentItem = historyManager.pinnedItems[safe: currentLocation.index]
                } else {
                    currentItem = historyManager.items[safe: currentLocation.index]
                }
                let curContent = currentItem?.content ?? item.content
                let curTypes = currentItem?.pasteboardTypes
                let curData = currentItem?.pasteboardData
                
                let undoAction = UndoAction(
                    type: .edit(item: item, oldContent: curContent, oldPasteboardTypes: curTypes, oldPasteboardData: curData, wasPinned: currentLocation.isPinned, index: currentLocation.index),
                    description: action.description
                )
                UndoRedoManager.shared.pushUndo(undoAction)
            }
            historyManager.restoreItemContent(item.id, content: oldContent, pasteboardTypes: oldTypes, pasteboardData: oldData)
        }
    }
    
    func togglePin(_ item: ClipboardItem) {
        historyManager.togglePin(item)
    }
    
    func movePinnedItem(from source: IndexSet, to destination: Int) {
        historyManager.movePinnedItem(from: source, to: destination)
    }
    
    func moveItem(from source: IndexSet, to destination: Int) {
        historyManager.moveItem(from: source, to: destination)
    }
    
    deinit {
        cleanupTempDirectories()
    }
    
    // MARK: - Private Helpers
    
    private func cleanupTempDirectories() {
        for tempDir in tempDirectories {
            try? FileManager.default.removeItem(at: tempDir)
        }
        tempDirectories.removeAll()
    }
    
    private func copyFilesToClipboard(_ item: ClipboardItem) {
        if let fileDataList = item.fileDataList, !fileDataList.isEmpty,
           fileDataList.contains(where: { $0.skippedDueToSize != true }) {
            let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("ClipboardHistory-\(UUID().uuidString)")
            
            do {
                try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
                tempDirectories.append(tempDir)
            } catch {
                AppLogger.error("Failed to create temp directory: \(error.localizedDescription)", log: AppLogger.fileOperations)
                return
            }
            
            var tempURLs: [URL] = []
            for fileData in fileDataList where fileData.skippedDueToSize != true {
                let tempURL = tempDir.appendingPathComponent(fileData.name)
                createFileRecursively(fileData: fileData, at: tempURL)
                tempURLs.append(tempURL)
            }
            
            if !tempURLs.isEmpty {
                let filePaths = tempURLs.map { $0.path }
                pasteboard.setPropertyList(filePaths, forType: NSPasteboard.PasteboardType("NSFilenamesPboardType"))
            }
        } else if let urls = item.urls {
            let existingURLs = urls.filter { FileManager.default.fileExistsAndIsAccessible(at: $0) }
            if !existingURLs.isEmpty {
                let filePaths = existingURLs.map { $0.path }
                pasteboard.setPropertyList(filePaths, forType: NSPasteboard.PasteboardType("NSFilenamesPboardType"))
            }
        }
    }
    
    private func createFileRecursively(fileData: ClipboardItem.FileData, at url: URL) {
        guard fileData.skippedDueToSize != true else { return }
        
        if fileData.isDirectory {
            do {
                try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            } catch {
                AppLogger.error("Failed to create directory: \(error.localizedDescription)", log: AppLogger.fileOperations)
            }
            fileData.children?.forEach { child in
                let childURL = url.appendingPathComponent(child.name)
                createFileRecursively(fileData: child, at: childURL)
            }
        } else if let data = fileData.data {
            do {
                try data.write(to: url)
            } catch {
                AppLogger.error("Failed to write file: \(error.localizedDescription)", log: AppLogger.fileOperations)
            }
        }
    }
}
