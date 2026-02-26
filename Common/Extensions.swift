import Foundation

extension FileManager {
    /// Verifica se um arquivo ou diretório existe de forma otimizada
    func fileExistsAndIsAccessible(at url: URL) -> Bool {
        guard fileExists(atPath: url.path) else { return false }
        return isReadableFile(atPath: url.path)
    }
    
    /// Calcula o tamanho de forma segura
    func safeFileSize(at url: URL) -> Int64? {
        guard let resourceValues = try? url.resourceValues(forKeys: [.fileSizeKey]),
              let fileSize = resourceValues.fileSize else {
            return nil
        }
        return Int64(fileSize)
    }
}

extension Array where Element: Equatable {
    /// Remove duplicatas mantendo a ordem
    func removingDuplicates() -> [Element] {
        var result = [Element]()
        for value in self where !result.contains(value) {
            result.append(value)
        }
        return result
    }
}

extension Array {
    /// Acesso seguro por índice — retorna nil se fora dos limites
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

extension String {
    /// Trunca string mantendo início e fim
    func truncated(limit: Int, position: TruncationPosition = .middle) -> String {
        guard count > limit else { return self }
        
        switch position {
        case .head:
            return "..." + suffix(limit - 3)
        case .middle:
            let headLength = (limit - 3) / 2
            let tailLength = limit - headLength - 3
            return prefix(headLength) + "..." + suffix(tailLength)
        case .tail:
            return prefix(limit - 3) + "..."
        }
    }
    
    enum TruncationPosition {
        case head, middle, tail
    }
}
