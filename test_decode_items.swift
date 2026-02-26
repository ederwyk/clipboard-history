#!/usr/bin/env swift
import Foundation
import AppKit

// Read app's UserDefaults and try to parse attributedString exactly like the app does
let defaults = UserDefaults(suiteName: "com.clipboard.history")!
guard let data = defaults.data(forKey: "clipboardHistory") else {
    print("❌ No data"); exit(1)
}

// Decode as the exact same structure the app uses
struct FileData: Codable, Equatable {
    let name: String
    let data: Data?
    let isDirectory: Bool
    let children: [FileData]?
    let skippedDueToSize: Bool?
}

enum ClipboardItemType: String, Codable {
    case text, image, file
}

struct ClipboardItem: Codable {
    let id: UUID
    let content: String
    let timestamp: Date
    let type: ClipboardItemType
    let imageData: Data?
    let fileURLs: [String]?
    let fileDataList: [FileData]?
    let fileTooLarge: Bool?
    var isPinned: Bool
    let pasteboardTypes: [String]?
    let pasteboardData: [String: Data]?
    
    var hasRichFormatting: Bool {
        guard let types = pasteboardTypes else { return false }
        let richTypes = ["rtf", "rtfd", "html", "richtext", "rich text", "word", "excel", "teams",
                        "public.rtf", "public.html", "com.apple.flat-rtfd", "com.apple.rtf", "com.microsoft"]
        return types.contains(where: { type in
            let lowercaseType = type.lowercased()
            return richTypes.contains(where: { richType in
                lowercaseType.contains(richType.lowercased())
            })
        })
    }
    
    var attributedString: NSAttributedString? {
        guard let data = pasteboardData, !data.isEmpty else {
            print("  attributedString: pasteboardData is nil or empty")
            return nil
        }
        print("  attributedString: pasteboardData has \(data.count) keys: \(Array(data.keys).sorted())")
        
        let rtfKeys = ["public.rtf", NSPasteboard.PasteboardType.rtf.rawValue, "com.apple.rtf", "NeXT Rich Text Format v1.0 pasteboard type"]
        print("  Looking for RTF with keys: \(rtfKeys)")
        print("  NSPasteboard.PasteboardType.rtf.rawValue = \"\(NSPasteboard.PasteboardType.rtf.rawValue)\"")
        
        for key in rtfKeys {
            if let rtfData = data[key] {
                print("  Found RTF data for key '\(key)' (\(rtfData.count) bytes)")
                if let attributed = NSAttributedString(rtf: rtfData, documentAttributes: nil),
                   attributed.length > 0 {
                    print("  ✅ SUCCESS: parsed RTF -> \"\(attributed.string.prefix(40))\"")
                    return attributed
                } else {
                    print("  ❌ Failed to parse RTF for key '\(key)'")
                }
            }
        }
        
        let htmlKeys = ["public.html", NSPasteboard.PasteboardType.html.rawValue, "Apple HTML pasteboard type"]
        for key in htmlKeys {
            if let htmlData = data[key] {
                print("  Found HTML data for key '\(key)' (\(htmlData.count) bytes)")
                if let attributed = NSAttributedString(html: htmlData, documentAttributes: nil),
                   attributed.length > 0 {
                    print("  ✅ SUCCESS: parsed HTML -> \"\(attributed.string.prefix(40))\"")
                    return attributed
                }
            }
        }
        
        print("  ❌ No rich text could be parsed")
        return nil
    }
}

let decoder = JSONDecoder()
let items = try! decoder.decode([ClipboardItem].self, from: data)
print("Loaded \(items.count) items\n")

for (i, item) in items.enumerated() {
    print("--- Item [\(i)] ---")
    print("  content: \"\(item.content.prefix(50))\"")
    print("  type: \(item.type)")
    print("  isPinned: \(item.isPinned)")
    print("  hasRichFormatting: \(item.hasRichFormatting)")
    print("  pasteboardTypes: \(item.pasteboardTypes ?? [])")
    
    let attr = item.attributedString
    if let attr = attr {
        print("  ✅ attributedString: \"\(attr.string.prefix(50))\" (\(attr.length) chars)")
        
        // Also test SwiftUI conversion
        let swiftUIAttr = AttributedString(attr)
        print("  ✅ SwiftUI AttributedString: \"\(String(swiftUIAttr.characters).prefix(50))\"")
    } else {
        print("  ❌ attributedString: nil")
    }
    print("")
}
