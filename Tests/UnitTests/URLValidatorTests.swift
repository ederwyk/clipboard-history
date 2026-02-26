import XCTest
@testable import ClipboardHistory

final class URLValidatorTests: XCTestCase {
    
    // MARK: - Email Validation Tests
    
    func testValidEmails() {
        let validEmails = [
            "test@example.com",
            "user.name@example.com",
            "user+tag@example.co.uk",
            "admin@test-domain.com"
        ]
        
        for email in validEmails {
            XCTAssertTrue(URLValidator.isValidEmail(email), "Should accept valid email: \(email)")
        }
    }
    
    func testInvalidEmails() {
        let invalidEmails = [
            "notanemail",
            "@example.com",
            "user@",
            "user @example.com",
            "user@example",
            "",
            "user@.com"
        ]
        
        for email in invalidEmails {
            XCTAssertFalse(URLValidator.isValidEmail(email), "Should reject invalid email: \(email)")
        }
    }
    
    // MARK: - URL Safety Tests
    
    func testSafeURLSchemes() {
        let safeURLs = [
            URL(string: "mailto:test@example.com")!,
            URL(string: "http://example.com")!,
            URL(string: "https://example.com")!
        ]
        
        for url in safeURLs {
            XCTAssertTrue(URLValidator.isSafeURL(url), "Should accept safe URL: \(url)")
        }
    }
    
    func testUnsafeURLSchemes() {
        let unsafeURLs = [
            URL(string: "file:///etc/passwd")!,
            URL(string: "javascript:alert(1)")!,
            URL(string: "ftp://example.com")!,
            URL(fileURLWithPath: "/etc/passwd")
        ]
        
        for url in unsafeURLs {
            XCTAssertFalse(URLValidator.isSafeURL(url), "Should reject unsafe URL: \(url)")
        }
    }
    
    // MARK: - Mailto URL Creation Tests
    
    func testCreateMailtoURLWithValidEmail() {
        let url = URLValidator.createMailtoURL(
            email: "test@example.com",
            subject: "Test Subject",
            body: "Test Body"
        )
        
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.scheme, "mailto")
        XCTAssertTrue(url?.absoluteString.contains("test@example.com") ?? false)
    }
    
    func testCreateMailtoURLWithInvalidEmail() {
        let url = URLValidator.createMailtoURL(
            email: "invalid-email",
            subject: "Test",
            body: "Test"
        )
        
        XCTAssertNil(url, "Should return nil for invalid email")
    }
    
    func testCreateMailtoURLWithSpecialCharacters() {
        let url = URLValidator.createMailtoURL(
            email: "test@example.com",
            subject: "Test & Special <chars>",
            body: "Body with\nnewlines"
        )
        
        XCTAssertNotNil(url)
        XCTAssertTrue(url?.absoluteString.contains("%20") ?? false, "Should encode spaces")
    }
    
    func testCreateMailtoURLEncodesCorrectly() {
        let url = URLValidator.createMailtoURL(
            email: "test@example.com",
            subject: "Test",
            body: "Test"
        )
        
        XCTAssertNotNil(url)
        let urlString = url?.absoluteString ?? ""
        XCTAssertTrue(urlString.contains("?subject="))
        XCTAssertTrue(urlString.contains("&body="))
    }
    
    // MARK: - Security Tests
    
    func testRejectsMailtoWithFileScheme() {
        // Tentativa de injeção de scheme
        let url = URLValidator.createMailtoURL(
            email: "test@example.com",
            subject: "file:///etc/passwd",
            body: "test"
        )
        
        // URL deve ser criada mas subject será encoded
        XCTAssertNotNil(url)
        XCTAssertFalse(url?.absoluteString.contains("file://") ?? true)
    }
}
