//
//  ScreenshotCaptureUITests.swift
//  Grow CompanionUITests
//
//  Walks the app and attaches a PNG of each main screen to the test result.
//  The Screenshots workflow (.github/workflows/screenshots.yml) runs this test,
//  exports the attachments and uploads them.
//
//  It only runs when CAPTURE_SCREENSHOTS=1 is in the environment, so the
//  ordinary iOS CI run skips it and stays fast.
//
//  The screens are found by the labels the app gives them. Each step is wrapped
//  in XCTExpectFailure, so a screen that cannot be reached is reported as an
//  expected failure instead of turning the workflow red: the remaining screens
//  are still captured. Only a grow that never opens fails the run outright.
//

import XCTest

final class ScreenshotCaptureUITests: XCTestCase {

    private static let seedArgument = "-seedScreenshotGrow"
    private static let languageArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]

    private var captureEnabled: Bool {
        ProcessInfo.processInfo.environment["CAPTURE_SCREENSHOTS"] == "1"
    }

    // MARK: - Onboarding

    @MainActor
    func test01Onboarding() throws {
        try XCTSkipUnless(
            captureEnabled,
            "Set CAPTURE_SCREENSHOTS=1 (see the Screenshots workflow) to capture the gallery."
        )

        let app = XCUIApplication()
        app.launchArguments = Self.languageArguments
        app.launch()

        if app.tabBars.buttons["Home"].waitForExistence(timeout: 5) {
            throw XCTSkip("This simulator already has a grow. Erase it to capture onboarding again.")
        }

        step("01-onboarding-language") {
            guard app.staticTexts["Which language should the app use?"].waitForExistence(timeout: 20) else {
                XCTFail("The language step did not appear")
                return
            }
            capture("01-onboarding-language", app: app)
        }

        step("02-onboarding-age") {
            guard tap(beginningWith: "Continue", in: app),
                  waitFor(beginningWith: "I am of legal age", in: app) else {
                XCTFail("The age step did not appear")
                return
            }
            capture("02-onboarding-age", app: app)
        }

        step("03-onboarding-jurisdiction") {
            guard tap(beginningWith: "I am of legal age", in: app),
                  tap(beginningWith: "I understand", in: app),
                  app.staticTexts["Where do you grow?"].waitForExistence(timeout: 20) else {
                XCTFail("The jurisdiction step did not appear")
                return
            }
            capture("03-onboarding-jurisdiction", app: app)
        }

        step("04-onboarding-rule-preview") {
            guard tap(containing: "Choose a state", in: app),
                  tap(beginningWith: "California", in: app) else {
                XCTFail("The state picker did not open")
                return
            }
            _ = app.staticTexts["Where do you grow?"].waitForExistence(timeout: 10)
            capture("04-onboarding-rule-preview", app: app)
        }

        step("05-onboarding-home") {
            guard tap(beginningWith: "Continue", in: app),
                  app.staticTexts["How is the space you grow in set up?"].waitForExistence(timeout: 20) else {
                XCTFail("The residence step did not appear")
                return
            }
            capture("05-onboarding-home", app: app)
        }

        step("06-onboarding-experience") {
            guard tap(beginningWith: "Continue", in: app),
                  app.staticTexts["How much guidance do you want?"].waitForExistence(timeout: 20) else {
                XCTFail("The experience step did not appear")
                return
            }
            capture("06-onboarding-experience", app: app)
        }

        step("07-onboarding-rules") {
            guard tap(beginningWith: "Continue", in: app),
                  app.staticTexts["Check this is your jurisdiction"].waitForExistence(timeout: 20) else {
                XCTFail("The rules step did not appear")
                return
            }
            capture("07-onboarding-rules", app: app)
        }

        // Stops before "Start growing", so no profile is written and the seeded
        // test below still finds an empty store.
        step("08-onboarding-first-plant") {
            guard tap(beginningWith: "This is my jurisdiction", in: app),
                  tap(beginningWith: "Looks right", in: app),
                  app.staticTexts["Add a plant, or skip for now"].waitForExistence(timeout: 20) else {
                XCTFail("The first-plant step did not appear")
                return
            }
            capture("08-onboarding-first-plant", app: app)
        }
    }

    // MARK: - The tracked app

    @MainActor
    func test02MainScreens() throws {
        try XCTSkipUnless(
            captureEnabled,
            "Set CAPTURE_SCREENSHOTS=1 (see the Screenshots workflow) to capture the gallery."
        )

        let app = XCUIApplication()
        app.launchArguments = Self.languageArguments + [Self.seedArgument]
        app.launch()

        guard app.tabBars.buttons["Home"].waitForExistence(timeout: 40) else {
            XCTFail("The seeded grow did not open. Seeding is skipped on a simulator that already has a grow.")
            return
        }

        step("09-home") {
            guard app.staticTexts["Compliance"].waitForExistence(timeout: 20) else {
                XCTFail("The Home screen did not show the compliance card")
                return
            }
            capture("09-home", app: app)
        }

        step("10-quick-log") {
            guard tap(beginningWith: "Quick Log", in: app),
                  app.buttons["Cancel"].waitForExistence(timeout: 20) else {
                XCTFail("Quick Log did not open")
                return
            }
            capture("10-quick-log", app: app)
            app.buttons["Cancel"].tap()
        }

        step("11-garden-timeline") {
            relaunch(app)
            guard tap(beginningWith: "Garden timeline", in: app) else {
                XCTFail("The Garden timeline card was not found")
                return
            }
            capture("11-garden-timeline", app: app, check: { !$0.staticTexts["Compliance"].exists })
        }

        step("12-grow-calendar") {
            relaunch(app)
            guard tap(beginningWith: "Grow calendar", in: app),
                  app.navigationBars["Grow calendar"].waitForExistence(timeout: 20) else {
                XCTFail("The grow calendar did not open")
                return
            }
            capture("12-grow-calendar", app: app)
        }

        step("13-room-detail") {
            relaunch(app)
            guard tap(beginningWith: "4x4 Flower Tent", longerThanPrefix: true, in: app),
                  app.buttons["Measure light distance"].waitForExistence(timeout: 20) else {
                XCTFail("The room dashboard did not open")
                return
            }
            capture("13-room-detail", app: app)
        }

        step("14-plant-detail") {
            relaunch(app)
            guard tap(beginningWith: "Blue Dream no. 1", longerThanPrefix: true, in: app),
                  app.buttons["Log stage"].waitForExistence(timeout: 20) else {
                XCTFail("The plant detail did not open")
                return
            }
            capture("14-plant-detail", app: app)
        }

        step("15-journal") {
            relaunch(app)
            guard openTab("Journal", in: app),
                  app.staticTexts["Journal"].waitForExistence(timeout: 20) else {
                XCTFail("The Journal tab did not open")
                return
            }
            capture("15-journal", app: app)
        }

        step("16-strains") {
            relaunch(app)
            guard openTab("Strains", in: app),
                  app.staticTexts["Strains"].waitForExistence(timeout: 20) else {
                XCTFail("The Strains tab did not open")
                return
            }
            capture("16-strains", app: app)
        }

        step("17-strain-detail") {
            relaunch(app)
            guard openTab("Strains", in: app),
                  tap(beginningWith: "Blue Dream", longerThanPrefix: true, in: app) else {
                XCTFail("The Blue Dream strain was not found")
                return
            }
            capture("17-strain-detail", app: app, check: { !$0.staticTexts["Strains"].exists })
        }

        step("18-rules") {
            relaunch(app)
            guard openTab("Rules", in: app) else {
                XCTFail("The Rules tab did not open")
                return
            }
            capture("18-rules", app: app)
        }

        step("19-settings") {
            relaunch(app)
            guard openTab("Settings", in: app),
                  app.staticTexts["Settings"].waitForExistence(timeout: 20) else {
                XCTFail("The Settings tab did not open")
                return
            }
            capture("19-settings", app: app)
        }

        step("20-education-library") {
            relaunch(app)
            guard openSettingsRow(containing: "Education library", in: app) else {
                XCTFail("The education library row was not found")
                return
            }
            capture("20-education-library", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("21-notification-settings") {
            relaunch(app)
            guard openSettingsRow(containing: "Notifications", in: app) else {
                XCTFail("The notifications row was not found")
                return
            }
            capture("21-notification-settings", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("22-app-lock") {
            relaunch(app)
            guard openSettingsRow(containing: "App lock", in: app) else {
                XCTFail("The app lock row was not found")
                return
            }
            capture("22-app-lock", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("23-room-sensors") {
            relaunch(app)
            guard openSettingsRow(containing: "Room sensors", in: app) else {
                XCTFail("The room sensors row was not found")
                return
            }
            capture("23-room-sensors", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("24-backup") {
            relaunch(app)
            guard openSettingsRow(containing: "Backup and restore", in: app) else {
                XCTFail("The backup row was not found")
                return
            }
            capture("24-backup", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("25-export-and-delete") {
            relaunch(app)
            guard openSettingsRow(containing: "Export and delete", in: app) else {
                XCTFail("The export and delete row was not found")
                return
            }
            capture("25-export-and-delete", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("26-sharing") {
            relaunch(app)
            guard openSettingsRow(containing: "Sharing", in: app) else {
                XCTFail("The sharing row was not found")
                return
            }
            capture("26-sharing", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("27-privacy") {
            relaunch(app)
            guard openSettingsRow(containing: "On-device only", in: app) else {
                XCTFail("The privacy row was not found")
                return
            }
            capture("27-privacy", app: app, check: { !self.settingsIsShowing($0) })
        }

        step("28-harvest-calendar") {
            relaunch(app)
            guard tap(beginningWith: "Harvest calendar", in: app) else {
                XCTFail("The harvest calendar button was not found")
                return
            }
            capture("28-harvest-calendar", app: app, check: { !$0.staticTexts["Compliance"].exists })
        }

        step("29-weekly-recap") {
            relaunch(app)
            guard tap(beginningWith: "Weekly recap", in: app) else {
                XCTFail("The weekly recap button was not found")
                return
            }
            capture("29-weekly-recap", app: app, check: { !$0.staticTexts["Compliance"].exists })
        }

        step("30-grow-calculators") {
            relaunch(app)
            guard tap(beginningWith: "Grow calculators", in: app) else {
                XCTFail("The grow calculators button was not found")
                return
            }
            capture("30-grow-calculators", app: app, check: { !$0.staticTexts["Compliance"].exists })
        }
    }

    // MARK: - Steps

    /// Records a step as an expected failure, so one unreachable screen does not
    /// fail the whole run or stop the screens after it.
    @MainActor
    private func step(_ name: String, _ body: () -> Void) {
        XCTExpectFailure("Screenshot \(name) could not be captured") {
            body()
        }
    }

    @MainActor
    private func capture(_ name: String, app: XCUIApplication, check: ((XCUIApplication) -> Bool)? = nil) {
        if let check, !check(app) {
            XCTFail("The \(name) screen was not reached")
            return
        }
        // Let the push or sheet animation settle before the screenshot.
        Thread.sleep(forTimeInterval: 0.6)
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: - Interaction

    @MainActor
    private func relaunch(_ app: XCUIApplication) {
        app.terminate()
        app.launch()
        _ = app.tabBars.buttons["Home"].waitForExistence(timeout: 40)
    }

    @MainActor
    private func openTab(_ title: String, in app: XCUIApplication) -> Bool {
        let tab = app.tabBars.buttons[title]
        guard tab.waitForExistence(timeout: 20) else { return false }
        tab.tap()
        return true
    }

    @MainActor
    private func openSettingsRow(containing text: String, in app: XCUIApplication) -> Bool {
        guard openTab("Settings", in: app) else { return false }
        let row = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
        return tapWhenVisible(row, in: app)
    }

    /// The Settings screen's first card header. A pushed Settings sub-screen no
    /// longer shows it, so its absence confirms the tap went somewhere new.
    @MainActor
    private func settingsIsShowing(_ app: XCUIApplication) -> Bool {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "Your grow profile"))
            .firstMatch
            .exists
    }

    @MainActor
    private func tap(
        beginningWith prefix: String,
        longerThanPrefix: Bool = false,
        in app: XCUIApplication,
        timeout: TimeInterval = 20
    ) -> Bool {
        let predicate = longerThanPrefix
            ? NSPredicate(format: "label BEGINSWITH %@ AND label != %@", prefix, prefix)
            : NSPredicate(format: "label BEGINSWITH %@", prefix)
        let element = app.descendants(matching: .any).matching(predicate).firstMatch
        guard element.waitForExistence(timeout: timeout) else { return false }
        return tapWhenVisible(element, in: app)
    }

    @MainActor
    private func tap(containing text: String, in app: XCUIApplication, timeout: TimeInterval = 20) -> Bool {
        let textElement = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", text))
            .firstMatch
        guard textElement.waitForExistence(timeout: timeout) else { return false }
        return tapWhenVisible(textElement, in: app)
    }

    @MainActor
    private func waitFor(beginningWith prefix: String, in app: XCUIApplication, timeout: TimeInterval = 20) -> Bool {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", prefix))
            .firstMatch
            .waitForExistence(timeout: timeout)
    }

    @MainActor
    private func tapWhenVisible(_ element: XCUIElement, in app: XCUIApplication, attempts: Int = 8) -> Bool {
        var tries = 0
        while (!element.exists || !element.isHittable) && tries < attempts {
            app.swipeUp()
            tries += 1
        }
        guard element.exists, element.isHittable else { return false }
        element.tap()
        return true
    }
}
