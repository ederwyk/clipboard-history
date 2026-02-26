import XCTest
@testable import ClipboardHistory

final class ClipboardItemTests: XCTestCase {
    
    // MARK: - Text Item Tests
    
    func testTextItemCreation() {
        let content = "Test clipboard content"
        let item = ClipboardItem(content: content)
        
        XCTAssertEqual(item.content, content)
        XCTAssertEqual(item.type, .text)
        XCTAssertNil(item.imageData)
        XCTAssertNil(item.fileURLs)
        XCTAssertNotNil(item.id)
        XCTAssertNotNil(item.timestamp)
    }
    
    func testTextItemWithEmptyContent() {
        let item = ClipboardItem(content: "")
        XCTAssertEqual(item.content, "")
        XCTAssertEqual(item.type, .text)
    }
    
    func testTextItemWithLongContent() {
        let longContent = String(repeating: "a", count: 10000)
        let item = ClipboardItem(content: longContent)
        XCTAssertEqual(item.content.count, 10000)
    }
    
    // MARK: - Image Item Tests
    
    func testImageItemCreation() {
        let mockLocalizer = MockLocalizer()
        let image = NSImage(size: NSSize(width: 100, height: 200))
        let item = ClipboardItem(image: image, localizer: mockLocalizer)
        
        XCTAssertEqual(item.type, .image)
        XCTAssertNotNil(item.imageData)
        XCTAssertTrue(item.content.contains("Image"))
        XCTAssertTrue(item.content.contains("100"))
        XCTAssertTrue(item.content.contains("200"))
    }
    
    func testImageItemReconstructsImage() {
        let mockLocalizer = MockLocalizer()
        let originalImage = NSImage(size: NSSize(width: 50, height: 50))
        let item = ClipboardItem(image: originalImage, localizer: mockLocalizer)
        
        let reconstructedImage = item.image
        XCTAssertNotNil(reconstructedImage)
        XCTAssertEqual(reconstructedImage?.size.width, 50)
        XCTAssertEqual(reconstructedImage?.size.height, 50)
    }
    
    // MARK: - File Item Tests
    
    func testFileItemWithSingleFile() {
        let mockCalculator = MockSizeCalculator()
        let mockLocalizer = MockLocalizer()
        let testURL = URL(fileURLWithPath: "/tmp/test.txt")
        
        mockCalculator.mockSizes[testURL] = 1024
        
        let item = ClipboardItem(fileURLs: [testURL], sizeCalculator: mockCalculator, localizer: mockLocalizer)
        
        XCTAssertEqual(item.type, .file)
        XCTAssertEqual(item.fileURLs?.count, 1)
        XCTAssertTrue(item.content.contains("test.txt"))
        XCTAssertEqual(mockCalculator.calculateCallCount, 1)
    }
    
    func testFileItemWithMultipleFiles() {
        let mockCalculator = MockSizeCalculator()
        let mockLocalizer = MockLocalizer()
        mockLocalizer.mockStrings["files"] = "files"
        
        let urls = [
            URL(fileURLWithPath: "/tmp/file1.txt"),
            URL(fileURLWithPath: "/tmp/file2.txt")
        ]
        
        urls.forEach { mockCalculator.mockSizes[$0] = 2048 }
        
        let item = ClipboardItem(fileURLs: urls, sizeCalculator: mockCalculator, localizer: mockLocalizer)
        
        XCTAssertEqual(item.type, .file)
        XCTAssertEqual(item.fileURLs?.count, 2)
        XCTAssertTrue(item.content.contains("2"))
        XCTAssertTrue(item.content.contains("files"))
    }
    
    // MARK: - Equality Tests
    
    func testItemEquality() {
        let item1 = ClipboardItem(content: "test")
        let item2 = ClipboardItem(content: "test")
        
        // IDs diferentes, então não são iguais
        XCTAssertNotEqual(item1, item2)
        
        // Mesmo item é igual a si mesmo
        XCTAssertEqual(item1, item1)
    }
    
    // MARK: - Timestamp Tests
    
    func testFormattedTimestamp() {
        let item = ClipboardItem(content: "test")
        let formatted = item.formattedTimestamp
        
        XCTAssertFalse(formatted.isEmpty)
        // Deve conter algo como "now" ou "1s ago"
    }
    
    // MARK: - Codable Tests
    
