import Foundation

enum Config {
    // TODO: Load from an .xcconfig / Info.plist entry instead of hardcoding.
    static let apiKey = "API-KEY"
    static let baseURL = URL(string: "https://api.thedogapi.com/v1")!
}
