import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct AboutView: View {
    @EnvironmentObject var localization: LocalizationManager
    var onBugReport: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 20) {
            // Ícone e nome do app
            VStack(spacing: 12) {
                Image(systemName: "doc.on.clipboard.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                Text(localization.localizedString("app_name"))
                    .font(.title)
                    .bold()
                Text(localization.localizedString("app_description"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Text("\(localization.localizedString("version")) \(AppInfo.appVersion)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Divider()
            // Recursos
            VStack(alignment: .leading, spacing: 8) {
                Text(localization.localizedString("features"))
                    .font(.headline)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("feature_1"))
                    Text(localization.localizedString("feature_2"))
                    Text(localization.localizedString("feature_3"))
                    Text(localization.localizedString("feature_4"))
                    Text(localization.localizedString("feature_5"))
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
            // Copyright e botões
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    Button(action: {
                        saveHistoryToTxt()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.down")
                            Text(localization.localizedString("save_history"))
                        }
                        .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    Button(action: {
                        onBugReport?()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.bubble")
                            Text(localization.localizedString("report_bug"))
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                Text(localization.localizedString("copyright"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                #if DEBUG
                Button(action: {
                    CrashReporter.shared.handleCriticalError(
                        message: "Test critical error",
                        context: "Debug test button",
                        stackTrace: Thread.callStackSymbols.joined(separator: "\n")
                    )
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "ladybug")
                        Text("Test Error (DEBUG)")
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                #endif
            }
        }
        .padding(24)
        .frame(width: 400)
        // Remove sheet presentation, pois será apresentado na janela principal
    }

    private func saveHistoryToTxt() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText, .commaSeparatedText, UTType(filenameExtension: "md") ?? .plainText, .json]
        panel.nameFieldStringValue = localization.localizedString("export_default_filename")

        // Accessory view: format selector so user can pick explicit format
        let formatsPopup = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 220, height: 26), pullsDown: false)
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_text"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_csv"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_md"))
        formatsPopup.addItem(withTitle: localization.localizedString("export_format_json"))
        formatsPopup.selectItem(at: 0)

        class FormatHelper: NSObject {
            weak var panel: NSSavePanel?
            init(panel: NSSavePanel) { self.panel = panel }
            @objc func formatChanged(_ sender: NSPopUpButton) {
                guard let panel = panel, let title = sender.titleOfSelectedItem else { return }
                let chosenExt: String
                if title.contains(".csv") { chosenExt = "csv" }
                else if title.contains(".md") { chosenExt = "md" }
                else if title.contains(".json") { chosenExt = "json" }
                else { chosenExt = "txt" }
                var name = panel.nameFieldStringValue
                if name.contains(".") {
                    name = (name as NSString).deletingPathExtension
                }
                panel.nameFieldStringValue = name + "." + chosenExt
            }
        }

        let helper = FormatHelper(panel: panel)
        formatsPopup.target = helper
        formatsPopup.action = #selector(FormatHelper.formatChanged(_:))
        panel.accessoryView = formatsPopup
        panel.title = localization.localizedString("save_history")
        if panel.runModal() == .OK, var url = panel.url {
            // Enforce extension selected in accessory popup
            let selected = (panel.accessoryView as? NSPopUpButton)?.titleOfSelectedItem ?? "Text (.txt)"
            let chosenExt: String
            if selected.contains(".csv") { chosenExt = "csv" }
            else if selected.contains(".md") { chosenExt = "md" }
            else if selected.contains(".json") { chosenExt = "json" }
            else { chosenExt = "txt" }
            if url.pathExtension.lowercased() != chosenExt {
                let base = url.deletingPathExtension()
                url = base.appendingPathExtension(chosenExt)
            }
            let history = ClipboardManager.shared.history
            let ext = url.pathExtension.lowercased()
            let text: String
            if ext == "csv" {
                func csvEscape(_ s: String) -> String {
                    let escaped = s.replacingOccurrences(of: "\"", with: "\"\"")
                    return "\"\(escaped)\""
                }
                let rows = history.map { csvEscape($0.content) }
                text = "content\n" + rows.joined(separator: "\n")
            } else if ext == "md" {
                let formatter = ISO8601DateFormatter()
                let items = history.map { item -> String in
                    let t = formatter.string(from: item.timestamp)
                    return "- **\(t)** — \(item.content.replacingOccurrences(of: "\n", with: " "))"
                }
                text = "# Clipboard History\n\n" + items.joined(separator: "\n")
            } else if ext == "json" {
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                encoder.dateEncodingStrategy = .iso8601
                struct Out: Codable { let id: UUID; let content: String; let timestamp: Date; let category: String; let isPinned: Bool; let sourceApp: String? }
                let out = history.map { item in Out(id: item.id, content: item.content, timestamp: item.timestamp, category: item.category.rawValue, isPinned: item.isPinned, sourceApp: item.sourceAppDisplayName) }
                if let data = try? encoder.encode(out), let s = String(data: data, encoding: .utf8) {
                    text = s
                } else {
                    text = "[]"
                }
            } else {
                text = history.map { $0.content }.joined(separator: "\n\n----------------------\n\n")
            }
            do {
                try text.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                let msg = String(format: localization.localizedString("save_error_saving_history"), "\(error)")
                print(msg)
            }
        }
    }
}
