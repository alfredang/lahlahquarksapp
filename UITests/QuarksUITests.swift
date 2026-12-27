import XCTest

@MainActor
final class QuarksUITests: XCTestCase {
    private func launch(_ screen: String? = nil) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        if let screen { app.launchEnvironment["LLQ_SCREEN"] = screen }
        app.launch()
        return app
    }

    private func scroll(_ app: XCUIApplication, to element: XCUIElement) {
        for _ in 0..<8 where !(element.exists && element.isHittable) { app.swipeUp() }
    }

    func testOpenEveryKindOfParticle() {
        let app = launch()
        for (id, name) in [("t", "Top quark"), ("numu", "Muon neutrino"), ("g", "Gluon"), ("h", "Higgs boson")] {
            let tile = app.buttons["tile-\(id)"]
            XCTAssertTrue(tile.waitForExistence(timeout: 10))
            tile.tap()
            XCTAssertTrue(app.navigationBars[name].waitForExistence(timeout: 5))
            XCTAssertTrue(app.staticTexts["Characteristics"].exists)
            app.navigationBars.buttons.firstMatch.tap()
        }
    }

    func testModesAndGenerations() {
        let app = launch()
        XCTAssertTrue(app.buttons["Generation 1"].waitForExistence(timeout: 10))
        app.buttons["Generation 3"].tap()
        XCTAssertTrue(app.staticTexts["Third generation"].waitForExistence(timeout: 5))
        app.buttons["Charge"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Electric charge"].waitForExistence(timeout: 5))
        app.buttons["Mass"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Mass"].waitForExistence(timeout: 5))
    }

    func testAntimatterSwitch() {
        let app = launch("particle:e")
        let anti = app.buttons["Antimatter"].firstMatch
        XCTAssertTrue(anti.waitForExistence(timeout: 10))
        scroll(app, to: anti)
        anti.tap()
        XCTAssertTrue(app.staticTexts["Positron"].firstMatch.waitForExistence(timeout: 5))
    }

    func testBuildANeutron() {
        let app = launch("build:uud")
        XCTAssertTrue(app.staticTexts["Proton"].waitForExistence(timeout: 10))
        for id in ["u", "d", "d"] {
            let quark = app.buttons["add-\(id)"]
            scroll(app, to: quark)
            quark.tap()
        }
        XCTAssertTrue(app.staticTexts["Neutron"].firstMatch.waitForExistence(timeout: 5))
    }

    func testTimelineShowsPrizes() {
        let app = launch("timeline")
        XCTAssertTrue(app.staticTexts["17 of 17 particles found"].waitForExistence(timeout: 10) || app.otherElements.containing(NSPredicate(format: "label CONTAINS '17 of 17'")).firstMatch.exists)
        app.buttons["Nobel Prizes"].tap()
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'J.J. Thomson'")).firstMatch.waitForExistence(timeout: 5))
    }

    func testQuizRound() {
        let app = launch("quiz")
        app.buttons["Start quiz"].tap()
        for index in 0..<10 {
            let option = app.buttons.matching(identifier: "option").firstMatch
            XCTAssertTrue(option.waitForExistence(timeout: 5))
            scroll(app, to: option)
            option.tap()
            let next = app.buttons[index < 9 ? "Next question" : "See my score"]
            XCTAssertTrue(next.waitForExistence(timeout: 5))
            scroll(app, to: next)
            next.tap()
        }
        XCTAssertTrue(app.buttons["Play again"].waitForExistence(timeout: 5))
    }

    func testMoreHasPrivacyAndTerms() {
        let app = launch("more")
        XCTAssertTrue(app.staticTexts["LahLah Quarks"].waitForExistence(timeout: 10))
        for name in ["Privacy Policy", "Terms of Use"] {
            let link = app.descendants(matching: .any)[name].firstMatch
            for _ in 0..<4 where !link.exists { app.swipeUp() }
            XCTAssertTrue(link.exists, name)
        }
    }
}
