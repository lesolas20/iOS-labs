import Foundation

@MainActor
final class BreedViewModel: ObservableObject {
    enum State {
        case idle
        case loading
        case loaded(Breed)
        case failed(String)
    }

    static let idRange = 1...600

    @Published var idText = ""
    @Published private(set) var state: State = .idle

    private let service: BreedServicing
    private var task: Task<Void, Never>?

    init(service: BreedServicing = BreedService()) {
        self.service = service
    }

    var parsedID: Int? {
        guard let id = Int(idText), Self.idRange.contains(id) else { return nil }
        return id
    }

    var isLoading: Bool {
        if case .loading = state { return true }
        return false
    }

    func load() {
        guard let id = parsedID else {
            state = .failed("Enter a number between \(Self.idRange.lowerBound) and \(Self.idRange.upperBound).")
            return
        }

        task?.cancel()
        state = .loading

        task = Task {
            do {
                let breed = try await service.fetchBreed(id: id)
                state = .loaded(breed)
            } catch is CancellationError {
                // Superseded by a newer request; keep the newer state.
            } catch let error as URLError where error.code == .cancelled {
                // Same as above, surfaced through URLSession.
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }
}
