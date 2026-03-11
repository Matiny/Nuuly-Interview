//
//  MovieTableViewCell.swift
//  URBNFlicks
//
//  Created by URBN
//

import Foundation
import UIKit

final class MoviePosterLoader {
    static let shared = MoviePosterLoader()
    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        let nsURL = url as NSURL
        if let cachedImage = cache.object(forKey: nsURL) {
            completion(cachedImage)
            return
        }

        session.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, let data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.cache.setObject(image, forKey: nsURL)
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }
}

class MovieTableViewCell: UITableViewCell {
    
    let posterView = UIImageView()
    let titleLabel = UILabel()
    let releaseYearLabel = UILabel()
    let ratingLabel = UILabel()
    
    let padding = 14.0
    private var currentPosterURL: URL?
        
    required override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupContentView()
    }
    
    func configure(with detail: MovieSummary) {
        posterView.image = nil
        if let posterPath = detail.poster_path, let imageURL = URL(string: "https://image.tmdb.org/t/p/w500/\(posterPath)") {
            currentPosterURL = imageURL
            MoviePosterLoader.shared.loadImage(from: imageURL) { [weak self] image in
                guard let self, self.currentPosterURL == imageURL else { return }
                self.posterView.image = image
            }
        } else {
            currentPosterURL = nil
        }

        titleLabel.text = detail.title
        releaseYearLabel.text = "Released: \(detail.releaseYearText)"
        ratingLabel.text = String(format: "Rating: %.1f / 10", detail.vote_average)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        currentPosterURL = nil
        posterView.image = nil
    }
    
    func setupContentView() {
        selectionStyle = .none
        
        posterView.translatesAutoresizingMaskIntoConstraints = false
        posterView.contentMode = .scaleAspectFill
        posterView.clipsToBounds = true
        posterView.layer.cornerRadius = 8
        
        titleLabel.numberOfLines = 2
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        ratingLabel.numberOfLines = 1
        ratingLabel.font = .preferredFont(forTextStyle: .subheadline)
        releaseYearLabel.numberOfLines = 1
        releaseYearLabel.font = .preferredFont(forTextStyle: .footnote)
        releaseYearLabel.textColor = .secondaryLabel

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .vertical)

        let labelStack = UIStackView(arrangedSubviews: [titleLabel, ratingLabel, spacer, releaseYearLabel])
        labelStack.axis = .vertical
        labelStack.spacing = 6

        let fullStack = UIStackView(arrangedSubviews: [posterView, labelStack])
        fullStack.axis = .horizontal
        fullStack.spacing = 12
        fullStack.alignment = .fill
        
        fullStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(fullStack)
        
        NSLayoutConstraint.activate([
            fullStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            fullStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            fullStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: padding),
            fullStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -padding),
            
            posterView.widthAnchor.constraint(equalToConstant: 92),
            posterView.heightAnchor.constraint(equalTo: posterView.widthAnchor, multiplier: 1.5)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
