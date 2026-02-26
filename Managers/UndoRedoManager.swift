import Foundation
import Combine

/// Tipos de ação que podem ser desfeitas/refeitas
enum UndoActionType {
    case delete(item: ClipboardItem, wasPinned: Bool, index: Int)
    case edit(item: ClipboardItem, oldContent: String, oldPasteboardTypes: [String]?, oldPasteboardData: [String: Data]?, wasPinned: Bool, index: Int)
}

struct UndoAction {
    let type: UndoActionType
    let description: String
}

/// Gerenciador de Desfazer/Refazer para operações no histórico
final class UndoRedoManager: ObservableObject {
    static let shared = UndoRedoManager()
    
    @Published private(set) var undoStack: [UndoAction] = []
    @Published private(set) var redoStack: [UndoAction] = []
    
    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    
    var undoDescription: String? { undoStack.last?.description }
    var redoDescription: String? { redoStack.last?.description }
    
    private let maxStackSize = 50
    
    private init() {}
    
    func recordDelete(item: ClipboardItem, wasPinned: Bool, index: Int, description: String) {
        let action = UndoAction(
            type: .delete(item: item, wasPinned: wasPinned, index: index),
            description: description
        )
        pushUndo(action)
        redoStack.removeAll()
    }
    
    func recordEdit(item: ClipboardItem, oldContent: String, oldPasteboardTypes: [String]?, oldPasteboardData: [String: Data]?, wasPinned: Bool, index: Int, description: String) {
        let action = UndoAction(
            type: .edit(item: item, oldContent: oldContent, oldPasteboardTypes: oldPasteboardTypes, oldPasteboardData: oldPasteboardData, wasPinned: wasPinned, index: index),
            description: description
        )
        pushUndo(action)
        redoStack.removeAll()
    }
    
    func popUndo() -> UndoAction? {
        guard let action = undoStack.popLast() else { return nil }
        return action
    }
    
    func pushRedo(_ action: UndoAction) {
        redoStack.append(action)
        if redoStack.count > maxStackSize {
            redoStack.removeFirst()
        }
    }
    
    func popRedo() -> UndoAction? {
        guard let action = redoStack.popLast() else { return nil }
        return action
    }
    
    func pushUndo(_ action: UndoAction) {
        undoStack.append(action)
        if undoStack.count > maxStackSize {
            undoStack.removeFirst()
        }
    }
    
    func clear() {
        undoStack.removeAll()
        redoStack.removeAll()
    }
}
