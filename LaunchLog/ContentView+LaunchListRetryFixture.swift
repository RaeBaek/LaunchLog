//
//  ContentView+LaunchListRetryFixture.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/8/26.
//

import Foundation

import Shared

extension ContentView {
    @MainActor
    static func makeRoot() -> ContentView {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--ui-test-launch-list-retry") {
            var didFailFirstRequest = false

            return ContentView {
                guard didFailFirstRequest else {
                    didFailFirstRequest = true
                    throw URLError(.notConnectedToInternet)
                }

                return [LaunchSummary(
                    id: "ui-test-launch",
                    name: "LaunchLog UI Test Mission",
                    launchTime: nil,
                    status: nil
                )]
            }
        }
        #endif

        return ContentView()
    }
}
