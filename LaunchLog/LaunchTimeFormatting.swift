//
//  LaunchTimeFormatting.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/8/26.
//

import Foundation

func formattedLaunchTime(_ value: String) -> String {
    let date = (try? Date(value, strategy: .iso8601))
        ?? (try? Date(value, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true)))
    return date?.formatted(date: .abbreviated, time: .shortened) ?? value
}
