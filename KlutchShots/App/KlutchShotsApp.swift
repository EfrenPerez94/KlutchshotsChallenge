//
//  KlutchShotsApp.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import SwiftUI

@main
struct KlutchShotsApp: App {
    let http = URLSessionHTTPClient()
    var body: some Scene {
        WindowGroup {
            VideoListView(viewModel: .init(service: VideosAPIService(httpClient: http)))
        }
    }
}
