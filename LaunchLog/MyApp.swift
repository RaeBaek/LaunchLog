//
//  MyApp.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/7/26.
//

import SwiftUI

#if DEBUG
import Foundation
import Shared
#endif

@main struct MyApp: App {
    #if DEBUG
    private let retryFixture: LaunchListRetryFixture? = ProcessInfo.processInfo.arguments
        .contains("--ui-test-launch-list-retry") ? LaunchListRetryFixture() : nil
    #endif

    var body: some Scene {
        WindowGroup {
            rootView
        }
    }

    private var rootView: ContentView {
        #if DEBUG
        if let retryFixture {
            return ContentView(fetchRecentLaunches: retryFixture.fetchRecentLaunches)
        }
        #endif
        return ContentView()
    }
}

#if DEBUG
@MainActor
private final class LaunchListRetryFixture {
    private var didFailFirstRequest = false

    func fetchRecentLaunches() async throws -> [LaunchSummary] {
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
