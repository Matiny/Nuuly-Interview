//
//  ViewController.swift
//  URBNFlicks
//
//  Created by URBN
//

import UIKit

class MovieListViewController: UIViewController {
    
    let viewModel: MovieListViewModel
    
    let tableView = UITableView()
    
    var movies = [MovieSummary]()
    
    required init(viewModel: MovieListViewModel) {
        self.viewModel = viewModel
        
        super.init(nibName: nil, bundle: nil)
        
        setupNavigation()
        setupTableView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        viewModel.moviesUpdatedHandler = { [weak self] movies in
            guard let self else { return }
            self.movies = movies
            self.tableView.reloadData()
        }
        
        viewModel.errorHandler = { [weak self] message in
            self?.presentError(message: message)
        }
        
        viewModel.getTopMovies()
    }
    
    func setupNavigation() {
        title = "Top Ranked Movies"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Sort", style: .plain, target: self, action: #selector(sortTapped))
    }
    
    func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        tableView.register(MovieTableViewCell.self, forCellReuseIdentifier: "top movie cell")
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 160
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    func presentError(message: String) {
        let controller = UIAlertController(title: "Could Not Load Movies", message: message, preferredStyle: .alert)
        controller.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.getTopMovies()
        })
        controller.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(controller, animated: true)
    }
}

// MARK: - Sort Actions
extension MovieListViewController {
    
    @objc func sortTapped() {
        let controller = UIAlertController(title: "Sort Options", message: "Choose your sorting preference", preferredStyle: .actionSheet)
        controller.addAction(sortAction(for: .topRanked))
        controller.addAction(sortAction(for: .title))
        controller.addAction(sortAction(for: .newest))
        controller.addAction(sortAction(for: .oldest))
        controller.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        controller.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItem
        
        present(controller, animated: true)
    }
    
    private func sortAction(for method: MovieListViewModel.SortMethod) -> UIAlertAction {
        let isCurrent = viewModel.currentSortMethod == method
        let label = isCurrent ? "\(method.rawValue) \u{2713}" : method.rawValue
        return UIAlertAction(title: label, style: .default) { [weak self] _ in
            self?.viewModel.updateSortMethod(method)
        }
    }
}


// MARK: - Table View DataSource
extension MovieListViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "top movie cell", for: indexPath) as? MovieTableViewCell else {
            return UITableViewCell()
        }
        
        let currentMovie = movies[indexPath.row]
        cell.configure(with: currentMovie)
        
        return cell
    }
}

// MARK: - Table View Delegate
extension MovieListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let selectedMovie = viewModel.movie(at: indexPath.row) else { return }
        let controller = MovieDetailViewController(movie: selectedMovie)
        navigationController?.pushViewController(controller, animated: true)
    }
}
