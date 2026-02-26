#!/usr/bin/env swift
import AppKit

// Coloca texto RTF + plain text no clipboard
let pb = NSPasteboard.general
pb.clearContents()

let rtfString = "{\\rtf1\\ansi\\deff0 {\\fonttbl{\\f0 Helvetica;}} {\\colortbl;\\red255\\green0\\blue0;} \\f0\\fs28 {\\b Bold Hello!} Normal text. {\\i\\cf1 Red italic.}}"
let rtfData = rtfString.data(using: .utf8)!

pb.setData(rtfData, forType: .rtf)
pb.setString("Bold Hello! Normal text. Red italic.", forType: .string)

print("✅ RTF + plain text placed on clipboard")
print("Types on clipboard:")
if let types = pb.types {
    for t in types {
        print("  - \(t.rawValue)")
        if let data = pb.data(forType: t) {
            print("    (\(data.count) bytes)")
        }
    }
}
