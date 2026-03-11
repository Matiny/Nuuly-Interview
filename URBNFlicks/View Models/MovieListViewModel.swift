//
//  MovieListViewModel.swift
//  URBNFlicks
//
//  Created by URBN
//

import Foundation

final class MovieListViewModel {
    
    enum SortMethod: String, CaseIterable {
        case topRanked = "Top Ranked"
        case title = "Alphabetical by Title"
        case newest = "Release Year (Newest First)"
        case oldest = "Release Year (Oldest First)"
    }
    
    private let controller: MovieControlling
    private var baseMovies = [MovieSummary]()
    private(set) var currentSortMethod: SortMethod = .topRanked
    
    init(controller: MovieControlling = MovieController()) {
        self.controller = controller
    }
    
    var moviesUpdatedHandler: (([MovieSummary]) -> Void)?
    var errorHandler: ((String) -> Void)?

    func getTopMovies() {
        controller.getTopMovies { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let movies):
                self.baseMovies = movies
                self.publishSortedMovies()
            case .failure(let error):
                self.errorHandler?(error.localizedDescription)
            }
        }
    }
    
    func updateSortMethod(_ sortMethod: SortMethod) {
        currentSortMethod = sortMethod
        publishSortedMovies()
    }
    
    func movie(at index: Int) -> MovieSummary? {
        let movies = sortedMovies()
        guard movies.indices.contains(index) else { return nil }
        return movies[index]
    }
    
    private func publishSortedMovies() {
        moviesUpdatedHandler?(sortedMovies())
    }
    
    private func sortedMovies() -> [MovieSummary] {
        switch currentSortMethod {
        case .topRanked:
            return baseMovies
        case .title:
            return baseMovies.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .newest:
            return baseMovies.sorted { $0.release_date > $1.release_date }
        case .oldest:
            return baseMovies.sorted { $0.release_date < $1.release_date }
        }
    }
}
