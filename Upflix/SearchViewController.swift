
import UIKit

class SearchViewController: UIViewController, UITextFieldDelegate {

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    convenience init() {
        self.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private let searchField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Ara..."
        tf.borderStyle = .roundedRect
        tf.returnKeyType = .search
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let categoryControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Başlık", "Yönetmen", "Oyuncu"])
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let tableView: UITableView = {
        let tv = UITableView()
        tv.register(SearchResultCell.self,
                    forCellReuseIdentifier: SearchResultCell.identifier)
        tv.tableFooterView = UIView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private var results: [MediaItem] = [] {
        didSet {
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Ara"
        view.backgroundColor = .systemBackground

        setupViews()
        setupConstraints()
        setupActions()
        setupKeyboardDismiss()

        if let text = searchField.text, !text.isEmpty {
            performSearch()
        }
        
        tableView.rowHeight = 80
        tableView.estimatedRowHeight = 80
    }

    private func setupViews() {
        view.addSubview(searchField)
        view.addSubview(categoryControl)
        view.addSubview(tableView)

        searchField.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
    }

    private func setupConstraints() {
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            searchField.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            searchField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchField.heightAnchor.constraint(equalToConstant: 40),

            categoryControl.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 12),
            categoryControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoryControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            tableView.topAnchor.constraint(equalTo: categoryControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupActions() {
        categoryControl.addTarget(self,
                                  action: #selector(categoryChanged),
                                  for: .valueChanged)
    }

    private func setupKeyboardDismiss() {
        let tap = UITapGestureRecognizer(target: self,
                                         action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func categoryChanged() {
        if let text = searchField.text,
           !text.trimmingCharacters(in: .whitespaces).isEmpty {
            performSearch()
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        performSearch()
        textField.resignFirstResponder()
        return true
    }

    private func performSearch() {
        guard let raw = searchField.text?
                .trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else { return }

        dismissKeyboard()

        let category: MediaSearchCategory = {
            switch categoryControl.selectedSegmentIndex {
            case 1: return .director
            case 2: return .actor
            default: return .title
            }
        }()

        NetworkManager.shared.searchMedia(query: raw,
                                          category: category) { [weak self] result in
            switch result {
            case .success(let items):
                self?.results = items
            case .failure(let error):
                print("Search error:", error)
            }
        }
    }
}

extension SearchViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return results.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = results[indexPath.row]
        let cell = tableView.dequeueReusableCell(
            withIdentifier: SearchResultCell.identifier,
            for: indexPath) as! SearchResultCell
        cell.configure(with: item)
        return cell
    }

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {
        let selected = results[indexPath.row]
        let detailVC = DetailViewController(item: selected)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

class SearchResultCell: UITableViewCell {
    static let identifier = "SearchResultCell"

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
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let detailLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        lbl.numberOfLines = 2
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {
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
        super.init(coder: coder)
    }

    func configure(with item: MediaItem) {
        titleLabel.text = item.Title
        detailLabel.text = "\(item.Year) | \(item.Genre) | \(item.Director ?? "-")"
        posterImageView.image = nil

        if let url = URL(string: item.Poster) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data else { return }
                DispatchQueue.main.async {
                    self.posterImageView.image = UIImage(data: data)
                }
            }.resume()
        }
    }
}
