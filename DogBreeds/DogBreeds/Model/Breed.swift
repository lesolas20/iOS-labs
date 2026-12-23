import Foundation

struct Breed: Decodable, Identifiable, Equatable {
    let id: String
    let name: String
    let altNames: String?
    let lifeSpan: String?
    let temperament: String?
    let origin: String?
    let description: String?
    let history: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, temperament, origin, description, history
        case altNames = "alt_names"
        case lifeSpan = "life_span"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // The API returns "id" as a string in the sample, but tolerate an integer too.
        if let stringID = try? container.decode(String.self, forKey: .id) {
            id = stringID
        } else {
            id = String(try container.decode(Int.self, forKey: .id))
        }

        name = try container.decode(String.self, forKey: .name)
        altNames = try container.decodeIfPresent(String.self, forKey: .altNames)
        lifeSpan = try container.decodeIfPresent(String.self, forKey: .lifeSpan)
        temperament = try container.decodeIfPresent(String.self, forKey: .temperament)
        origin = try container.decodeIfPresent(String.self, forKey: .origin)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        history = try container.decodeIfPresent(String.self, forKey: .history)
    }
}
