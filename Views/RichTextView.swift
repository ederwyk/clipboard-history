import SwiftUI
import AppKit

// MARK: - RichTextView: NSViewRepresentable para exibir NSAttributedString no SwiftUI

struct RichTextView: NSViewRepresentable {
    let attributedString: NSAttributedString
    let maxHeight: CGFloat?
    
    init(attributedString: NSAttributedString, maxHeight: CGFloat? = nil) {
        self.attributedString = attributedString
        self.maxHeight = maxHeight
    }
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        
        guard let textView = scrollView.documentView as? NSTextView else {
            return scrollView
        }
        
        // Configurar NSTextView
        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.textContainerInset = NSSize(width: 2, height: 2)
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.widthTracksTextView = true
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        // IMPORTANTE: Definir o texto já no makeNSView para que sizeThatFits calcule corretamente
        textView.textStorage?.setAttributedString(attributedString)
        
        // Configurar NSScrollView
        scrollView.hasVerticalScroller = (maxHeight != nil)
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        
        return scrollView
    }
    
    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        
        // Verificar se o conteúdo realmente mudou antes de atualizar (evita layout loops)
        if textView.textStorage?.string != attributedString.string {
            textView.textStorage?.setAttributedString(attributedString)
        }
        
        // Forçar layout com largura correta
        let width = scrollView.frame.width > 0 ? scrollView.frame.width : scrollView.contentSize.width
        if width > 1 {
            textView.textContainer?.containerSize = NSSize(width: width, height: CGFloat.greatestFiniteMagnitude)
            textView.layoutManager?.ensureLayout(for: textView.textContainer!)
        }
    }
    
    // MARK: - sizeThatFits (macOS 13+)
    
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSScrollView, context: Context) -> CGSize? {
        guard let textView = nsView.documentView as? NSTextView,
              let layoutManager = textView.layoutManager,
              let textContainer = textView.textContainer else {
            return nil
        }
        
        // Usar a largura proposta pelo SwiftUI, com fallback razoável
        let proposedWidth = proposal.width ?? 300
        let width = max(proposedWidth, 10)
        
        // Configurar container e forçar layout
        textContainer.containerSize = NSSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        layoutManager.ensureLayout(for: textContainer)
        let usedRect = layoutManager.usedRect(for: textContainer)
        
        var height = ceil(usedRect.height) + 8 // padding para textContainerInset
        
        // Aplicar maxHeight se definido
        if let maxHeight = maxHeight {
            height = min(height, maxHeight)
        }
        
        // Garantir altura mínima visível
        return CGSize(width: width, height: max(height, 24))
    }
}
