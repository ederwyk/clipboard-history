import Foundation
import AppKit

// MARK: - Protocols (Dependency Inversion Principle)

/// Responsável por monitorar mudanças no clipboard
protocol ClipboardMonitoring {
    func startMonitoring()
    func stopMonitoring()
    var onClipboardChange: ((ClipboardItem) -> Void)? { get set }
}

/// Responsável por persistir e carregar histórico
protocol HistoryPersistence {
    func save(_ items: [ClipboardItem])
    func load() -> [ClipboardItem]
}

/// Responsável por gerenciar o histórico de itens
protocol HistoryManaging {
    var items: [ClipboardItem] { get }
    var pinnedItems: [ClipboardItem] { get }
    var maxCount: Int { get set }
    func add(_ item: ClipboardItem)
    func remove(_ item: ClipboardItem)
    func updateItemContent(_ item: ClipboardItem, newContent: String)
    func clear()
    func togglePin(_ item: ClipboardItem)
    func movePinnedItem(from source: IndexSet, to destination: Int)
    func moveItem(from source: IndexSet, to destination: Int)
}

/// Responsável por calcular tamanhos de arquivos
protocol FileSizeCalculating {
    func calculateSize(at url: URL) -> Int64
    func formatSize(_ bytes: Int64) -> String
}

/// Responsável por ler dados de arquivos
protocol FileDataReading {
    func readFileData(at url: URL, sizeLimit: Int) -> ClipboardItem.FileData?
}

/// Responsável por localização
protocol Localizing {
    var currentLanguage: Language { get set }
    var locale: Locale { get }
    func localizedString(_ key: String) -> String
}
