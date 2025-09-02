//
//  CachedImage.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import SwiftUI
import UIKit

// Caché simple en memoria
final class SimpleImageCache {
    static let shared = SimpleImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    private init() { cache.totalCostLimit = 512 * 1024 * 1024 } // ~64MB aprox.

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }
    func set(_ image: UIImage, for url: URL) {
        let cost = image.pngData()?.count ?? 1
        cache.setObject(image, forKey: url as NSURL, cost: cost)
    }
}

// Vista con carga + caché
struct CachedAsyncImage: View {
    let url: URL

    @State private var uiImage: UIImage?

    init(url: URL) {
        self.url = url
    }

    var body: some View {
        Group {
            if let img = uiImage {
                Image(uiImage: img).resizable()
            } else {
                Color.gray.opacity(0.8)
            }
        }
        .task(id: url) { await load() }
    }

    @MainActor
    private func load() async {
        if let cached = SimpleImageCache.shared.image(for: url) {
            self.uiImage = cached
            return
        }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let img = UIImage(data: data) else { return }
            SimpleImageCache.shared.set(img, for: url)
            self.uiImage = img
        } catch {
            // opcional: manejar error/log
        }
    }
}
