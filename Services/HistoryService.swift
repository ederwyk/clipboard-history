import Foundation
import Combine
import SwiftUI

// MARK: - History Manager (Single Responsibility)

final class HistoryManager: HistoryManaging, ObservableObject {
    @Published private(set) var items: [ClipboardItem] = []
    @Published private(set) var pinnedItems: [ClipboardItem] = []
    
    var maxCount: Int {
        didSet {
            UserDefaults.standard.set(maxCount, forKey: AppConstants.UserDefaultsKeys.maxHistoryCount)
            trimIfNeeded()
        }
    }
    
    private let storage: HistoryPersistence
    private let saveQueue = DispatchQueue(label: "com.clipboard.history.save", qos: .utility)
    private var saveWorkItem: DispatchWorkItem?
    
    init(storage: HistoryPersistence, maxCount: Int? = nil) {
        self.storage = storage
        
        // Carregar maxCount do UserDefaults ou usar padrão
        let saved = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.maxHistoryCount)
        self.maxCount = maxCount ?? (saved > 0 ? saved : AppConstants.defaultMaxHistoryCount)
        
        // Carregar histórico e separar itens pinned
        let allItems = storage.load()
        self.pinnedItems = allItems.filter { $0.isPinned }
        self.items = allItems.filter { !$0.isPinned }
    }
    
    func add(_ item: ClipboardItem) {
        // Evitar duplicatas consecutivas (apenas em itens não pinned)
        if let first = items.first, first.content == item.content && first.type == item.type {
            return
        }
        
        items.insert(item, at: 0)
        trimIfNeeded()
        scheduleSave()
    }
    
    func remove(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        pinnedItems.removeAll { $0.id == item.id }
        scheduleSave()
    }
    
    func togglePin(_ item: ClipboardItem) {
        // Encontrar o item no array correto e atualizar
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            var updatedItem = items[index]
            updatedItem.isPinned = true
            
            // Remover do array items
            var tempItems = items
            tempItems.remove(at: index)
            items = tempItems
            
            // Adicionar ao array pinnedItems
            var tempPinned = pinnedItems
            tempPinned.insert(updatedItem, at: 0)
            pinnedItems = tempPinned
            
        } else if let index = pinnedItems.firstIndex(where: { $0.id == item.id }) {
            var updatedItem = pinnedItems[index]
            updatedItem.isPinned = false
            
            // Remover do array pinnedItems
            var tempPinned = pinnedItems
            tempPinned.remove(at: index)
            pinnedItems = tempPinned
            
            // Adicionar ao array items
            var tempItems = items
            tempItems.insert(updatedItem, at: 0)
            items = tempItems
            
            trimIfNeeded()
        }
        
        scheduleSave()
    }
    
    func movePinnedItem(from source: IndexSet, to destination: Int) {
        var tempPinned = pinnedItems
        tempPinned.move(fromOffsets: source, toOffset: destination)
        pinnedItems = tempPinned
        scheduleSave()
    }
    
    func moveItem(from source: IndexSet, to destination: Int) {
        var tempItems = items
        tempItems.move(fromOffsets: source, toOffset: destination)
        items = tempItems
        scheduleSave()
    }
    
    func updateItemContent(_ item: ClipboardItem, newContent: String) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            var updatedItem = items[index]
            updatedItem.content = newContent
            // Limpar formatação rica para que o texto editado seja exibido como texto simples
            updatedItem.pasteboardTypes = nil
            updatedItem.pasteboardData = nil
            // Mover para o topo
            var tempItems = items
            tempItems.remove(at: index)
            tempItems.insert(updatedItem, at: 0)
            items = tempItems
        } else if let index = pinnedItems.firstIndex(where: { $0.id == item.id }) {
            var updatedItem = pinnedItems[index]
            updatedItem.content = newContent
            updatedItem.pasteboardTypes = nil
            updatedItem.pasteboardData = nil
            var tempPinned = pinnedItems
            tempPinned[index] = updatedItem
            pinnedItems = tempPinned
        }
        scheduleSave()
    }
    
    func clear() {
        items.removeAll()
        // Manter itens pinned
        scheduleSave()
    }
    
    /// Restaurar um item em uma posição específica (para undo de delete)
    func restoreItem(_ item: ClipboardItem, isPinned: Bool, at index: Int) {
        if isPinned {
            var tempPinned = pinnedItems
            let safeIndex = min(index, tempPinned.count)
            tempPinned.insert(item, at: safeIndex)
            pinnedItems = tempPinned
        } else {
            var tempItems = items
            let safeIndex = min(index, tempItems.count)
            tempItems.insert(item, at: safeIndex)
            items = tempItems
        }
        scheduleSave()
    }
    
    /// Encontrar o índice de um item
    func indexOfItem(_ item: ClipboardItem) -> (isPinned: Bool, index: Int)? {
        if let index = pinnedItems.firstIndex(where: { $0.id == item.id }) {
            return (isPinned: true, index: index)
        }
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            return (isPinned: false, index: index)
        }
        return nil
    }
    
    /// Atualizar conteúdo sem mover o item (para undo de edit)
    func restoreItemContent(_ itemId: UUID, content: String, pasteboardTypes: [String]?, pasteboardData: [String: Data]?) {
        if let index = items.firstIndex(where: { $0.id == itemId }) {
            var updatedItem = items[index]
            updatedItem.content = content
            updatedItem.pasteboardTypes = pasteboardTypes
            updatedItem.pasteboardData = pasteboardData
            var tempItems = items
            tempItems[index] = updatedItem
            items = tempItems
        } else if let index = pinnedItems.firstIndex(where: { $0.id == itemId }) {
            var updatedItem = pinnedItems[index]
            updatedItem.content = content
            updatedItem.pasteboardTypes = pasteboardTypes
            updatedItem.pasteboardData = pasteboardData
            var tempPinned = pinnedItems
            tempPinned[index] = updatedItem
            pinnedItems = tempPinned
        }
        scheduleSave()
    }
    
    private func trimIfNeeded() {
        // Apenas contar itens não pinned
        if items.count > maxCount {
            items = Array(items.prefix(maxCount))
            scheduleSave()
        }
    }
    
    private func scheduleSave() {
        // Cancelar save pendente
        saveWorkItem?.cancel()
        
        // Criar novo trabalho com debounce
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            // Salvar todos os itens (pinned + regulares)
            let allItems = self.pinnedItems + self.items
            self.storage.save(allItems)
        }
        
        saveWorkItem = workItem
        saveQueue.asyncAfter(deadline: .now() + AppConstants.saveDebounceInterval, execute: workItem)
    }
}
