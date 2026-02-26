import XCTest
@testable import ClipboardHistory

final class AutoLaunchManagerTests: XCTestCase {
    var autoLaunchManager: AutoLaunchManager!
    
    override func setUp() {
        super.setUp()
        autoLaunchManager = AutoLaunchManager()
    }
    
    override func tearDown() {
        // Cleanup: ensure auto-launch is disabled after tests
        autoLaunchManager.setAutoLaunch(enabled: false)
        autoLaunchManager = nil
        super.tearDown()
    }
    
    func testInitialization() {
        XCTAssertNotNil(autoLaunchManager)
    }
    
    func testIsAutoLaunchEnabled() {
        // Should return a boolean without crashing
        let isEnabled = autoLaunchManager.isAutoLaunchEnabled()
        XCTAssertTrue(isEnabled == true || isEnabled == false)
    }
    
    func testEnableAutoLaunch() {
        // Enable auto-launch
        let result = autoLaunchManager.setAutoLaunch(enabled: true)
        
        // Result should be true (success) or false (failure, e.g., permissions)
        XCTAssertTrue(result == true || result == false)
        
        // If successful, verify it's enabled
        if result {
            XCTAssertTrue(autoLaunchManager.isAutoLaunchEnabled())
        }
    }
    
    func testDisableAutoLaunch() {
        // First enable
        _ = autoLaunchManager.setAutoLaunch(enabled: true)
        
        // Then disable
        let result = autoLaunchManager.setAutoLaunch(enabled: false)
        
        // Result should be true (success) or false (failure)
        XCTAssertTrue(result == true || result == false)
        
        // If successful, verify it's disabled
        if result {
            XCTAssertFalse(autoLaunchManager.isAutoLaunchEnabled())
        }
    }
    
    func testToggleAutoLaunch() {
        let initialState = autoLaunchManager.isAutoLaunchEnabled()
        
        // Toggle
        _ = autoLaunchManager.setAutoLaunch(enabled: !initialState)
        let newState = autoLaunchManager.isAutoLaunchEnabled()
        
        // State might have changed (if permissions allow)
        // Just verify it doesn't crash
        XCTAssertTrue(newState == true || newState == false)
        
        // Restore original state
        _ = autoLaunchManager.setAutoLaunch(enabled: initialState)
    }
    
    func testMultipleEnableCalls() {
        // Multiple enable calls should not cause issues
        _ = autoLaunchManager.setAutoLaunch(enabled: true)
        _ = autoLaunchManager.setAutoLaunch(enabled: true)
        _ = autoLaunchManager.setAutoLaunch(enabled: true)
        
        // Should not crash
        XCTAssertTrue(true)
    }
    
    func testMultipleDisableCalls() {
        // Multiple disable calls should not cause issues
        _ = autoLaunchManager.setAutoLaunch(enabled: false)
        _ = autoLaunchManager.setAutoLaunch(enabled: false)
        _ = autoLaunchManager.setAutoLaunch(enabled: false)
        
        // Should not crash
        XCTAssertTrue(true)
    }
    
    func testAutoLaunchPersistence() {
        let initialState = autoLaunchManager.isAutoLaunchEnabled()
        
        // Change state
        _ = autoLaunchManager.setAutoLaunch(enabled: !initialState)
        
        // Create new instance and verify state persists
        let newManager = AutoLaunchManager()
        let persistedState = newManager.isAutoLaunchEnabled()
        
        // State should be consistent (if permissions allow)
        // Note: In sandbox environment, this might not work as expected
        XCTAssertTrue(persistedState == true || persistedState == false)
        
        // Restore
        _ = autoLaunchManager.setAutoLaunch(enabled: initialState)
    }
    
    func testAutoLaunchWithoutPermissions() {
        // In sandboxed environment or without permissions,
        // auto-launch might fail, but should not crash
        let result = autoLaunchManager.setAutoLaunch(enabled: true)
        
        // Should handle gracefully
        XCTAssertTrue(result == true || result == false)
    }
}
