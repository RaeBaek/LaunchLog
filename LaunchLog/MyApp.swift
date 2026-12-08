//
//  MyApp.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/7/26.
//

import SwiftUI

@main struct MyApp: App {
    private let rootView = ContentView.makeRoot()

    var body: some Scene {
        WindowGroup {
            rootView
        }
    }
}
