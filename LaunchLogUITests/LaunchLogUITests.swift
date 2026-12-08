//
//  LaunchLogUITests.swift
//  LaunchLogUITests
//
//  Created by 백래훈 on 12/8/26.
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

        let launch = app.descendants(matching: .any).matching(identifier: "LaunchLog UI Test Mission").firstMatch
        XCTAssertTrue(launch.waitForExistence(timeout: 10))
        XCTAssertFalse(error.exists)
    }
}
