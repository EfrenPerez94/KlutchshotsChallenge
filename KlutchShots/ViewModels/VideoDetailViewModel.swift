//
//  VideoDetailViewModel.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import Foundation
import AVKit
import Combine

@MainActor
final class VideoDetailViewModel: ObservableObject {
    @Published var isDownloaded = false
    @Published var isBuffering = false
    @Published var downloadProgress: Double = 0
    @Published var downloadedFileURL: URL?

    let video: Video
    let player: AVPlayer

    private var itemStatusCancellable: AnyCancellable?
    private var progressCancellable: AnyCancellable?
    private var completionCancellable: AnyCancellable?

    private var remoteURL: URL?

    init(video: Video) {
        self.video = video
        remoteURL = video.safeUrl ?? video.videoUrl
        // Si ya está descargado, usa el archivo local y marca estado
        if let local = DownloadManager.shared.localFileURL(for: remoteURL!) {
            self.downloadedFileURL = local
            self.isDownloaded = true
            self.player = AVPlayer(url: local)
        } else {
            self.isDownloaded = false
            self.player = AVPlayer(url: remoteURL!)
        }
        observeBuffering()
    }

    private func observeBuffering() {
        guard let item = player.currentItem else { return }
        itemStatusCancellable = item.publisher(for: \.status, options: [.new, .initial])
            .map { $0 == .unknown }
            .receive(on: DispatchQueue.main)
            .assign(to: \.isBuffering, on: self)

        _ = item.publisher(for: \.isPlaybackLikelyToKeepUp, options: [.new, .initial])
            .map { !$0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] buffering in
                self?.isBuffering = buffering
            }
    }

    func play() { player.play() }
    func pause() { player.pause() }

    func startDownload() {
        // SIEMPRE suscríbete con la URL REMOTA
        progressCancellable = DownloadManager.shared
            .progressPublisher(for: remoteURL!)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] p in self?.downloadProgress = p }

        completionCancellable = DownloadManager.shared
            .completionPublisher(for: remoteURL!)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                switch result {
                case .success(let fileURL):
                    self?.downloadedFileURL = fileURL
                    self?.isDownloaded = true
                    // Cambia a reproducir local
                    self?.player.replaceCurrentItem(with: AVPlayerItem(url: fileURL))
                case .failure(let err):
                    print("Download error:", err.localizedDescription)
                }
            }

        DownloadManager.shared.start(url: remoteURL!)
    }

    func cancelDownload() {
        DownloadManager.shared.cancel(url: remoteURL!)
    }

    // Útil si quieres revalidar al volver a la vista:
    func refreshDownloadState() {
        if let local = DownloadManager.shared.localFileURL(for: remoteURL!) {
            downloadedFileURL = local
            isDownloaded = true
        } else {
            isDownloaded = false
        }
    }
}
