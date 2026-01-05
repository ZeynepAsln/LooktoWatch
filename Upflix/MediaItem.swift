
import Foundation

struct MediaItem: Codable {
    let Title: String
    let Year: String
    let Genre: String
    let Poster: String
    let imdbRating: String
    let Runtime: String?
    let totalSeasons: String?
    let Director: String?
    let Actors: String?
    let `Type`: String

    var mediaType: MediaType {
        return Type.lowercased() == "series" ? .series : .movie
    }

    enum CodingKeys: String, CodingKey {
        case Title, Year, Genre, Poster, imdbRating, Runtime, totalSeasons, Director, Actors, `Type`
    }
}
