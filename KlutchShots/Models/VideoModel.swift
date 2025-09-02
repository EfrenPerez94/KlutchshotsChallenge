//
//  VideoModel.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import Foundation

struct Video: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let thumbnailUrl: URL
    let duration: String
    let uploadTime: String
    let views: String
    let author: String
    let videoUrl: URL
    let description: String
    let subscriber: String
    let isLive: Bool
    var safeUrl: URL? {
        var comps = URLComponents(string: videoUrl.absoluteString) ?? URLComponents()
        if comps.scheme == "http" { comps.scheme = "https" }
        if comps.host == "commondatastorage.googleapis.com" { comps.host = "storage.googleapis.com" }
        let new = comps.url ?? videoUrl
        return new
    }
    
}
