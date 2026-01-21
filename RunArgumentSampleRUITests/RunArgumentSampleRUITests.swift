//
//  RunArgumentSampleRUITests.swift
//  RunArgumentSampleRUITests
//
//  Created by Mohamed Salah on 21/01/2026.
//

import XCTest

final class RunArgumentSampleRUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testMockDataConfiguration() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-useMockData",
            "-disableAnimations"
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["Users (Mock Data)"].exists)
        XCTAssertTrue(app.staticTexts["John Doe"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["Jane Smith"].exists)
        XCTAssertTrue(app.staticTexts["Bob Johnson"].exists)
    }

    @MainActor
    func testUserInteraction() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-useMockData",
            "-disableAnimations",
            "-resetUserDefaults"
        ]
        app.launch()

        let addButton = app.buttons["Add Item"]
        XCTAssertTrue(addButton.exists)

        addButton.tap()
        XCTAssertTrue(app.tables.cells.count > 0)
    }

    @MainActor
    func testAPIConfiguration() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-apiBaseURL", "https://staging.api.example.com",
            "-disableAnimations"
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["https://staging.api.example.com"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            let app = XCUIApplication()
            app.launchArguments = ["-useMockData", "-disableAnimations"]
            app.launch()
            app.terminate()
        }
    }
}
