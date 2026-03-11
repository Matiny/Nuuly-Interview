import Foundation

struct MovieList: Decodable {
    let page: Int
    let results: [MovieSummary]
    let total_pages: Int
    let total_results: Int
}

struct MovieSummary: Decodable {
    let adult: Bool
    let backdrop_path: String?
    let genre_ids: [Int]
    let id: Int
    let original_language: String
    let original_title: String
    let overview: String
    let popularity: Double
    let poster_path: String?
    let release_date: String
    let title: String
    let video: Bool
    let vote_average: Double
    let vote_count: Int
}

extension MovieSummary {
    var releaseYearText: String {
        String(release_date.prefix(4))
    }
}

struct MovieDetailResponse: Decodable {
    let id: Int
    let title: String
    let overview: String
    let poster_path: String?
    let release_date: String
    let vote_average: Double
    let vote_count: Int
    let credits: MovieCredits
}

struct MovieCredits: Decodable {
    let cast: [MovieCastMember]
}

struct MovieCastMember: Decodable {
    let name: String
}