    func testTextItemCodable() throws {
        let original = ClipboardItem(content: "test content")
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ClipboardItem.self, from: encoded)
        
        XCTAssertEqual(decoded.content, original.content)
        XCTAssertEqual(decoded.type, original.type)
        XCTAssertEqual(decoded.id, original.id)
    }
    
    func testImageItemCodable() throws {
        let mockLocalizer = MockLocalizer()
        let image = NSImage(size: NSSize(width: 10, height: 10))
        let original = ClipboardItem(image: image, localizer: mockLocalizer)
        
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ClipboardItem.self, from: encoded)
        
        XCTAssertEqual(decoded.type, .image)
        XCTAssertNotNil(decoded.imageData)
    }
    
    // MARK: - Rich Text Tests
    
    func testRichTextItemCreation() {
        let types = ["public.utf8-plain-text", "public.rtf"]
        let plainData = "Hello Bold".data(using: .utf8)!
        let rtfString = NSAttributedString(string: "Hello Bold", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 14)
        ])
        let rtfData = rtfString.rtf(from: NSRange(location: 0, length: rtfString.length))!
        
        let pasteboardData: [String: Data] = [
            "public.utf8-plain-text": plainData,
            "public.rtf": rtfData
        ]
        
        let item = ClipboardItem(content: "Hello Bold", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        XCTAssertEqual(item.content, "Hello Bold")
        XCTAssertEqual(item.type, .text)
        XCTAssertNotNil(item.pasteboardTypes)
        XCTAssertNotNil(item.pasteboardData)
        XCTAssertEqual(item.pasteboardTypes?.count, 2)
    }
    
    func testHasRichFormattingWithRTF() {
        let types = ["public.utf8-plain-text", "public.rtf"]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: [:])
        
        XCTAssertTrue(item.hasRichFormatting)
    }
    
    func testHasRichFormattingWithHTML() {
        let types = ["public.utf8-plain-text", "public.html"]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: [:])
        
        XCTAssertTrue(item.hasRichFormatting)
    }
    
    func testHasRichFormattingWithRTFD() {
        let types = ["public.utf8-plain-text", "com.apple.flat-rtfd"]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: [:])
        
        XCTAssertTrue(item.hasRichFormatting)
    }
    
    func testHasRichFormattingWithMicrosoftType() {
        let types = ["public.utf8-plain-text", "com.microsoft.word.doc"]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: [:])
        
        XCTAssertTrue(item.hasRichFormatting)
    }
    
    func testNoRichFormattingWithPlainText() {
        let types = ["public.utf8-plain-text"]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: [:])
        
        XCTAssertFalse(item.hasRichFormatting)
    }
    
    func testNoRichFormattingWithNilTypes() {
        let item = ClipboardItem(content: "test")
        
        XCTAssertFalse(item.hasRichFormatting)
    }
    
    func testAttributedStringFromRTF() {
        let originalAttr = NSAttributedString(string: "Bold Text", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 14)
        ])
        let rtfData = originalAttr.rtf(from: NSRange(location: 0, length: originalAttr.length))!
        
        let types = ["public.rtf"]
        let pasteboardData: [String: Data] = ["public.rtf": rtfData]
        let item = ClipboardItem(content: "Bold Text", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        let result = item.attributedString
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.string, "Bold Text")
        XCTAssertGreaterThan(result?.length ?? 0, 0)
    }
    
    func testAttributedStringFromHTML() {
        let htmlString = "<html><body><b>Bold</b> text</body></html>"
        let htmlData = htmlString.data(using: .utf8)!
        
        let types = ["public.html"]
        let pasteboardData: [String: Data] = ["public.html": htmlData]
        let item = ClipboardItem(content: "Bold text", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        let result = item.attributedString
        XCTAssertNotNil(result)
        XCTAssertGreaterThan(result?.length ?? 0, 0)
    }
    
    func testAttributedStringReturnsNilForPlainText() {
        let item = ClipboardItem(content: "plain text")
        
        XCTAssertNil(item.attributedString)
    }
    
    func testAttributedStringReturnsNilForInvalidRTFData() {
        let invalidData = "not valid rtf data".data(using: .utf8)!
        
        let types = ["public.rtf"]
        let pasteboardData: [String: Data] = ["public.rtf": invalidData]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        // Dados RTF inválidos devem retornar nil
        XCTAssertNil(item.attributedString)
    }
    
    func testAttributedStringReturnsNilForEmptyPasteboardData() {
        let types = ["public.rtf"]
        let pasteboardData: [String: Data] = [:]
        let item = ClipboardItem(content: "test", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        XCTAssertNil(item.attributedString)
    }
    
    func testRichTextItemCodable() throws {
        let originalAttr = NSAttributedString(string: "Styled Text", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 16),
            .foregroundColor: NSColor.red
        ])
        let rtfData = originalAttr.rtf(from: NSRange(location: 0, length: originalAttr.length))!
        
        let types = ["public.utf8-plain-text", "public.rtf"]
        let pasteboardData: [String: Data] = [
            "public.utf8-plain-text": "Styled Text".data(using: .utf8)!,
            "public.rtf": rtfData
        ]
        
        let original = ClipboardItem(content: "Styled Text", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ClipboardItem.self, from: encoded)
        
        // Verificar que os dados foram preservados
        XCTAssertEqual(decoded.content, "Styled Text")
        XCTAssertEqual(decoded.type, .text)
        XCTAssertNotNil(decoded.pasteboardTypes)
        XCTAssertNotNil(decoded.pasteboardData)
        XCTAssertEqual(decoded.pasteboardTypes?.count, 2)
        XCTAssertTrue(decoded.hasRichFormatting)
        
        // Verificar que attributedString pode ser reconstruído após decode
        let decodedAttr = decoded.attributedString
        XCTAssertNotNil(decodedAttr)
        XCTAssertEqual(decodedAttr?.string, "Styled Text")
    }
    
    func testRichTextPriorityRTFOverHTML() {
        // Quando ambos RTF e HTML estão disponíveis, RTF deve ter prioridade
        let rtfAttr = NSAttributedString(string: "RTF Content", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 14)
        ])
        let rtfData = rtfAttr.rtf(from: NSRange(location: 0, length: rtfAttr.length))!
        
        let htmlString = "<html><body><i>HTML Content</i></body></html>"
        let htmlData = htmlString.data(using: .utf8)!
        
        let types = ["public.rtf", "public.html"]
        let pasteboardData: [String: Data] = [
            "public.rtf": rtfData,
            "public.html": htmlData
        ]
        let item = ClipboardItem(content: "Content", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        let result = item.attributedString
        XCTAssertNotNil(result)
        // RTF deve ter prioridade sobre HTML
        XCTAssertEqual(result?.string, "RTF Content")
    }
    
    func testAttributedStringFallbackFromLegacyKey() {
        // Testar fallback para chaves que contêm "rtf" no nome
        let rtfAttr = NSAttributedString(string: "Legacy RTF", attributes: [
            .font: NSFont.systemFont(ofSize: 12)
        ])
        let rtfData = rtfAttr.rtf(from: NSRange(location: 0, length: rtfAttr.length))!
        
        let types = ["custom.rtf.format"]
        let pasteboardData: [String: Data] = ["custom.rtf.format": rtfData]
        let item = ClipboardItem(content: "Legacy RTF", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        // Deve encontrar via fallback (chave contém "rtf")
        let result = item.attributedString
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.string, "Legacy RTF")
    }
    
    func testAttributedStringFromNeXTLegacyRTFKey() {
        // Testar que o tipo legado NeXT RTF é reconhecido
        let rtfAttr = NSAttributedString(string: "NeXT RTF", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 14)
        ])
        let rtfData = rtfAttr.rtf(from: NSRange(location: 0, length: rtfAttr.length))!
        
        let legacyKey = "NeXT Rich Text Format v1.0 pasteboard type"
        let types = [legacyKey]
        let pasteboardData: [String: Data] = [legacyKey: rtfData]
        let item = ClipboardItem(content: "NeXT RTF", pasteboardTypes: types, pasteboardData: pasteboardData)
        
        let result = item.attributedString
        XCTAssertNotNil(result, "attributedString should resolve from NeXT legacy RTF key")
        XCTAssertEqual(result?.string, "NeXT RTF")
    }
    
    func testHasRichFormattingWithNeXTLegacyTypes() {
        // NeXT legacy types contêm "rich text" e devem ser detectados
        let item = ClipboardItem(
            content: "test",
            pasteboardTypes: ["NeXT Rich Text Format v1.0 pasteboard type"],
            pasteboardData: ["NeXT Rich Text Format v1.0 pasteboard type": Data()]
        )
        XCTAssertTrue(item.hasRichFormatting, "NeXT legacy type with 'rich text' should be detected")
    }
    
    func testRichTextDataSurvivedCodableRoundTrip() throws {
        // Testar que dados binários RTF sobrevivem ao encode/decode JSON
        let rtfAttr = NSAttributedString(string: "Round Trip", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 16),
            .foregroundColor: NSColor.blue
        ])
        let rtfData = rtfAttr.rtf(from: NSRange(location: 0, length: rtfAttr.length))!
        
        let original = ClipboardItem(
            content: "Round Trip",
            pasteboardTypes: ["public.rtf", "public.utf8-plain-text"],
            pasteboardData: [
                "public.rtf": rtfData,
                "public.utf8-plain-text": "Round Trip".data(using: .utf8)!
            ]
        )
        
        // Simular salvar e carregar do UserDefaults (encode → decode)
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        let encoded = try encoder.encode(original)
        let decoded = try decoder.decode(ClipboardItem.self, from: encoded)
        
        // Verificar que pasteboardData foi preservado byte a byte
        XCTAssertNotNil(decoded.pasteboardData)
        XCTAssertEqual(decoded.pasteboardData?["public.rtf"], rtfData, "RTF data must survive JSON round-trip")
        
        // Verificar que attributedString funciona após round-trip
        let attr = decoded.attributedString
        XCTAssertNotNil(attr, "attributedString must work after Codable round-trip")
        XCTAssertEqual(attr?.string, "Round Trip")
    }
    
    func testAttributedStringWithEmptyDictionary() {
        // Dicionário vazio deve retornar nil
        let item = ClipboardItem(content: "test", pasteboardTypes: [], pasteboardData: [:])
        XCTAssertNil(item.attributedString, "Empty pasteboardData should return nil attributedString")
    }
    
    // MARK: - SwiftUI AttributedString Tests
    
    func testSwiftUIAttributedStringFromRTF() {
        // Testar conversão para AttributedString do SwiftUI
        let boldFont = NSFont.boldSystemFont(ofSize: 14)
        let nsAttr = NSAttributedString(string: "Bold SwiftUI", attributes: [
            .font: boldFont,
            .foregroundColor: NSColor.red
        ])
        let rtfData = nsAttr.rtf(from: NSRange(location: 0, length: nsAttr.length))!
        
        let item = ClipboardItem(
            content: "Bold SwiftUI",
            pasteboardTypes: ["public.rtf"],
            pasteboardData: ["public.rtf": rtfData]
        )
        
        let swiftUIAttr = item.swiftUIAttributedString
        XCTAssertNotNil(swiftUIAttr, "swiftUIAttributedString should return non-nil for RTF data")
        XCTAssertEqual(String(swiftUIAttr!.characters), "Bold SwiftUI")
    }
    
    func testSwiftUIAttributedStringNilForPlainText() {
        let item = ClipboardItem(content: "plain text")
        XCTAssertNil(item.swiftUIAttributedString, "Plain text should not produce swiftUIAttributedString")
    }
    
    func testSwiftUIAttributedStringAfterCodableRoundTrip() throws {
        let nsAttr = NSAttributedString(string: "Round Trip SwiftUI", attributes: [
            .font: NSFont.boldSystemFont(ofSize: 16)
        ])
        let rtfData = nsAttr.rtf(from: NSRange(location: 0, length: nsAttr.length))!
        
        let original = ClipboardItem(
            content: "Round Trip SwiftUI",
            pasteboardTypes: ["public.rtf"],
            pasteboardData: ["public.rtf": rtfData]
        )
        
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ClipboardItem.self, from: encoded)
        
        let swiftUIAttr = decoded.swiftUIAttributedString
        XCTAssertNotNil(swiftUIAttr, "swiftUIAttributedString must survive Codable round-trip")
        XCTAssertEqual(String(swiftUIAttr!.characters), "Round Trip SwiftUI")
    }
    
    // MARK: - Pin Tests
    
    func testItemDefaultNotPinned() {
        let item = ClipboardItem(content: "test")
        XCTAssertFalse(item.isPinned)
    }
    
    func testItemPinMutation() {
        var item = ClipboardItem(content: "test")
        XCTAssertFalse(item.isPinned)
        
        item.isPinned = true
        XCTAssertTrue(item.isPinned)
    }
}
