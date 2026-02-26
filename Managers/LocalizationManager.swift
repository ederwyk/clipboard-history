import Foundation

enum Language: String, CaseIterable, Codable {
    case portuguese = "pt-BR"
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case italian = "it"
    case japanese = "ja"
    case chinese = "zh-CN"
    case korean = "ko"
    case russian = "ru"
    case arabic = "ar"
    case hindi = "hi"
    case indonesian = "id"
    case thai = "th"
    case vietnamese = "vi"
    case turkish = "tr"
    case dutch = "nl"
    case polish = "pl"
    case swedish = "sv"
    case czech = "cs"
    case ukrainian = "uk"
    case greek = "el"
    case hungarian = "hu"
    case romanian = "ro"
    case chineseTraditional = "zh-TW"
    case spanishMexico = "es-MX"
    case frenchCanadian = "fr-CA"
    
    var displayName: String {
        switch self {
        case .portuguese: return "Português"
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .italian: return "Italiano"
        case .japanese: return "日本語"
        case .chinese: return "简体中文"
        case .korean: return "한국어"
        case .russian: return "Русский"
        case .arabic: return "العربية"
        case .hindi: return "हिन्दी"
        case .indonesian: return "Bahasa Indonesia"
        case .thai: return "ไทย"
        case .vietnamese: return "Tiếng Việt"
        case .turkish: return "Türkçe"
        case .dutch: return "Nederlands"
        case .polish: return "Polski"
        case .swedish: return "Svenska"
        case .czech: return "Čeština"
        case .ukrainian: return "Українська"
        case .greek: return "Ελληνικά"
        case .hungarian: return "Magyar"
        case .romanian: return "Română"
        case .chineseTraditional: return "繁體中文"
        case .spanishMexico: return "Español (México)"
        case .frenchCanadian: return "Français (Canada)"
        }
    }
}

class LocalizationManager: ObservableObject, Localizing {
    static let shared = LocalizationManager()
    
    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: AppConstants.UserDefaultsKeys.appLanguage)
            loadStrings()
        }
    }
    
    private var strings: [String: String] = [:]
    private var englishStrings: [String: String] = [:]  // Fallback para inglês
    
    private init() {
        if let savedLanguage = UserDefaults.standard.string(forKey: AppConstants.UserDefaultsKeys.appLanguage),
           let language = Language(rawValue: savedLanguage) {
            self.currentLanguage = language
        } else {
            self.currentLanguage = Self.detectSystemLanguage()
        }
        loadEnglishStrings()  // Carregar inglês primeiro como fallback
        loadStrings()
    }
    
    private func loadEnglishStrings() {
        guard let bundle = Bundle.main.resourcePath else {
            AppLogger.error("Resource path not found", log: AppLogger.localization)
            return
        }
        
        let localizationPath = "\(bundle)/Localization/en.json"
        
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: localizationPath))
            let decoded = try JSONDecoder().decode([String: String].self, from: data)
            self.englishStrings = decoded
            AppLogger.log("Loaded \(decoded.count) English fallback strings", log: AppLogger.localization)
        } catch {
            AppLogger.error("Failed to load English fallback file: \(error.localizedDescription)", log: AppLogger.localization)
        }
    }
    
    private func loadStrings() {
        guard let bundle = Bundle.main.resourcePath else {
            AppLogger.error("Resource path not found", log: AppLogger.localization)
            return
        }
        
        let localizationPath = "\(bundle)/Localization/\(currentLanguage.rawValue).json"
        
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: localizationPath))
            let decoded = try JSONDecoder().decode([String: String].self, from: data)
            self.strings = decoded
            AppLogger.log("Loaded \(decoded.count) strings for \(currentLanguage.displayName)", log: AppLogger.localization)
        } catch {
            AppLogger.error("Failed to load localization file: \(localizationPath) - \(error.localizedDescription)", log: AppLogger.localization)
        }
    }
    
    private static func detectSystemLanguage() -> Language {
        let systemLanguage = Locale.current.language.languageCode?.identifier ?? "en"
        let region = Locale.current.region?.identifier ?? ""
        
        // Verificar variações regionais primeiro
        if systemLanguage == "zh" && region == "TW" {
            return .chineseTraditional
        }
        if systemLanguage == "es" && region == "MX" {
            return .spanishMexico
        }
        if systemLanguage == "fr" && region == "CA" {
            return .frenchCanadian
        }
        
        // Idiomas principais
        switch systemLanguage {
        case "pt":
            return .portuguese
        case "es":
            return .spanish
        case "fr":
            return .french
        case "de":
            return .german
        case "it":
            return .italian
        case "ja":
            return .japanese
        case "zh":
            return .chinese
        case "ko":
            return .korean
        case "ru":
            return .russian
        case "ar":
            return .arabic
        case "hi":
            return .hindi
        case "id":
            return .indonesian
        case "th":
            return .thai
        case "vi":
            return .vietnamese
        case "tr":
            return .turkish
        case "nl":
            return .dutch
        case "pl":
            return .polish
        case "sv":
            return .swedish
        case "cs":
            return .czech
        case "uk":
            return .ukrainian
        case "el":
            return .greek
        case "hu":
            return .hungarian
        case "ro":
            return .romanian
        default:
            return .english
        }
    }
    
    var locale: Locale {
        return Locale(identifier: currentLanguage.rawValue)
    }
    
    func localizedString(_ key: String) -> String {
        // Tentar pegar do idioma atual, se não existir, usar inglês como fallback
        if let localizedValue = strings[key] {
            return localizedValue
        }
        
        // Fallback para inglês
        if let englishValue = englishStrings[key] {
            AppLogger.log("Using English fallback for key: \(key)", log: AppLogger.localization)
            return englishValue
        }
        
        // Se nem em inglês existir, retornar a própria key
        AppLogger.error("Missing localization for key: \(key)", log: AppLogger.localization)
        return key
    }
}
