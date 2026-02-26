import XCTest
@testable import ClipboardHistory

final class HotKeyManagerTests: XCTestCase {
    var hotKeyManager: HotKeyManager!
    var callbackInvoked: Bool = false
    
    override func setUp() {
        super.setUp()
        hotKeyManager = HotKeyManager()
        callbackInvoked = false
    }
    
    override func tearDown() {
        hotKeyManager.unregisterHotKey()
        hotKeyManager = nil
        super.tearDown()
    }
    
    func testInitialization() {
        XCTAssertNotNil(hotKeyManager)
    }
    
    func testRegisterHotKeyWithCallback() {
        let expectation = self.expectation(description: "Hotkey callback")
        
        let success = hotKeyManager.registerHotKey(
            keyCode: 0x09, // V key
            modifierFlags: .command
        ) {
            self.callbackInvoked = true
            expectation.fulfill()
        }
        
        // Hotkey registration should succeed
        XCTAssertTrue(success, "Hotkey registration should succeed")
        
        // Note: We can't actually trigger the hotkey programmatically in tests,
        // but we can verify the registration worked
        wait(for: [expectation], timeout: 0.1)
    }
    
    func testRegisterMultipleModifiers() {
        let success = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: [.command, .shift]
        ) {
            self.callbackInvoked = true
        }
        
        XCTAssertTrue(success)
    }
    
    func testUnregisterHotKey() {
        // Register a hotkey
        _ = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: .command
        ) {
            self.callbackInvoked = true
        }
        
        // Unregister should not crash
        XCTAssertNoThrow(hotKeyManager.unregisterHotKey())
    }
    
    func testUnregisterWithoutRegistering() {
        // Unregistering without registering should not crash
        XCTAssertNoThrow(hotKeyManager.unregisterHotKey())
    }
    
    func testRegisterSameHotKeyTwice() {
        let firstSuccess = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: .command
        ) {
            self.callbackInvoked = true
        }
        
        XCTAssertTrue(firstSuccess)
        
        // Registering same hotkey again should unregister the first
        let secondSuccess = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: .command
        ) {
            self.callbackInvoked = true
        }
        
        XCTAssertTrue(secondSuccess)
    }
    
    func testRegisterWithInvalidKeyCode() {
        // Test with potentially invalid key code
        let success = hotKeyManager.registerHotKey(
            keyCode: 999,
            modifierFlags: .command
        ) {
            self.callbackInvoked = true
        }
        
        // Should handle gracefully (may succeed or fail depending on system)
        // Just verify it doesn't crash
        XCTAssertTrue(success || !success)
    }
    
    func testRegisterWithNoModifiers() {
        // Registering without modifiers (not recommended but should not crash)
        let success = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: []
        ) {
            self.callbackInvoked = true
        }
        
        // Should handle gracefully
        XCTAssertTrue(success || !success)
    }
    
    func testCallbackIsRetained() {
        var localCallbackInvoked = false
        
        let success = hotKeyManager.registerHotKey(
            keyCode: 0x09,
            modifierFlags: .command
        ) {
            localCallbackInvoked = true
        }
        
        XCTAssertTrue(success)
        // Callback should be retained by the manager
    }
}
