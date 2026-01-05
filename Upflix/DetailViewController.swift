
import UIKit

class DetailViewController: UIViewController {

    private let item: MediaItem
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .boldSystemFont(ofSize: 24)
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let infoLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 16)
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let directorLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 16)
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private var actorsCollectionView: UICollectionView!

    init(item: MediaItem) {
        self.item = item
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavBar()
        setupScrollView()
        setupPoster()
        setupLabels()
        setupActorsCollection()
        loadData()
    }
    
    private func setupNavBar() {
        let favoriteIconName = CoreDataManager.shared.isFavorite(item.Title) ? "bookmark.fill" : "bookmark"
        let favoriteItem = UIBarButtonItem(image: UIImage(systemName: favoriteIconName),
                                           style: .plain,
                                           target: self,
                                           action: #selector(toggleFavorite))
        favoriteItem.tintColor = CoreDataManager.shared.isFavorite(item.Title) ? .systemYellow : .label
        navigationItem.rightBarButtonItem = favoriteItem
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }

    private func setupPoster() {
        contentView.addSubview(posterImageView)
        NSLayoutConstraint.activate([
            posterImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            posterImageView.heightAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.56)
        ])
    }

    private func setupLabels() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(infoLabel)
        contentView.addSubview(directorLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: posterImageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            infoLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            infoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            infoLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            directorLabel.topAnchor.constraint(equalTo: infoLabel.bottomAnchor, constant: 8),
            directorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            directorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
        ])
    }

    private func setupActorsCollection() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 80, height: 120)
        layout.minimumLineSpacing = 12

        actorsCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        actorsCollectionView.translatesAutoresizingMaskIntoConstraints = false
        actorsCollectionView.register(ActorCell.self, forCellWithReuseIdentifier: "ActorCell")
        actorsCollectionView.backgroundColor = .clear
        actorsCollectionView.dataSource = self

        contentView.addSubview(actorsCollectionView)
        NSLayoutConstraint.activate([
            actorsCollectionView.topAnchor.constraint(equalTo: directorLabel.bottomAnchor, constant: 16),
            actorsCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            actorsCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            actorsCollectionView.heightAnchor.constraint(equalToConstant: 120),
            actorsCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }

    private func loadData() {
        titleLabel.text = item.Title
        let typeText = item.mediaType == .movie ? "Movie" : "Series"
        var infoText = "\(typeText) • IMDb: \(item.imdbRating)"
        if item.mediaType == .movie {
            infoText += " • \(item.Runtime ?? "-")"
        } else {
            infoText += " • Sezon: \(item.totalSeasons ?? "-")"
        }
        infoLabel.text = infoText
        directorLabel.text = "Yönetmen: \(item.Director ?? "-")"

        if let url = URL(string: item.Poster) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data else { return }
                DispatchQueue.main.async {
                    self.posterImageView.image = UIImage(data: data)
                }
            }.resume()
        }
    }

    @objc private func toggleFavorite() {
        if CoreDataManager.shared.isFavorite(item.Title) {
            let favorites = CoreDataManager.shared.fetchFavorites()
            if let obj = favorites.first(where: {
                ($0.value(forKey: "title") as? String) == item.Title
            }) {
                CoreDataManager.shared.deleteFavorite(obj)
            }
            navigationItem.rightBarButtonItem?.image = UIImage(systemName: "bookmark")
            navigationItem.rightBarButtonItem?.tintColor = .label
        } else {
            CoreDataManager.shared.addFavorite(item)
            navigationItem.rightBarButtonItem?.image = UIImage(systemName: "bookmark.fill")
            navigationItem.rightBarButtonItem?.tintColor = .systemYellow
        }
    }

}

extension DetailViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return item.Actors?.split(separator: ",").count ?? 0
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let actors = item.Actors?.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } ?? []
        let actorName = actors[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ActorCell",
                                                      for: indexPath) as! ActorCell
        cell.configure(with: String(actorName))
        return cell
    }
}

class ActorCell: UICollectionViewCell {
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 40
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    private let nameLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 12)
        lbl.textAlignment = .center
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(imageView)
        contentView.addSubview(nameLabel)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),

            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with actorName: String) {
        nameLabel.text = actorName
        imageView.image = UIImage(systemName: "person.crop.circle")
    }
}
