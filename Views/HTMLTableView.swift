import SwiftUI
import WebKit

// MARK: - HTMLTableView: Renderiza HTML com tabelas usando WKWebView

struct HTMLTableView: NSViewRepresentable {
    let htmlContent: String
    let maxHeight: CGFloat
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.suppressesIncrementalRendering = true
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.setValue(false, forKey: "drawsBackground")
        
        // Desabilitar scroll e interações desnecessárias
        webView.enclosingScrollView?.hasVerticalScroller = false
        webView.enclosingScrollView?.hasHorizontalScroller = false
        
        let styledHTML = wrapHTMLWithStyles(htmlContent)
        webView.loadHTMLString(styledHTML, baseURL: nil)
        
        return webView
    }
    
    func updateNSView(_ webView: WKWebView, context: Context) {
        // Só recarregar se o conteúdo mudou
        if context.coordinator.lastHTML != htmlContent {
            context.coordinator.lastHTML = htmlContent
            let styledHTML = wrapHTMLWithStyles(htmlContent)
            webView.loadHTMLString(styledHTML, baseURL: nil)
        }
    }
    
    private func wrapHTMLWithStyles(_ html: String) -> String {
        // Detectar se estamos em dark mode
        let isDarkMode = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        
        let bgColor = isDarkMode ? "#1e1e1e" : "#ffffff"
        let textColor = isDarkMode ? "#e0e0e0" : "#1a1a1a"
        let borderColor = isDarkMode ? "#555555" : "#cccccc"
        let headerBg = isDarkMode ? "#2a2a2a" : "#f0f0f0"
        let headerColor = isDarkMode ? "#ffffff" : "#000000"
        let altRowBg = isDarkMode ? "#252525" : "#f9f9f9"
        
        // Extrair apenas o conteúdo da tabela do HTML do Excel
        let tableHTML: String
        if let tableStart = html.range(of: "<table", options: .caseInsensitive),
           let tableEnd = html.range(of: "</table>", options: .caseInsensitive) {
            tableHTML = String(html[tableStart.lowerBound...tableEnd.upperBound])
        } else {
            tableHTML = html
        }
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body {
                font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", sans-serif;
                font-size: 11px;
                color: \(textColor);
                background: transparent;
                padding: 4px;
                -webkit-user-select: text;
            }
            table {
                border-collapse: collapse;
                width: 100%;
                background: \(bgColor);
                border-radius: 4px;
                overflow: hidden;
                border: 1px solid \(borderColor);
            }
            th, td {
                border: 1px solid \(borderColor);
                padding: 4px 8px;
                text-align: left;
                font-size: 11px;
                line-height: 1.3;
                white-space: nowrap;
                overflow: hidden;
                text-overflow: ellipsis;
                max-width: 200px;
                color: \(textColor);
            }
            tr:first-child td, th {
                background-color: \(headerBg);
                font-weight: 600;
                color: \(headerColor);
            }
            tr:nth-child(even) { background-color: \(altRowBg); }
            tr:hover { background-color: \(isDarkMode ? "#333333" : "#e8f0fe"); }
            /* Remover estilos inline do Excel */
            td[style], th[style] {
                border: 1px solid \(borderColor) !important;
            }
            col { width: auto !important; }
        </style>
        </head>
        <body>\(tableHTML)</body>
        </html>
        """
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var lastHTML: String?
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // Bloquear navegação para links externos
            if navigationAction.navigationType == .linkActivated {
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
