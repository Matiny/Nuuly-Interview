//
//  MovieDetailViewController.swift
//  URBNFlicks
//
//  Created by URBN.
//

import Foundation
import UIKit
import SwiftUI

final class MovieDetailViewController: UIHostingController<MovieDetailView> {
    init(movie: MovieSummary, controller: MovieControlling = MovieController()) {
        let viewModel = MovieDetailViewModel(movie: movie, controller: controller)
        super.init(rootView: MovieDetailView(viewModel: viewModel))
        title = movie.title
    }

    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class MovieDetailViewModel: ObservableObject {
    let movie: MovieSummary

    @Published private(set) var detail: MovieDetailResponse?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let controller: MovieControlling
    private var hasLoaded = false

    init(movie: MovieSummary, controller: MovieControlling) {
        self.movie = movie
        self.controller = controller
    }

    func loadIfNeeded() {
        guard !hasLoaded else { return }
        hasLoaded = true
        isLoading = true
        errorMessage = nil

        controller.getMovieDetail(movieID: movie.id) { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            switch result {
            case .success(let detail):
                self.detail = detail
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }
}

struct MovieDetailView: View {
    @StateObject var viewModel: MovieDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                posterView
                Text(viewModel.movie.title)
                    .font(.title2.weight(.bold))

                if viewModel.isLoading {
                    ProgressView()
                }

                if let message = viewModel.errorMessage {
                    Text("Failed to load details: \(message)")
                        .foregroundStyle(.red)
                }

                if let detail = viewModel.detail {
                    Text(String(format: "Rating: %.1f / 10 (%d votes)", detail.vote_average, detail.vote_count))
                        .font(.headline)

                    Text("Actors")
                        .font(.headline)
                    Text(detail.credits.cast.prefix(8).map(\.name).joined(separator: ", "))
                        .foregroundStyle(.secondary)

                    Text("Description")
                        .font(.headline)
                    Text(detail.overview)
                }
            }
            .padding(16)
        }
        .onAppear {
            viewModel.loadIfNeeded()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var posterView: some View {
        if let path = viewModel.movie.poster_path, let url = URL(string: "https://image.tmdb.org/t/p/w500/\(path)") {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 220)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(2.0 / 3.0, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                case .failure:
                    Color.gray.opacity(0.2)
                        .frame(maxWidth: .infinity, minHeight: 220)
                        .overlay(Text("Poster Unavailable").foregroundStyle(.secondary))
                @unknown default:
                    EmptyView()
                }
            }
        }
    }
}
