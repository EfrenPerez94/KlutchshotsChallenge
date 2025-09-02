//
//  VideoListView.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import SwiftUI

struct VideoListView: View {
    @StateObject var viewModel: VideoListViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading…")
                } else if let msg = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text("Error").font(.headline)
                        Text(msg).multilineTextAlignment(.center)
                        Button("Retry") { viewModel.load() }
                    }
                    .padding()
                } else {
                    List(viewModel.videos) { video in
                        NavigationLink(value: video) {
                            VideoRowView(video: video)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Videos")
            .navigationDestination(for: Video.self) { video in
                VideoDetailView(viewModel: .init(video: video))
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.98)),
                                                                removal: .opacity))
            }
        }
        .task { if viewModel.videos.isEmpty { viewModel.load() } }
    }
}
