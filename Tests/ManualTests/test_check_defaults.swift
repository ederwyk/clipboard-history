#!/usr/bin/env swift
import Foundation
import AppKit

// Read the actual app's UserDefaults to check if pasteboardData is persisted
let appDefaults = UserDefaults.standard
let key = "clipboard_history"

// Try to access the app's domain
let bundleID = "com.clipboard.history.ClipboardHistory"
if let defaults = UserDefaults(suiteName: bundleID) {
    if let data = defaults.data(forKey: key) {
        print("Found data in \(bundleID) domain: \(data.count) bytes")
        
        // Try to decode as JSON array
        if let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            print("Decoded as JSON array with \(json.count) items")
            for (i, item) in json.prefix(3).enumerated() {
                let content = item["content"] as? String ?? "?"
                let hasTypes = item["pasteboardTypes"] != nil
                let hasData = item["pasteboardData"] != nil
                let preview = String(content.prefix(50))
                print("  [\(i)] content=\"\(preview)\" pasteboardTypes=\(hasTypes) pasteboardData=\(hasData)")
                
                if let types = item["pasteboardTypes"] as? [String] {
                    print("       types: \(types)")
                }
                if let pbData = item["pasteboardData"] as? [String: String] {
                    print("       pasteboardData keys: \(pbData.keys.sorted())")
                    for (key, val) in pbData {
                        print("       [\(key)]: base64 length=\(val.count)")
                    }
                }
            }
        } else {
            print("Failed to decode as JSON array")
            // Show first 500 chars
            if let str = String(data: data.prefix(500), encoding: .utf8) {
                print("Raw: \(str)")
            }
        }
    } else {
        print("No data found for key '\(key)' in \(bundleID)")
    }
} else {
    print("Could not open UserDefaults for \(bundleID)")
}

// Also try the standard domain
print("\n--- Standard domain ---")
if let data = appDefaults.data(forKey: key) {
    print("Found in standard domain: \(data.count) bytes")
} else {
    print("Not found in standard domain")
}

// Try to find the plist file
let libPath = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Preferences")
let plistPath = libPath.appendingPathComponent("\(bundleID).plist")
print("\nPlist path: \(plistPath.path)")
print("Exists: \(FileManager.default.fileExists(atPath: plistPath.path))")

// List all relevant plists
let prefDir = libPath.path
if let files = try? FileManager.default.contentsOfDirectory(atPath: prefDir) {
    let clipboardFiles = files.filter { $0.lowercased().contains("clipboard") }
    print("Clipboard-related plists: \(clipboardFiles)")
}
