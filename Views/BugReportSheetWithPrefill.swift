import SwiftUI

struct BugReportSheetWithPrefill: View {
    @ObservedObject var localization: LocalizationManager
    var prefill: String
    var onClose: (() -> Void)? = nil
    @Environment(\.presentationMode) var presentationMode
    @State private var description: String = ""
    @State private var sending = false
    @State private var sent = false
    @State private var error: String?

    init(localization: LocalizationManager, prefill: String, onClose: (() -> Void)? = nil) {
        self.localization = localization
        self.prefill = prefill
        self.onClose = onClose
        _description = State(initialValue: prefill)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(localization.localizedString("report_bug"))
                .font(.headline)
            Text(localization.localizedString("bug_report_privacy"))
                .font(.caption)
                .foregroundColor(.secondary)
            TextEditor(text: $description)
                .frame(height: 100)
                .border(Color.gray.opacity(0.2))
                .padding(.bottom, 4)
                .disabled(sending)
            HStack {
                Spacer()
                Button(localization.localizedString("cancel")) {
                    onClose?()
                }
                .disabled(sending)
                Button(localization.localizedString("send")) {
                    sendReport()
                }
                .disabled(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sending)
            }
            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            if sent {
                Text(localization.localizedString("bug_report_sent"))
                    .foregroundColor(.green)
                    .font(.caption)
            }
        }
        .padding(24)
        .frame(width: 400)
    }

    private func sendReport() {
        sending = true
        error = nil
        let context = "\n\n---\nVersion: \(AppInfo.fullVersion)\nmacOS: \(AppInfo.macOSVersion)\nDevice: \(AppInfo.deviceName)\nLanguage: \(Locale.current.identifier)\nDate: \(Date())"
        let body = description + context
        let url = URL(string: "https://formspree.io/f/xykdoorn")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let json: [String: String] = [
            "email": AppInfo.supportEmail,
            "message": body
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: json) else {
            error = localization.localizedString("bug_report_error")
            sending = false
            return
        }
        request.httpBody = data
        URLSession.shared.dataTask(with: request) { _, response, err in
            DispatchQueue.main.async {
                sending = false
                if let err = err {
                    error = err.localizedDescription
                    return
                }
                if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                    sent = true
                } else {
                    error = localization.localizedString("bug_report_error")
                }
            }
        }.resume()
    }
}