import XCTest

final class Flow: XCTestCase {
    let app = XCUIApplication()
    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = ["-AppleLanguages","(en)","-AppleLocale","en_US"]
        app.launch()
    }

    func snap(_ name:String) {
        let attachment = XCTAttachment(screenshot:XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    func tap(_ label:String) {
        let button = app.buttons[label].firstMatch
        if !button.exists { XCTAssertTrue(button.waitForExistence(timeout:3),label) }
        button.tap()
    }

    func testConversation() {
        tap("Try an example")
        snap("compose")
        tap("Playful")
        tap("Polished")
        tap("suggest")
        XCTAssertTrue(app.staticTexts["You caught me. I was going for subtle."].waitForExistence(timeout:3))
        snap("replies")
        if app.buttons["Unsave reply"].firstMatch.exists { tap("Unsave reply") }
        tap("Save reply")
        tap("Copy")
        XCTAssertTrue(app.staticTexts["Reply copied"].waitForExistence(timeout:2))
        tap("Edit")
        tap("Saved")
        XCTAssertTrue(app.staticTexts["You caught me. I was going for subtle."].exists)
        snap("saved")
        tap("Unsave reply")
        tap("Keyboard")
        snap("setup")
    }
}
