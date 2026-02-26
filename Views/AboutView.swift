import SwiftUI

struct AboutView: View {
    @EnvironmentObject var localization: LocalizationManager
    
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
            
            // Copyright
            VStack(spacing: 8) {
                Text(localization.localizedString("copyright"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Button(action: {
                    let subject = "\(AppInfo.appName) - Bug Report"
                    let body = "\n\n---\nVersion: \(AppInfo.fullVersion)\nmacOS: \(AppInfo.macOSVersion)"
                    
                    guard let url = URLValidator.createMailtoURL(email: AppInfo.supportEmail, subject: subject, body: body) else {
                        AppLogger.error("Failed to create safe mailto URL", log: AppLogger.general)
                        return
                    }
                    
                    NSWorkspace.shared.open(url)
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.bubble")
                        Text(localization.localizedString("report_bug"))
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .buttonStyle(PlainButtonStyle())
                
                #if DEBUG
                // Botão de teste apenas em DEBUG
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
    }
}
