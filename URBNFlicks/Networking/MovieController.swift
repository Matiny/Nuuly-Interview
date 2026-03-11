//
//  MovieController.swift
//  URBNFlicks
//
//  Created by URBN
//

import Foundation

protocol MovieControlling {
    func getTopMovies(completion: @escaping (Result<[MovieSummary], Error>) -> Void)
    func getMovieDetail(movieID: Int, completion: @escaping (Result<MovieDetailResponse, Error>) -> Void)
}

struct MovieController: MovieControlling {
    
    enum RequestError: String, Error {
        case missingResponse = "No Response Data"
        case malformedURL = "Malformed URL"
    }
    
    let apiKey: String
    let session: URLSession
    
    init(apiKey: String = APIKeys.tmdb, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }
    
    func getTopMovies(completion: @escaping (Result<[MovieSummary], Error>) -> Void) {
        guard let url = URL(string: "https://api.themoviedb.org/3/discover/movie?&language=en-US&sort_by=vote_average.desc&vote_count.gte=200&without_genres=99,10755&page=1&api_key=\(apiKey)") else {
            completion(.failure(RequestError.malformedURL))
            return
        }

        load(url: url, completion: { (result: Result<MovieList, Error>) in
            let mappedResult = result.map(\.results)
            completion(mappedResult)
        })
    }

    func getMovieDetail(movieID: Int, completion: @escaping (Result<MovieDetailResponse, Error>) -> Void) {
        guard let url = URL(string: "https://api.themoviedb.org/3/movie/\(movieID)?language=en-US&append_to_response=credits&api_key=\(apiKey)") else {
            completion(.failure(RequestError.malformedURL))
            return
        }

        load(url: url, completion: completion)
    }

    private func load<T: Decodable>(url: URL, completion: @escaping (Result<T, Error>) -> Void) {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = session.dataTask(with: request) { data, _, error in
            let result: Result<T, Error>
            if let error = error {
                result = .failure(error)
            } else if let data = data {
                do {
                    result = .success(try JSONDecoder().decode(T.self, from: data))
                } catch {
                    result = .failure(error)
                }
            } else {
                result = .failure(RequestError.missingResponse)
            }

            DispatchQueue.main.async {
                completion(result)
            }
        }

        task.resume()
    }
}
