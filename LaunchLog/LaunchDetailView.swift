//
//  LaunchDetailView.swift
//  LaunchLog
//
//  Created by 백래훈 on 12/8/26.
//

import Foundation
import SwiftUI

import Shared

struct LaunchDetailView: View {
    private enum State {
        case loading
        case loaded(LaunchDetail)
        case failed
    }

    let launchID: String

    @State private var state: State = .loading
    @State private var retryCount = 0

    var body: some View {
        Group {
            switch state {
            case .loading:
                ProgressView("발사 상세 정보를 불러오는 중")
            case .loaded(let detail):
                detailList(detail)
            case .failed:
                ContentUnavailableView {
                    Label("발사 상세 정보를 불러오지 못했어요", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("잠시 후 다시 시도해 주세요.")
                } actions: {
                    Button("다시 시도") {
                        retryCount += 1
                    }
                }
            }
        }
        .navigationTitle("발사 상세")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: retryCount) {
            await loadDetail()
        }
    }

    private func detailList(_ detail: LaunchDetail) -> some View {
        List {
            Section("발사 정보") {
                Text(detail.name)
                    .font(.headline)

                if let launchTime = detail.launchTime, !launchTime.isEmpty {
                    LabeledContent("발사 시각", value: formattedLaunchTime(launchTime))
                }

                if let status = detail.status, !status.isEmpty {
                    LabeledContent("발사 상태", value: status)
                }

                if let provider = detail.launchServiceProviderName, !provider.isEmpty {
                    LabeledContent("발사 기관", value: provider)
                }

                if let padName = detail.padName, !padName.isEmpty {
                    LabeledContent("발사대", value: padName)
                }
            }

            if let missionDescription = detail.missionDescription?.trimmingCharacters(in: .whitespacesAndNewlines),
               !missionDescription.isEmpty {
                Section("임무 설명") {
                    Text(missionDescription)
                }
            }
        }
    }

    @MainActor
    private func loadDetail() async {
        guard !Task.isCancelled else { return }
        state = .loading

        do {
            let detail = try await LaunchLibraryClient.shared.fetchLaunchDetail(launchId: launchID)
            guard !Task.isCancelled else { return }
            state = .loaded(detail)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }
}
