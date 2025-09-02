//
//  VideoListViewModel.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import Foundation
import Combine

@MainActor
final class VideoListViewModel: ObservableObject {
    @Published private(set) var videos: [Video] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service: VideosAPIService
    private var bag = Set<AnyCancellable>()

    init(service: VideosAPIService) {
        self.service = service
    }

    func load() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let items = try await service.videoList()
                videos = items
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
