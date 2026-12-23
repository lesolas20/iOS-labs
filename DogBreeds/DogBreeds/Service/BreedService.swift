import Foundation

enum BreedServiceError: LocalizedError {
    case invalidResponse
    case notFound
    case http(status: Int)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "The server returned an invalid response."
        case .notFound: return "No breed exists with this ID."
        case .http(let status): return "Request failed with HTTP status \(status)."
        }
    }
}

protocol BreedServicing {
    func fetchBreed(id: Int) async throws -> Breed
}

struct BreedService: BreedServicing {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchBreed(id: Int) async throws -> Breed {
        var request = URLRequest(url: Config.baseURL.appendingPathComponent("breeds/\(id)"))
        request.setValue(Config.apiKey, forHTTPHeaderField: "x-api-key")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw BreedServiceError.invalidResponse
        }
        switch http.statusCode {
        case 200..<300: break
        case 404: throw BreedServiceError.notFound
        default: throw BreedServiceError.http(status: http.statusCode)
        }

        return try JSONDecoder().decode(Breed.self, from: data)
    }
}
