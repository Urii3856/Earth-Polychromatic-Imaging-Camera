import Foundation

protocol EarthImageProviding {
    func availableDates() async throws -> [String]
    func images(for date: String) async throws -> [EarthImage]
}

struct EPICService: EarthImageProviding {
    private let base = "https://api.nasa.gov/EPIC/api/natural"

    func availableDates() async throws -> [String] {
        try await load("\(base)/available")
    }

    func images(for date: String) async throws -> [EarthImage] {
        try await load("\(base)/date/\(date)")
    }

    private func load<T: Decodable>(_ address: String) async throws -> T {
        guard let url = URL(string: "\(address)?api_key=\(APIConfig.key)") else { throw APIError.badURL }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw APIError.badResponse(http.statusCode)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

// Локальне збереження улюблених
struct FavoritesStore {
    private let key = "favorites"

    func load() -> [EarthImage] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([EarthImage].self, from: data)) ?? []
    }

    func save(_ items: [EarthImage]) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
