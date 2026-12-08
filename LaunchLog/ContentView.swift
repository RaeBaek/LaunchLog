//
//  ContentView.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/7/26.
//

import Shared
import SwiftUI

struct ContentView: View {
    var body: some View {
        Text(Greeting().message())
            .padding()
    }
}

#Preview {
    ContentView()
}
