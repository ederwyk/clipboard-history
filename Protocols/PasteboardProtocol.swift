import AppKit

// MARK: - Pasteboard Protocol (para testabilidade)

protocol PasteboardProtocol {
    @discardableResult
    func clearContents() -> Int
    func writeObjects(_ objects: [NSPasteboardWriting]) -> Bool
    func setString(_ string: String, forType dataType: NSPasteboard.PasteboardType) -> Bool
    func setPropertyList(_ propertyList: Any, forType dataType: NSPasteboard.PasteboardType) -> Bool
}

// MARK: - NSPasteboard Extension conforming to Protocol

extension NSPasteboard: PasteboardProtocol {}
