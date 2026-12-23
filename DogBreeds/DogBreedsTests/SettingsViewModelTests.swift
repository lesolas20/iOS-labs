import XCTest
@testable import DogBreeds

final class SettingsViewModelTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        // A throwaway suite keeps tests isolated from the real app defaults.
        suiteName = UUID().uuidString
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testDefaultsToDetailedInformationOn() {
        XCTAssertTrue(SettingsViewModel(defaults: defaults).showDetailedInformation)
    }

    func testReadsStoredValue() {
        defaults.set(false, forKey: "showDetailedInformation")

        XCTAssertFalse(SettingsViewModel(defaults: defaults).showDetailedInformation)
    }

    func testChangePersistsAcrossInstances() {
        let first = SettingsViewModel(defaults: defaults)
        first.showDetailedInformation = false

        XCTAssertFalse(SettingsViewModel(defaults: defaults).showDetailedInformation)

        first.showDetailedInformation = true

        XCTAssertTrue(SettingsViewModel(defaults: defaults).showDetailedInformation)
    }

    func testInitialLoadDoesNotWriteToDefaults() {
        _ = SettingsViewModel(defaults: defaults)

        XCTAssertNil(defaults.object(forKey: "showDetailedInformation"))
    }
}
