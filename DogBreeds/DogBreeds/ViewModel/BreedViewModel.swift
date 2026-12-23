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
    @Published private(set) var notificationPermission: NotificationPermission = .notDetermined

    private let service: BreedServicing
    private let notifier: NotificationServicing
    private var task: Task<Void, Never>?
    private(set) var task: Task<Void, Never>?

    init(
        service: BreedServicing = BreedService(),
        notifier: NotificationServicing = NotificationService()
    ) {
        self.service = service
        self.notifier = notifier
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
            state = .failed(
                String(localized: "Enter a number between \(Self.idRange.lowerBound) and \(Self.idRange.upperBound).")
            )
            return
        }

        task?.cancel()
        state = .loading

        task = Task {
            do {
                let breed = try await service.fetchBreed(id: id)
                state = .loaded(breed)
                await notifyLoaded(breed)
            } catch is CancellationError {
                // Superseded by a newer request; keep the newer state.
            } catch let error as URLError where error.code == .cancelled {
                // Same as above, surfaced through URLSession.
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    /// Call when the app becomes active, as the user may have changed the permission in iOS Settings.
    func refreshNotificationPermission() async {
        notificationPermission = await notifier.permission()
    }

    /// Never throws: a notification problem must not turn a successful load into an error state.
    private func notifyLoaded(_ breed: Breed) async {
        var permission = await notifier.permission()

        if permission == .notDetermined {
            permission = await notifier.requestPermission() ? .granted : .denied
        }
        notificationPermission = permission

        guard permission == .granted else { return }

        // Failing to post the notification is not worth surfacing to the user.
        try? await notifier.send(title: String(localized: "Breed loaded"), body: breed.name)
    }
}
