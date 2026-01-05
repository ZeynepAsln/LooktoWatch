import Foundation

enum MediaType {
    case movie
    case series
}

enum MediaSearchCategory {
    case title
    case director
    case actor
}

struct SearchResultItem: Codable {
    let Title: String
    let Year: String
    let imdbID: String
    let `Type`: String
    let Poster: String
}

struct SearchResponse: Codable {
    let Search: [SearchResultItem]?
    let totalResults: String?
    let Response: String
}

class NetworkManager {
    static let shared = NetworkManager()
    private let movieAPIKey = "2bc325f3"
    private let seriesAPIKey = "314cf255"
    private let baseURL = "https://www.omdbapi.com/"
    
    private let appendQueue = DispatchQueue(label: "com.upflix.network.append")

    private init() {}

    func fetchMedia(of type: MediaType,
                    page: Int,
                    completion: @escaping (Result<[MediaItem], Error>) -> Void) {
        let apiKey = (type == .movie) ? movieAPIKey : seriesAPIKey
        let typeString = (type == .movie) ? "movie" : "series"
        var comps = URLComponents(string: baseURL)!
        comps.queryItems = [
            URLQueryItem(name: "apikey", value: apiKey),
            URLQueryItem(name: "s", value: typeString),
            URLQueryItem(name: "type", value: typeString),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        guard let url = comps.url else {
            completion(.success([]))
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard
                let data = data,
                let resp = try? JSONDecoder().decode(SearchResponse.self, from: data),
                let results = resp.Search
            else {
                completion(.success([]))
                return
            }

            var items: [MediaItem] = []
            let detailGroup = DispatchGroup()

            for r in results {
                detailGroup.enter()
                var detailComps = URLComponents(string: self.baseURL)!
                detailComps.queryItems = [
                    URLQueryItem(name: "apikey", value: apiKey),
                    URLQueryItem(name: "i", value: r.imdbID),
                    URLQueryItem(name: "plot", value: "short")
                ]
                guard let detailURL = detailComps.url else {
                    detailGroup.leave()
                    continue
                }
                URLSession.shared.dataTask(with: detailURL) { dData, _, _ in
                    defer { detailGroup.leave() }
                    if let dData = dData,
                       let media = try? JSONDecoder().decode(MediaItem.self, from: dData) {
                        items.append(media)
                    }
                }.resume()
            }

            detailGroup.notify(queue: .main) {
                completion(.success(items))
            }
        }.resume()
    }

    func fetchRandomMedia(mixCount: Int,
                          completion: @escaping (Result<[MediaItem], Error>) -> Void) {
        let group = DispatchGroup()
        var allItems: [MediaItem] = []

        for type in [MediaType.movie, MediaType.series] {
            group.enter()
            fetchMedia(of: type, page: 1) { result in
                if case .success(let list) = result {
                    allItems.append(contentsOf: list)
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            let shuffled = allItems.shuffled()
            completion(.success(Array(shuffled.prefix(mixCount))))
        }
    }

    func searchMedia(query: String,
                     category: MediaSearchCategory,
                     completion: @escaping (Result<[MediaItem], Error>) -> Void) {
        
        switch category {
        case .title:
            let outerGroup = DispatchGroup()
            var allItems: [MediaItem] = []

            for (type, key) in [(MediaType.movie, movieAPIKey),
                                (MediaType.series, seriesAPIKey)] {
                outerGroup.enter()

                let typeString = (type == .movie) ? "movie" : "series"
                var comps = URLComponents(string: baseURL)!
                comps.queryItems = [
                    URLQueryItem(name: "apikey", value: key),
                    URLQueryItem(name: "s", value: query),
                    URLQueryItem(name: "type", value: typeString),
                    URLQueryItem(name: "page", value: "1")
                ]

                guard let url = comps.url else {
                    outerGroup.leave()
                    continue
                }

                URLSession.shared.dataTask(with: url) { data, _, _ in
                    guard
                        let data = data,
                        let resp = try? JSONDecoder().decode(SearchResponse.self, from: data),
                        let results = resp.Search
                    else {
                        outerGroup.leave()
                        return
                    }

                    let detailGroup = DispatchGroup()
                    for item in results {
                        detailGroup.enter()

                        var detailComps = URLComponents(string: self.baseURL)!
                        detailComps.queryItems = [
                            URLQueryItem(name: "apikey", value: key),
                            URLQueryItem(name: "i", value: item.imdbID),
                            URLQueryItem(name: "plot", value: "short")
                        ]

                        guard let detailURL = detailComps.url else {
                            detailGroup.leave()
                            continue
                        }

                        URLSession.shared.dataTask(with: detailURL) { dData, _, _ in
                            defer { detailGroup.leave() }
                            if let dData = dData,
                               let media = try? JSONDecoder().decode(MediaItem.self, from: dData) {
                                // Append in order, thread-safely
                                self.appendQueue.sync {
                                    allItems.append(media)
                                }
                            }
                        }.resume()
                    }

                    detailGroup.notify(queue: .global()) {
                        outerGroup.leave()
                    }
                }.resume()
            }

            outerGroup.notify(queue: .main) {
                completion(.success(allItems))
            }

        case .director, .actor:
            let group = DispatchGroup()
            var combined: [MediaItem] = []

            for t in [MediaType.movie, MediaType.series] {
                group.enter()
                fetchMedia(of: t, page: 1) { result in
                    if case .success(let items) = result {
                        combined.append(contentsOf: items)
                    }
                    group.leave()
                }
            }

            group.notify(queue: .main) {
                let q = query.lowercased()
                let filtered = combined.filter { item in
                    switch category {
                    case .director:
                        return item.Director?.lowercased().contains(q) ?? false
                    case .actor:
                        return item.Actors?.lowercased().contains(q) ?? false
                    default:
                        return false
                    }
                }
                completion(.success(filtered))
            }
        }
    }
}
