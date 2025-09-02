//
//  NetworkTests.swift
//  KlutchShotsTests
//
//  Created by Efrén Pérez Bernabe on 02/09/25.
//

import XCTest
@testable import KlutchShots

// MARK: - Mocks
private struct MockHTTPClient: HTTPClient {
    var simulateError: Bool = false
    let stubData: Data
    let statusCode: Int
    
    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
        return (stubData, response)
    }
}

final class NetworkTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    func testVideosAPIService() async throws {
        let json = """
        [
          {
            "id":"1",
            "title":"Clip A",
            "thumbnailUrl":"https://example.com/a.jpg",
            "duration":"01:00",
            "uploadTime":"2025-08-31",
            "views":"100",
            "author":"Creator",
            "videoUrl":"https://example.com/a.mp4",
            "description":"Test",
            "subscriber":"1k",
            "isLive":false
          }
        ]
        """.data(using: .utf8)!

        let http = MockHTTPClient(stubData: json, statusCode: 200)
        let service = VideosAPIService(
            httpClient: http,
            baseURL: URL(string: "https://example.org/videos.json")!
        )

        let list = try await service.videoList()

        XCTAssertEqual(list.count, 1)
        XCTAssertEqual(list.first?.id, "1")
        XCTAssertEqual(list.first?.thumbnailUrl.absoluteString, "https://example.com/a.jpg")
        XCTAssertEqual(list.first?.videoUrl.absoluteString, "https://example.com/a.mp4")
        XCTAssertEqual(list.first?.isLive, false)
    }
    
    func testDownloadManager() throws {
        let manager = DownloadManager()
        let remote = URL(string: "https://example.mp4")!

        let dst = manager.destinationURL(for: remote)
        try? FileManager.default.removeItem(at: dst)

        XCTAssertNil(manager.localFileURL(for: remote))
        XCTAssertFalse(manager.isDownloaded(remote))

        let created = FileManager.default.createFile(atPath: dst.path, contents: Data(), attributes: nil)
        XCTAssertTrue(created, "No se pudo crear archivo de prueba en Documents")


        try? FileManager.default.removeItem(at: dst)
    }
}
