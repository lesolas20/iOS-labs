import Foundation

final class SettingsViewModel: ObservableObject {
    private enum Key {
        static let showDetailedInformation = "showDetailedInformation"
    }

    private let defaults: UserDefaults

    @Published var showDetailedInformation: Bool {
        didSet { defaults.set(showDetailedInformation, forKey: Key.showDetailedInformation) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        // Default to ON when nothing has been stored yet.
        showDetailedInformation = defaults.object(forKey: Key.showDetailedInformation) as? Bool ?? true
    }
}
