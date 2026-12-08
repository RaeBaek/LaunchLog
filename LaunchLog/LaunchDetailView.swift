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
            if let imageUrl = detail.imageUrl,
               let url = URL(string: imageUrl),
               url.scheme?.lowercased() == "https",
               url.host != nil {
                Section {
                    launchImage(url: url, credit: detail.imageCredit)
                }
            }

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

    private func launchImage(url: URL, credit: String?) -> some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView("대표 이미지 불러오는 중")
                    .frame(maxWidth: .infinity, minHeight: 96)
            case .success(let image):
                VStack(alignment: .leading, spacing: 8) {
                    Color.clear
                        .aspectRatio(16.0 / 9.0, contentMode: .fit)
                        .overlay {
                            image
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("발사 대표 이미지")
                        .accessibilityAddTraits(.isImage)

                    if let credit = credit?.trimmingCharacters(in: .whitespacesAndNewlines),
                       !credit.isEmpty {
                        Text("이미지 출처 · \(credit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            case .failure:
                Label("대표 이미지를 불러오지 못했어요", systemImage: "photo")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            @unknown default:
                EmptyView()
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
