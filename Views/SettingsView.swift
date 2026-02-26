import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var clipboardManager: ClipboardManager
    @EnvironmentObject var localization: LocalizationManager
    @State private var maxHistoryInput: String = ""
    @State private var maxFileSizeInput: String = ""
    @State private var maxFolderSizeInput: String = ""
    @State private var showSourceApp = false
    @State private var showCategoryBadge = false
    @State private var showingSaved = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(localization.localizedString("settings"))
                .font(.title2)
                .bold()
            
            Divider()
            
            // Idioma
            HStack {
                Image(systemName: "globe")
                    .foregroundColor(.purple)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("language"))
                        .font(.body)
                    Text(localization.localizedString("language_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Picker("", selection: $localization.currentLanguage) {
                    ForEach(Language.allCases, id: \.self) { language in
                        Text(language.displayName).tag(language)
                    }
                }
                .frame(width: 120)
            }
            
            Divider()
            
            // Auto-launch
            HStack {
                Image(systemName: "power")
                    .foregroundColor(.blue)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("auto_launch"))
                        .font(.body)
                    Text(localization.localizedString("auto_launch_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { AutoLaunchManager.shared.isEnabled },
                    set: { enabled in
                        if enabled {
                            AutoLaunchManager.shared.enable()
                        } else {
                            AutoLaunchManager.shared.disable()
                        }
                    }
                ))
            }
            
            Divider()
            
            // Tamanho do histórico
            HStack {
                Image(systemName: "list.number")
                    .foregroundColor(.green)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("history_size"))
                        .font(.body)
                    Text(localization.localizedString("history_size_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                TextField("", text: $maxHistoryInput)
                    .frame(width: 60)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onAppear {
                        maxHistoryInput = String(clipboardManager.maxHistoryCount)
                    }
                Button(localization.localizedString("save")) {
                    if let value = Int(maxHistoryInput), value >= 5, value <= 100 {
                        clipboardManager.maxHistoryCount = value
                        showingSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showingSaved = false
                        }
                    }
                }
            }
            
            Divider()
            
            // Limite de arquivo
            HStack {
                Image(systemName: "doc.badge.gearshape")
                    .foregroundColor(.orange)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("file_limit"))
                        .font(.body)
                    Text(localization.localizedString("file_limit_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                TextField("", text: $maxFileSizeInput)
                    .frame(width: 60)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onAppear {
                        let currentSize = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.maxFileSize)
                        maxFileSizeInput = String(currentSize > 0 ? currentSize / (1024 * 1024) : 5)
                    }
                Button(localization.localizedString("save")) {
                    if let value = Int(maxFileSizeInput), value >= 1, value <= 50 {
                        UserDefaults.standard.set(value * 1024 * 1024, forKey: AppConstants.UserDefaultsKeys.maxFileSize)
                        showingSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showingSaved = false
                        }
                    }
                }
            }
            
            Divider()
            
            // Limite de pasta
            HStack {
                Image(systemName: "folder.badge.gearshape")
                    .foregroundColor(.yellow)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("folder_limit"))
                        .font(.body)
                    Text(localization.localizedString("folder_limit_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                TextField("", text: $maxFolderSizeInput)
                    .frame(width: 60)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onAppear {
                        let currentSize = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.maxFolderSize)
                        maxFolderSizeInput = String(currentSize > 0 ? currentSize / (1024 * 1024) : 5)
                    }
                Button(localization.localizedString("save")) {
                    if let value = Int(maxFolderSizeInput), value >= 1, value <= 50 {
                        UserDefaults.standard.set(value * 1024 * 1024, forKey: AppConstants.UserDefaultsKeys.maxFolderSize)
                        showingSaved = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showingSaved = false
                        }
                    }
                }
            }
            
            Divider()
            
            // Mostrar app de origem
            HStack {
                Image(systemName: "app.badge.checkmark")
                    .foregroundColor(.teal)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("show_source_app"))
                        .font(.body)
                    Text(localization.localizedString("show_source_app_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Toggle("", isOn: $showSourceApp)
                    .onChange(of: showSourceApp) { newValue in
                        UserDefaults.standard.set(newValue, forKey: AppConstants.UserDefaultsKeys.showSourceApp)
                    }
            }
            
            Divider()
            
            // Mostrar badge de categoria
            HStack {
                Image(systemName: "tag")
                    .foregroundColor(.indigo)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(localization.localizedString("show_category_badge"))
                        .font(.body)
                    Text(localization.localizedString("show_category_badge_desc"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Toggle("", isOn: $showCategoryBadge)
                    .onChange(of: showCategoryBadge) { newValue in
                        UserDefaults.standard.set(newValue, forKey: AppConstants.UserDefaultsKeys.showCategoryBadge)
                    }
            }
            
            if showingSaved {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text(localization.localizedString("settings_saved"))
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            
            Spacer()
            
            let currentLabel = localization.localizedString("current")
            let itemsLabel = localization.localizedString("items")
            Text("\(currentLabel): \(clipboardManager.history.count)/\(clipboardManager.maxHistoryCount) \(itemsLabel)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(20)
        .frame(width: 400, height: 500)
        .onAppear {
            showSourceApp = UserDefaults.standard.bool(forKey: AppConstants.UserDefaultsKeys.showSourceApp)
            showCategoryBadge = UserDefaults.standard.bool(forKey: AppConstants.UserDefaultsKeys.showCategoryBadge)
        }
    }
}
