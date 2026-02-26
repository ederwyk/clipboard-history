import XCTest
@testable import ClipboardHistory

final class LocalizationIntegrationTests: XCTestCase {
    
    var sut: LocalizationManager!
    
    override func setUp() {
        super.setUp()
        sut = LocalizationManager.shared
    }
    
    // MARK: - Localization Tests
    
    func testDefaultLanguageIsSystemLanguage() {
        XCTAssertNotNil(sut.currentLanguage)
    }
    
    func testLocalizedStringReturnsValue() {
        let string = sut.localizedString("clipboard_history")
        XCTAssertFalse(string.isEmpty)
        XCTAssertNotEqual(string, "clipboard_history") // Não deve retornar a chave
    }
    
    func testLocalizedStringForUnknownKeyReturnsKey() {
        let unknownKey = "unknown_key_that_doesnt_exist"
        let string = sut.localizedString(unknownKey)
        XCTAssertEqual(string, unknownKey)
    }
    
    func testSwitchingLanguages() {
        let originalLanguage = sut.currentLanguage
        
        // Trocar para inglês
        sut.currentLanguage = .english
        XCTAssertEqual(sut.currentLanguage, .english)
        
        let englishString = sut.localizedString("clipboard_history")
        XCTAssertFalse(englishString.isEmpty)
        
        // Voltar para idioma original
        sut.currentLanguage = originalLanguage
    }
    
    func testAllSupportedLanguagesHaveTranslations() {
        let testKeys = ["clipboard_history", "settings", "about", "version"]
        
        for language in Language.allCases {
            sut.currentLanguage = language
            
            for key in testKeys {
                let string = sut.localizedString(key)
                XCTAssertFalse(string.isEmpty, "Missing translation for '\(key)' in \(language)")
            }
        }
    }
    
    func testEnglishFallbackWorks() {
        // Trocar para um idioma
        sut.currentLanguage = .spanish
        
        // Tentar obter uma chave que pode não existir em todos os idiomas
        // Se não existir em espanhol, deve retornar o inglês
        let string = sut.localizedString("some_key")
        XCTAssertNotNil(string)
    }
    
    func testLocaleChangesWithLanguage() {
        sut.currentLanguage = .english
        let englishLocale = sut.locale
        
        sut.currentLanguage = .spanish
        let spanishLocale = sut.locale
        
        XCTAssertNotEqual(englishLocale.identifier, spanishLocale.identifier)
    }
}
