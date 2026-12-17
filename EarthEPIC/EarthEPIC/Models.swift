import Foundation

enum APIConfig {
    static let key = "DEMO_KEY"   // вставте тут свій ключ з https://api.nasa.gov
}

struct Coordinates: Codable, Hashable {
    let lat: Double
    let lon: Double
}

struct EarthImage: Codable, Identifiable, Hashable {
    let identifier: String
    let image: String
    let caption: String
    let date: String                 // "2015-10-31 00:36:33"
    let centroidCoordinates: Coordinates

    var id: String { identifier }

    enum CodingKeys: String, CodingKey {
        case identifier, image, caption, date
        case centroidCoordinates = "centroid_coordinates"
    }

    // folder: "thumbs" (мініатюра), "jpg" або "png"
    func url(folder: String) -> URL? {
        let path = date.prefix(10).replacingOccurrences(of: "-", with: "/")
        let ext = folder == "png" ? "png" : "jpg"
        return URL(string: "https://api.nasa.gov/EPIC/archive/natural/\(path)/\(folder)/\(image).\(ext)?api_key=\(APIConfig.key)")
    }

    // Публічне посилання без ключа, щоб не передати його іншим
    var shareURL: URL? {
        let path = date.prefix(10).replacingOccurrences(of: "-", with: "/")
        return URL(string: "https://epic.gsfc.nasa.gov/archive/natural/\(path)/jpg/\(image).jpg")
    }
}

enum APIError: LocalizedError {
    case badURL
    case badResponse(Int)

    var errorDescription: String? {
        switch self {
        case .badURL: return "Некоректна адреса запиту"
        case .badResponse(let code): return "Помилка сервера: \(code)"
        }
    }
}
