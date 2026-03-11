//
//  URBNFlicksTests.swift
//  URBNFlicksTests
//
//  Created by Ray Migneco on 1/7/22.
//

import XCTest
@testable import URBNFlicks

final class URBNFlicksTests: XCTestCase {

    func testTask1_CellShowsReleaseYearOnly() {
        let movie = makeMovie(releaseDate: "2021-11-05")
        let cell = MovieTableViewCell(style: .default, reuseIdentifier: "id")

        cell.configure(with: movie)

        XCTAssertEqual(cell.releaseYearLabel.text, "Released: 2021")
        XCTAssertEqual(cell.titleLabel.text, movie.title)
        XCTAssertEqual(cell.ratingLabel.text, "Rating: 8.5 / 10")
    }

    func testTask2_CellReuseClearsPosterImage() {
        let cell = MovieTableViewCell(style: .default, reuseIdentifier: "id")
        cell.posterView.image = UIImage()

        cell.prepareForReuse()

        XCTAssertNil(cell.posterView.image)
    }

    func testTask3_ViewModelPublishesErrorWhenFetchFails() {
        let controller = MockMovieController()
        controller.topMoviesResult = .failure(MovieController.RequestError.missingResponse)
        let viewModel = MovieListViewModel(controller: controller)
        let errorExpectation = expectation(description: "error handler called")

        viewModel.errorHandler = { message in
            XCTAssertFalse(message.isEmpty)
            errorExpectation.fulfill()
        }

        viewModel.getTopMovies()

        wait(for: [errorExpectation], timeout: 1.0)
    }

    func testTask4_ViewModelSortsByTitleNewestAndOldest() {
        let controller = MockMovieController()
        controller.topMoviesResult = .success([
            makeMovie(title: "Zulu", releaseDate: "2020-01-01"),
            makeMovie(title: "Alpha", releaseDate: "2024-01-01"),
            makeMovie(title: "Beta", releaseDate: "1999-01-01")
        ])
        let viewModel = MovieListViewModel(controller: controller)
        let loadExpectation = expectation(description: "initial load")
        viewModel.moviesUpdatedHandler = { _ in loadExpectation.fulfill() }
        viewModel.getTopMovies()
        wait(for: [loadExpectation], timeout: 1.0)

        viewModel.updateSortMethod(.title)
        XCTAssertEqual(viewModel.movie(at: 0)?.title, "Alpha")

        viewModel.updateSortMethod(.newest)
        XCTAssertEqual(viewModel.movie(at: 0)?.release_date, "2024-01-01")

        viewModel.updateSortMethod(.oldest)
        XCTAssertEqual(viewModel.movie(at: 0)?.release_date, "1999-01-01")
    }

    func testTask5_DetailEndpointAndDecoding() {
        let sessionConfig = URLSessionConfiguration.ephemeral
        sessionConfig.protocolClasses = [URLProtocolMock.self]
        let session = URLSession(configuration: sessionConfig)
        let controller = MovieController(apiKey: "abc123", session: session)
        let expectation = expectation(description: "detail response")

        URLProtocolMock.requestHandler = { request in
            XCTAssertTrue(request.url?.absoluteString.contains("/movie/42?") == true)
            XCTAssertTrue(request.url?.absoluteString.contains("append_to_response=credits") == true)

            let data = """
            {
              "id": 42,
              "title": "The Movie",
              "overview": "Plot details",
              "poster_path": "/poster.jpg",
              "release_date": "2024-05-10",
              "vote_average": 9.0,
              "vote_count": 1000,
              "credits": { "cast": [ { "name": "Actor One" }, { "name": "Actor Two" } ] }
            }
            """.data(using: .utf8)!

            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }

        controller.getMovieDetail(movieID: 42) { result in
            switch result {
            case .success(let detail):
                XCTAssertEqual(detail.id, 42)
                XCTAssertEqual(detail.credits.cast.first?.name, "Actor One")
            case .failure(let error):
                XCTFail("Expected success but got \(error)")
            }
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }
}

private final class MockMovieController: MovieControlling {
    var topMoviesResult: Result<[MovieSummary], Error> = .success([])
    var detailResult: Result<MovieDetailResponse, Error> = .failure(MovieController.RequestError.missingResponse)

    func getTopMovies(completion: @escaping (Result<[MovieSummary], Error>) -> Void) {
        completion(topMoviesResult)
    }

    func getMovieDetail(movieID: Int, completion: @escaping (Result<MovieDetailResponse, Error>) -> Void) {
        completion(detailResult)
    }
}

private func makeMovie(title: String = "Sample", releaseDate: String = "2020-01-01") -> MovieSummary {
    MovieSummary(
        adult: false,
        backdrop_path: nil,
        genre_ids: [],
        id: 1,
        original_language: "en",
        original_title: title,
        overview: "Overview",
        popularity: 1.0,
        poster_path: nil,
        release_date: releaseDate,
        title: title,
        video: false,
        vote_average: 8.5,
        vote_count: 100
    )
}

private final class URLProtocolMock: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = URLProtocolMock.requestHandler else {
            fatalError("requestHandler is not set")
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
