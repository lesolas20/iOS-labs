import Foundation
@testable import DogBreeds

final class MockBreedService: BreedServicing {
    /// Replace to simulate failures or delays per ID.
    var handler: (Int) async throws -> Breed = { .fixture(id: $0) }
    private(set) var requestedIDs: [Int] = []

    func fetchBreed(id: Int) async throws -> Breed {
        requestedIDs.append(id)
        return try await handler(id)
    }
}

final class MockNotifier: NotificationServicing {
    var currentPermission: NotificationPermission
    var grantsOnRequest = true
    var sendError: Error?

    private(set) var requestCount = 0
    private(set) var sent: [(title: String, body: String)] = []

    init(permission: NotificationPermission) {
        currentPermission = permission
    }

    func permission() async -> NotificationPermission {
        currentPermission
    }

    func requestPermission() async -> Bool {
        requestCount += 1

        // Like iOS, the prompt only happens once and its outcome becomes the new status.
        currentPermission = grantsOnRequest ? .granted : .denied
        return grantsOnRequest
    }

    func send(title: String, body: String) async throws {
        if let sendError { throw sendError }
        sent.append((title, body))
    }
}
