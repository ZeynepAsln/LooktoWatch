import UIKit

class SeriesViewController: UIViewController {

    private var allItems: [MediaItem] = []
    private var items: [MediaItem] = [] {
        didSet {
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        }
    }

    private var isFiltering: Bool = false

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 32, height: 140)
        layout.minimumLineSpacing = 16
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.register(MediaCardCell.self, forCellWithReuseIdentifier: "MediaCardCell")
        return cv
    }()

    private var currentPage = 1
    private var isLoading = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Diziler"
        view.backgroundColor = .systemBackground
        setupNavBar()
        setupCollectionView()
        loadItems()
    }

    private func setupNavBar() {
        let searchItem = UIBarButtonItem(
            image: UIImage(systemName: "magnifyingglass"),
            style: .plain,
            target: self,
            action: #selector(openSearch)
        )
        let filterItem = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
            style: .plain,
            target: self,
            action: #selector(openFilter)
        )
        navigationItem.rightBarButtonItems = [filterItem, searchItem]
    }

    private func setupCollectionView() {
        view.addSubview(collectionView)
        collectionView.dataSource = self
        collectionView.delegate = self
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func loadItems() {
        guard !isLoading else { return }
        isLoading = true

        NetworkManager.shared.fetchMedia(of: .series, page: currentPage) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false

            switch result {
            case .success(let newItems):
                if self.currentPage == 1 {
                    self.allItems = newItems
                } else {
                    self.allItems.append(contentsOf: newItems)
                }
                
                if !self.isFiltering {
                    self.items = self.allItems
                }

            case .failure(let error):
                print("Series fetch error:", error)
            }
        }
    }

    @objc private func openSearch() {
        let vc = SearchViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func openFilter() {
        let vc = FilterViewController()
        vc.applyFilter = { [weak self] selectedGenres, ratingRange in
            guard let self = self else { return }

            let isCleared = selectedGenres.isEmpty &&
                ratingRange.lowerBound == 1.0 &&
                ratingRange.upperBound == 10.0

            if isCleared {
                self.isFiltering = false
                self.items = self.allItems
            } else {
                self.isFiltering = true
                self.items = self.allItems.filter { item in
                  
                    let genresInItem = item.Genre
                        .split(separator: ",")
                        .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
                    let matchesGenre = selectedGenres.isEmpty ||
                        selectedGenres.contains { sel in
                            genresInItem.contains(sel.lowercased())
                        }

                    let rawRating = item.imdbRating
                    let ratingValue = Double(rawRating) ?? 0.0
                    let matchesRating = rawRating == "N/A" ||
                        (ratingValue >= ratingRange.lowerBound &&
                         ratingValue <= ratingRange.upperBound)

                    return matchesGenre && matchesRating
                }
            }

            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension SeriesViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let item = items[indexPath.item]
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MediaCardCell",
            for: indexPath
        ) as! MediaCardCell
        cell.configure(with: item)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        willDisplay cell: UICollectionViewCell,
                        forItemAt indexPath: IndexPath) {
        if !isFiltering && indexPath.item == items.count - 1 {
            currentPage += 1
            loadItems()
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        let detailVC = DetailViewController(item: items[indexPath.item])
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
