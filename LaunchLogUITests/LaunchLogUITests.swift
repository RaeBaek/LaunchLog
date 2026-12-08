//
//  LaunchLogUITests.swift
//  LaunchLogUITests
//
//  Created by 백래훈 on 12/7/26.
//

import XCTest

final class LaunchLogUITests: XCTestCase {
    @MainActor
    func testRetryShowsLaunchListAfterInitialFailure() {
        continueAfterFailure = false

        let app = XCUIApplication()
        app.launchArguments.append("--ui-test-launch-list-retry")
        app.launch()

        let error = app.descendants(matching: .any).matching(identifier: "launch-list-error").firstMatch
        let retryButton = app.buttons["launch-list-retry"]

        XCTAssertTrue(error.waitForExistence(timeout: 10))
        XCTAssertTrue(retryButton.exists)
        retryButton.tap()

        let launch = app.staticTexts["LaunchLog UI Test Mission"]
        XCTAssertTrue(launch.waitForExistence(timeout: 10))
        XCTAssertFalse(error.exists)
    }
}
