import SwiftUI

struct BugReportSheet: View {
    @ObservedObject var localization: LocalizationManager
    @Environment(\.presentationMode) var presentationMode
    @State private var description: String = ""
    @State private var sending = false
    @State private var sent = false
    @State private var error: String?
    @State private var showToast = false

    var body: some View {
        ZStack {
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
                    presentationMode.wrappedValue.dismiss()
                }
                .disabled(sending)
                Button(localization.localizedString("send")) {
                    sendReport()
                }
                .disabled(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sending)
            }
            if sending {
                HStack {
                    Spacer()
                    ProgressView()
                        .scaleEffect(0.8)
                    Text(localization.localizedString("sending"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
            if let error = error {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            }
            if sent {
                // Toast message
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Text(localization.localizedString("bug_report_sent"))
                            .padding(12)
                            .background(Color.green.opacity(0.95))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        Spacer()
                    }
                    Spacer()
                }
                .transition(.opacity)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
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
            "email": AppInfo.supportEmail, // ou pode pedir email do usuário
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