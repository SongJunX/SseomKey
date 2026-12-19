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
        tap("Flirty")
        tap("suggest")
        let first = app.staticTexts["draft1"].firstMatch
        guard first.waitForExistence(timeout:220) else {
            snap("failed")
            return XCTFail(app.staticTexts.allElementsBoundByIndex.map { $0.label }.joined(separator:" | "))
        }
        let text = first.label
        XCTAssertFalse(text.isEmpty)
        XCTAssertTrue(app.staticTexts["tip1"].firstMatch.exists)
        XCTAssertTrue(app.staticTexts["draft3"].firstMatch.exists)
        snap("replies")
        sleep(2)
        if app.buttons["Unsave reply"].firstMatch.exists { tap("Unsave reply") }
        tap("Save reply")
        tap("Copy")
        XCTAssertTrue(app.staticTexts["Reply copied"].waitForExistence(timeout:3))
        tap("Edit")
        tap("Saved")
        let saved = app.staticTexts["savedDraft"].firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout:3))
        XCTAssertEqual(saved.label,text)
        snap("saved")
        tap("Unsave reply")
        tap("Keyboard")
        snap("setup")
    }
    func waitForInput(_ field: XCUIElement, _ text: String) {
        let updated = XCTNSPredicateExpectation(predicate:NSPredicate(format:"value == %@",text),object:field)
        if XCTWaiter.wait(for:[updated],timeout:12) != .completed {
            snap("inputMismatch")
            XCTAssertEqual(field.value as? String,text)
        }
    }
    func testExtension() throws {
        tap("Keyboard")
        let field = app.textFields["testField"].firstMatch
        field.tap()
        let reply = app.buttons["openReplies"].firstMatch
        _ = reply.waitForExistence(timeout:8)
        snap("keyboard")
        try XCTSkipUnless(reply.exists, "Enable and select SseomKey on the simulator first.")
        sleep(1)
        reply.tap()
        snap("panel")
        sleep(1)
        tap("Try an example")
        let option = app.buttons["candidate0"].firstMatch
        guard option.waitForExistence(timeout:220) else {
            snap("extensionFailure")
            return XCTFail(app.staticTexts.allElementsBoundByIndex.map { $0.label }.joined(separator:" | "))
        }
        snap("three")
        let text = option.label
        XCTAssertFalse(text.isEmpty)
        sleep(2)
        tap("Show tips")
        XCTAssertTrue(app.buttons["coach0"].firstMatch.waitForExistence(timeout:4))
        sleep(1)
        snap("tips")
        sleep(2)
        tap("coach0")
        sleep(1)
        tap("candidate0")
        waitForInput(field,text)
        sleep(1)
        tap("!")
        waitForInput(field,text+"!")
        snap("inserted")
        sleep(2)
    }
}
