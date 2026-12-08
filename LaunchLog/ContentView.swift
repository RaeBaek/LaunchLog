//
//  ContentView.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/7/26.
//

import Foundation
import SwiftUI

import Shared

struct ContentView: View {
    private enum State {
        case loading
        case loaded([LaunchSummary])
        case failed
    }

    @State private var state: State = .loading
    @State private var retryCount = 0
    private let fetchRecentLaunches: @MainActor () async throws -> [LaunchSummary]

    init(fetchRecentLaunches: @escaping @MainActor () async throws -> [LaunchSummary] = {
        try await LaunchLibraryClient.shared.fetchRecentLaunches()
    }) {
        self.fetchRecentLaunches = fetchRecentLaunches
    }

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .loading:
                    ProgressView("발사 기록을 불러오는 중")
                case .loaded(let launches) where launches.isEmpty:
                    ContentUnavailableView("발사 기록이 없어요", systemImage: "tray")
                case .loaded(let launches):
                    List(launches, id: \.id) { launch in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(launch.name)
                                .font(.headline)

                            if let launchTime = launch.launchTime {
                                Text(formattedLaunchTime(launchTime))
                                    .foregroundStyle(.secondary)
                            }

                            if let status = launch.status {
                                Text(status)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                case .failed:
                    ContentUnavailableView {
                        Label("발사 기록을 불러오지 못했어요", systemImage: "exclamationmark.triangle")
                            .accessibilityIdentifier("launch-list-error")
                    } description: {
                        Text("잠시 후 다시 시도해 주세요.")
                    } actions: {
                        Button("다시 시도") {
                            retryCount += 1
                        }
                        .accessibilityIdentifier("launch-list-retry")
                    }
                }
            }
            .navigationTitle("최근 발사")
        }
        .task(id: retryCount) {
            await loadRecentLaunches()
        }
    }

    @MainActor
    private func loadRecentLaunches() async {
        guard !Task.isCancelled else { return }
        state = .loading

        do {
            let launches = try await fetchRecentLaunches()
            guard !Task.isCancelled else { return }
            state = .loaded(launches)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }

    private func formattedLaunchTime(_ value: String) -> String {
        let date = (try? Date(value, strategy: .iso8601))
            ?? (try? Date(value, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true)))
        return date?.formatted(date: .abbreviated, time: .shortened) ?? value
    }
}

#Preview {
    ContentView()
}
