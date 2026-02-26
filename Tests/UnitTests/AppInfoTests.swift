import XCTest
@testable import ClipboardHistory

final class AppInfoTests: XCTestCase {
    
    func testAppNameNotEmpty() {
        let appName = AppInfo.appName
        XCTAssertFalse(appName.isEmpty, "App name should not be empty")
    }
    
    func testAppVersionNotEmpty() {
        let version = AppInfo.appVersion
        XCTAssertFalse(version.isEmpty, "App version should not be empty")
        // Version should follow semantic versioning pattern (X.Y.Z)
        let versionPattern = "^\\d+\\.\\d+\\.\\d+$"
        let regex = try? NSRegularExpression(pattern: versionPattern)
        let range = NSRange(version.startIndex..<version.endIndex, in: version)
        XCTAssertNotNil(regex?.firstMatch(in: version, range: range), 
                       "Version should follow semantic versioning (X.Y.Z)")
    }
    
    func testBuildNumberNotEmpty() {
        let buildNumber = AppInfo.buildNumber
        XCTAssertFalse(buildNumber.isEmpty, "Build number should not be empty")
        // Build number should be numeric
        XCTAssertNotNil(Int(buildNumber), "Build number should be numeric")
    }
    
    func testBundleIdentifierNotEmpty() {
        let bundleId = AppInfo.bundleIdentifier
        XCTAssertFalse(bundleId.isEmpty, "Bundle identifier should not be empty")
        XCTAssertTrue(bundleId.contains("."), "Bundle identifier should contain dots")
    }
    
    func testFullVersion() {
        let fullVersion = AppInfo.fullVersion
        XCTAssertFalse(fullVersion.isEmpty)
        XCTAssertTrue(fullVersion.contains(AppInfo.appVersion))
        XCTAssertTrue(fullVersion.contains(AppInfo.buildNumber))
    }
    
    func testCopyrightNotEmpty() {
        let copyrightText = AppInfo.copyright
        XCTAssertFalse(copyrightText.isEmpty, "Copyright should not be empty")
        XCTAssertTrue(copyrightText.contains("©") || copyrightText.contains("Copyright"))
    }
    
    func testSupportEmailNotEmpty() {
        let email = AppInfo.supportEmail
        XCTAssertFalse(email.isEmpty, "Support email should not be empty")
        XCTAssertTrue(email.contains("@"), "Email should contain @")
        XCTAssertTrue(email.contains("."), "Email should contain domain")
    }
    
    func testDeveloperNameNotEmpty() {
        let name = AppInfo.developerName
        XCTAssertFalse(name.isEmpty, "Developer name should not be empty")
    }
    
    func testMacOSVersionNotEmpty() {
        let version = AppInfo.macOSVersion
        XCTAssertFalse(version.isEmpty, "macOS version should not be empty")
    }
    
    func testAllInfoPropertiesConsistent() {
        // Verify all properties can be accessed without crashes
        let _ = AppInfo.appName
        let _ = AppInfo.appVersion
        let _ = AppInfo.buildNumber
        let _ = AppInfo.bundleIdentifier
        let _ = AppInfo.fullVersion
        let _ = AppInfo.copyright
        let _ = AppInfo.supportEmail
        let _ = AppInfo.developerName
        let _ = AppInfo.macOSVersion
        let _ = AppInfo.deviceName
    }
}
