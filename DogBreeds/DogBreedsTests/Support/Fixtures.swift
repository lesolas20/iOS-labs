import Foundation
@testable import DogBreeds

extension Breed {
    /// `Breed` only has a decoding initializer, so fixtures are built from JSON.
    static func fixture(id: Int = 69, name: String = "Catahoula Leopard Dog") -> Breed {
        let json = #"{"id":"\#(id)","name":"\#(name)"}"#
        return try! JSONDecoder().decode(Breed.self, from: Data(json.utf8))
    }
}

extension BreedViewModel.State {
    var loadedBreed: Breed? {
        if case .loaded(let breed) = self { return breed }
        return nil
    }

    var failureMessage: String? {
        if case .failed(let message) = self { return message }
        return nil
    }

    var isIdle: Bool {
        if case .idle = self { return true }
        return false
    }
}
