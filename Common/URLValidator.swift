import Foundation

// MARK: - URL Validator (previne URL Scheme Injection)

enum URLValidator {
    
    /// Valida se um email é seguro
    static func isValidEmail(_ email: String) -> Bool {
        // Regex básico para validar email
        let emailRegex = "^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}$"
        let predicate = NSPredicate(format: "SELF MATCHES[c] %@", emailRegex)
        return predicate.evaluate(with: email)
    }
    
    /// Valida se uma URL é segura para abrir
    static func isSafeURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        
        // Apenas permitir schemes seguros
        let safeSchemes = ["mailto", "http", "https"]
        return safeSchemes.contains(scheme)
    }
    
    /// Cria uma URL mailto: segura
    static func createMailtoURL(email: String, subject: String, body: String) -> URL? {
        // Validar email
        guard isValidEmail(email) else {
            AppLogger.error("Invalid email address: \(email)", log: AppLogger.general)
            return nil
        }
        
        // Encode subject e body
        guard let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        
        // Criar URL
        let urlString = "mailto:\(email)?subject=\(encodedSubject)&body=\(encodedBody)"
        guard let url = URL(string: urlString) else { return nil }
        
        // Validar URL final
        return isSafeURL(url) ? url : nil
    }
}
