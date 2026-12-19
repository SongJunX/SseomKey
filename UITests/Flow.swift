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
    func testExtension() throws {
        tap("Keyboard")
        let field = app.textFields["testField"].firstMatch
        field.tap()
        // Only exercise a keyboard that has been enabled and selected by the tester.
        _ = app.buttons["Paste"].firstMatch.waitForExistence(timeout:8)
        snap("keyboard")
        try XCTSkipUnless(app.buttons["Paste"].firstMatch.exists, "Enable SseomKey in the simulator first.")
        sleep(1)
        let paste = app.buttons["Paste"].firstMatch
        let replyButton = paste.coordinate(withNormalizedOffset:CGVector(dx:0,dy:0.5))
            .withOffset(CGVector(dx:-42,dy:0))
        replyButton.tap()
        snap("panel")
        sleep(1)
        tap("Try an example")
        snap("three")
        sleep(2)
        tap("Playful")
        sleep(1)
        tap("you caught me. i was going for subtle")
        sleep(1)
        tap("!")
        sleep(1)
        XCTAssertEqual(field.value as? String,"you caught me. i was going for subtle!")
        snap("inserted")
    }
}
