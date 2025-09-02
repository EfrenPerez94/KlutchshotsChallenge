//
//  VideoRowView.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import SwiftUI

import SwiftUI

struct VideoRowView: View {
    let video: Video
    @State private var isDownloaded = false

    var body: some View {
        HStack(spacing: 12) {
            CachedAsyncImage(url: video.thumbnailUrl)
                .scaledToFill()
                .frame(width: 120, height: 72)
                .clipped()
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(video.title).font(.headline).lineLimit(2)
                    if isDownloaded {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .accessibilityLabel("Disponible offline")
                    }
                }
                Text("\(video.author) • \(video.views)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(video.duration)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .task {
            // Checa existencia local una vez que la celda aparece
            let remote = video.safeUrl ?? video.videoUrl
            isDownloaded = DownloadManager.shared.isDownloaded(remote)
        }
    }
}
