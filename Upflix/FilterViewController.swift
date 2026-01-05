
import UIKit

class FilterViewController: UIViewController {
    var applyFilter: ((_ genres: [String], _ ratingRange: ClosedRange<Double>) -> Void)?

    private let genres = [
      "Action", "Adventure", "Animation", "Biography",
      "Comedy", "Crime", "Drama", "Family",
      "Fantasy", "History", "Horror", "Music",
      "Mystery", "Romance", "Sci-Fi", "Sport",
      "Thriller", "War", "Western"
    ]

    private var selectedGenres = Set<String>()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let width = (view.bounds.width - 48) / 2
        layout.itemSize = CGSize(width: width, height: 40)
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.register(GenreCell.self, forCellWithReuseIdentifier: "GenreCell")
        cv.allowsMultipleSelection = true
        cv.backgroundColor = .systemBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    private let minLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Min: 1.0"
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    private let minStepper: UIStepper = {
        let step = UIStepper()
        step.minimumValue = 1.0
        step.maximumValue = 10.0
        step.stepValue = 0.1
        step.value = 1.0
        step.translatesAutoresizingMaskIntoConstraints = false
        return step
    }()
    private let maxLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Max: 10.0"
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    private let maxStepper: UIStepper = {
        let step = UIStepper()
        step.minimumValue = 1.0
        step.maximumValue = 10.0
        step.stepValue = 0.1
        step.value = 10.0
        step.translatesAutoresizingMaskIntoConstraints = false
        return step
    }()
    private let filterButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Filtrele", for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Filtrele"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Temizle",
            style: .plain,
            target: self,
            action: #selector(clearFilters)
        )
        view.backgroundColor = .systemBackground
        setupViews()
        setupActions()
    }

    private func setupViews() {
        view.addSubview(collectionView)
        view.addSubview(minLabel)
        view.addSubview(minStepper)
        view.addSubview(maxLabel)
        view.addSubview(maxStepper)
        view.addSubview(filterButton)

        collectionView.dataSource = self
        collectionView.delegate = self

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.heightAnchor.constraint(equalToConstant: 200),

            minLabel.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: 16),
            minLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            minStepper.centerYAnchor.constraint(equalTo: minLabel.centerYAnchor),
            minStepper.leadingAnchor.constraint(equalTo: minLabel.trailingAnchor, constant: 16),

            maxLabel.topAnchor.constraint(equalTo: minLabel.bottomAnchor, constant: 16),
            maxLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            maxStepper.centerYAnchor.constraint(equalTo: maxLabel.centerYAnchor),
            maxStepper.leadingAnchor.constraint(equalTo: maxLabel.trailingAnchor, constant: 16),

            filterButton.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -24),
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.heightAnchor.constraint(equalToConstant: 44),
            filterButton.widthAnchor.constraint(equalToConstant: 140)
        ])
    }

    private func setupActions() {
        minStepper.addTarget(self, action: #selector(minStepperChanged), for: .valueChanged)
        maxStepper.addTarget(self, action: #selector(maxStepperChanged), for: .valueChanged)
        filterButton.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
    }

    @objc private func minStepperChanged() {
        let value = Double(round(minStepper.value * 10) / 10)
        minLabel.text = "Min: \(value)"
        if value > maxStepper.value {
            maxStepper.value = value
            maxLabel.text = "Max: \(value)"
        }
    }

    @objc private func maxStepperChanged() {
        let value = Double(round(maxStepper.value * 10) / 10)
        maxLabel.text = "Max: \(value)"
        if value < minStepper.value {
            minStepper.value = value
            minLabel.text = "Min: \(value)"
        }
    }

    @objc private func filterButtonTapped() {
        let genresArray = Array(selectedGenres)
        let range = minStepper.value...maxStepper.value
        applyFilter?(genresArray, range)
        navigationController?.popViewController(animated: true)
    }

    @objc private func clearFilters() {
        // Tür seçimini sıfırla
        selectedGenres.removeAll()
        collectionView.reloadData()

        minStepper.value = 1.0
        maxStepper.value = 10.0
        minLabel.text = "Min: 1.0"
        maxLabel.text = "Max: 10.0"

        applyFilter?([], 1.0...10.0)
        navigationController?.popViewController(animated: true)
    }
}

extension FilterViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return genres.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "GenreCell",
            for: indexPath
        ) as! GenreCell
        let genre = genres[indexPath.item]
        let isSelected = selectedGenres.contains(genre)
        cell.configure(with: genre, selected: isSelected)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        let genre = genres[indexPath.item]
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
        collectionView.reloadItems(at: [indexPath])
    }
}

class GenreCell: UICollectionViewCell {
    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont.systemFont(ofSize: 14)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(titleLabel)
        contentView.layer.cornerRadius = 8
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.secondaryLabel.cgColor

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    func configure(with genre: String, selected: Bool) {
        titleLabel.text = genre
        if selected {
            contentView.backgroundColor = .systemBlue.withAlphaComponent(0.2)
            contentView.layer.borderColor = UIColor.systemBlue.cgColor
        } else {
            contentView.backgroundColor = .systemBackground
            contentView.layer.borderColor = UIColor.secondaryLabel.cgColor
        }
    }
}
