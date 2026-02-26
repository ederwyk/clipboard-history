#!/usr/bin/env swift
import Foundation
import AppKit

// Read app's actual UserDefaults
let defaults = UserDefaults(suiteName: "com.clipboard.history")!

// Try the key the app actually uses
let possibleKeys = ["clipboardHistory", "clipboard_history", "ClipboardHistory"]
for key in possibleKeys {
    if let data = defaults.data(forKey: key) {
        print("✅ Found key '\(key)': \(data.count) bytes")
        
        // Try JSON decode
        do {
            let items = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
            if let items = items {
                print("   JSON array with \(items.count) items")
                for (i, item) in items.prefix(5).enumerated() {
                    let content = (item["content"] as? String ?? "?").prefix(60)
                    let hasPbTypes = item["pasteboardTypes"] != nil
                    let hasPbData = item["pasteboardData"] != nil
                    let isPinned = item["isPinned"] as? Bool ?? false
                    print("   [\(i)] pin=\(isPinned) pbTypes=\(hasPbTypes) pbData=\(hasPbData) \"\(content)\"")
                    
                    if let types = item["pasteboardTypes"] as? [String] {
                        let richTypes = types.filter { $0.lowercased().contains("rtf") || $0.lowercased().contains("html") }
                        print("        types(\(types.count)): rich=\(richTypes)")
                    }
                    if let pbData = item["pasteboardData"] as? [String: String] {
                        for (k, v) in pbData.sorted(by: { $0.key < $1.key }) {
                            // It's base64 encoded by JSONEncoder
                            let decodedSize = Data(base64Encoded: v)?.count ?? 0
                            print("        data[\(k)] = base64(\(v.count)) -> \(decodedSize) bytes")
                        }
                    }
                }
            }
        } catch {
            print("   JSON decode error: \(error)")
        }
    } else {
        print("❌ Key '\(key)' not found")
    }
}
