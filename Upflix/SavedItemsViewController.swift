
import UIKit
import CoreData

class SavedItemsViewController: UIViewController {

    private let tableView: UITableView = {
        let tv = UITableView()
        tv.register(SavedItemCell.self, forCellReuseIdentifier: SavedItemCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private var savedItems: [NSManagedObject] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Kaydedilenler"
        view.backgroundColor = .systemBackground
        setupTableView()
        fetchSavedItems()
    }

    private func setupTableView() {
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func fetchSavedItems() {
        savedItems = CoreDataManager.shared.fetchFavorites()
        tableView.reloadData()
    }
}

extension SavedItemsViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return savedItems.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let object = savedItems[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: SavedItemCell.identifier,
                                                 for: indexPath) as! SavedItemCell
        cell.configure(with: object)
        return cell
    }

    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let object = savedItems[indexPath.row]
            CoreDataManager.shared.deleteFavorite(object)
            savedItems.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        }
    }

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {
        let object = savedItems[indexPath.row]
        let title = object.value(forKey: "title") as? String ?? ""
        let year = object.value(forKey: "year") as? String ?? ""
        let genre = object.value(forKey: "genre") as? String ?? ""
        let poster = object.value(forKey: "poster") as? String ?? ""
        let rating = object.value(forKey: "imdbRating") as? String ?? ""
        let runtime = object.value(forKey: "runtime") as? String
        let seasons = object.value(forKey: "totalSeasons") as? String
        let director = object.value(forKey: "director") as? String
        let actors = object.value(forKey: "actors") as? String
        let type = object.value(forKey: "type") as? String ?? ""
        let mediaItem = MediaItem(Title: title,
                                  Year: year,
                                  Genre: genre,
                                  Poster: poster,
                                  imdbRating: rating,
                                  Runtime: runtime,
                                  totalSeasons: seasons,
                                  Director: director,
                                  Actors: actors,
                                  Type: type)
        let detailVC = DetailViewController(item: mediaItem)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

class SavedItemCell: UITableViewCell {
    static let identifier = "SavedItemCell"

    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.boldSystemFont(ofSize: 16)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let detailLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(posterImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(detailLabel)

        NSLayoutConstraint.activate([
            posterImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            posterImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            posterImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            posterImageView.widthAnchor.constraint(equalToConstant: 60),

            titleLabel.leadingAnchor.constraint(equalTo: posterImageView.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: posterImageView.topAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            detailLabel.leadingAnchor.constraint(equalTo: posterImageView.trailingAnchor, constant: 12),
            detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            detailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with object: NSManagedObject) {
        titleLabel.text = object.value(forKey: "title") as? String
        let year = object.value(forKey: "year") as? String ?? ""
        let director = object.value(forKey: "director") as? String ?? ""
        detailLabel.text = "\(year) | \(director)"
        if let posterURL = object.value(forKey: "poster") as? String,
           let url = URL(string: posterURL) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data else { return }
                DispatchQueue.main.async {
                    self.posterImageView.image = UIImage(data: data)
                }
            }.resume()
        }
    }
}
