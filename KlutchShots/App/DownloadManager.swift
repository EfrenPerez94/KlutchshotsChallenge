//
//  DownloadManager.swift
//  KlutchShots
//
//  Created by Efrén Pérez Bernabe on 31/08/25.
//

import Foundation
import Combine

final class DownloadManager: NSObject, ObservableObject {
    static let shared = DownloadManager()

    struct DownloadState {
        var progress: Double
        var fileURL: URL?
        var error: Error?
    }

    private lazy var session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.allowsExpensiveNetworkAccess = true
        cfg.allowsConstrainedNetworkAccess = true
        return URLSession(configuration: cfg, delegate: self, delegateQueue: nil)
    }()

    private var progressSubjects: [URL: CurrentValueSubject<Double, Never>] = [:]
    private var completionSubjects: [URL: PassthroughSubject<Result<URL, Error>, Never>] = [:]
    private var tasks: [URL: URLSessionDownloadTask] = [:]

    func progressPublisher(for url: URL) -> AnyPublisher<Double, Never> {
        if let s = progressSubjects[url] { return s.eraseToAnyPublisher() }
        let s = CurrentValueSubject<Double, Never>(0)
        progressSubjects[url] = s
        return s.eraseToAnyPublisher()
    }

    func completionPublisher(for url: URL) -> AnyPublisher<Result<URL, Error>, Never> {
        if let s = completionSubjects[url] { return s.eraseToAnyPublisher() }
        let s = PassthroughSubject<Result<URL, Error>, Never>()
        completionSubjects[url] = s
        return s.eraseToAnyPublisher()
    }
    
    func destinationURL(for remoteURL: URL) -> URL {
        let fm = FileManager.default
        let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileName = remoteURL.lastPathComponent.isEmpty ? UUID().uuidString : remoteURL.lastPathComponent
        return docs.appendingPathComponent(fileName)
    }
    
    func localFileURL(for remoteURL: URL) -> URL? {
        let dst = destinationURL(for: remoteURL)
        return FileManager.default.fileExists(atPath: dst.path) ? dst : nil
    }

    func isDownloaded(_ remoteURL: URL) -> Bool {
        localFileURL(for: remoteURL) != nil
    }

    func start(url: URL) {
        if let local = localFileURL(for: url) {
            // Asegura que existan subjects, publica progreso=1 y success
            let _ = progressSubjects[url] ?? { let s = CurrentValueSubject<Double, Never>(0); progressSubjects[url] = s; return s }()
            let _ = completionSubjects[url] ?? { let s = PassthroughSubject<Result<URL, Error>, Never>(); completionSubjects[url] = s; return s }()

            progressSubjects[url]?.send(1.0)
            completionSubjects[url]?.send(.success(local))
            progressSubjects[url]?.send(completion: .finished)
            completionSubjects[url]?.send(completion: .finished)
            return
        }

        guard tasks[url] == nil else { return } // already downloading
        let task = session.downloadTask(with: url)
        tasks[url] = task
        progressSubjects[url, default: .init(0)].send(0)
        task.resume()
    }

    func cancel(url: URL) {
        tasks[url]?.cancel()
        tasks[url] = nil
        progressSubjects[url]?.send(completion: .finished)
        completionSubjects[url]?.send(.failure(URLError(.cancelled)))
    }
}

extension DownloadManager: URLSessionDownloadDelegate {
    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        guard let url = downloadTask.originalRequest?.url else { return }
        let expected = max(totalBytesExpectedToWrite, 1)
        let progress = Double(totalBytesWritten) / Double(expected)
        progressSubjects[url]?.send(progress)
    }

    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        guard let srcURL = downloadTask.originalRequest?.url else { return }
        let fm = FileManager.default
        let dst = destinationURL(for: srcURL)   // <- usa el helper

        try? fm.removeItem(at: dst)
        do {
            try fm.moveItem(at: location, to: dst)
            completionSubjects[srcURL]?.send(.success(dst))
        } catch {
            completionSubjects[srcURL]?.send(.failure(error))
        }
        tasks[srcURL] = nil
        progressSubjects[srcURL]?.send(1)
        progressSubjects[srcURL]?.send(completion: .finished)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let url = task.originalRequest?.url else { return }
        if let error { completionSubjects[url]?.send(.failure(error)) }
        tasks[url] = nil
        progressSubjects[url]?.send(completion: .finished)
        completionSubjects[url]?.send(completion: .finished)
    }
}
