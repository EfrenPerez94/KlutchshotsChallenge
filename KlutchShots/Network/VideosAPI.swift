//
//  VideosAPI.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 29/08/25.
//

import Foundation

/// Interface for PokeAPI client
protocol VideosAPI {
    func videoList() async throws -> [Video]
}

/// Poke API service connection
final class VideosAPIService: VideosAPI {
    
    private let httpClient: HTTPClient
    private let baseURL: URL
    private let decoder: JSONDecoder

    init(httpClient: HTTPClient, baseURL: URL = NetworkConfig.baseURL, decoder: JSONDecoder = NetworkConfig.decoder) {
        self.httpClient = httpClient
        self.baseURL = baseURL
        self.decoder = decoder
    }
    
    func videoList() async throws -> [Video] {
        let request = URLRequest(url: baseURL)
        let (data, _) = try await httpClient.data(for: request)
        return try decoder.decode([Video].self, from: data)
    }

}
