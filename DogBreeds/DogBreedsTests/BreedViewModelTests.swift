import XCTest
@testable import DogBreeds

@MainActor
final class BreedViewModelTests: XCTestCase {
    private var service: MockBreedService!
    private var notifier: MockNotifier!
    private var sut: BreedViewModel!

    override func setUp() {
        service = MockBreedService()
        makeSUT(permission: .granted)
    }

    private func makeSUT(permission: NotificationPermission) {
        notifier = MockNotifier(permission: permission)
        sut = BreedViewModel(service: service, notifier: notifier)
    }

    /// Enters an ID, starts loading and waits until the request finishes.
    private func load(_ idText: String) async {
        sut.idText = idText
        sut.load()
        await sut.task?.value
    }

    // MARK: - Input validation

    func testParsedIDAcceptsRangeBoundaries() {
        for text in ["1", "69", "600"] {
            sut.idText = text
            XCTAssertNotNil(sut.parsedID, text)
        }
    }

    func testParsedIDRejectsInvalidInput() {
        for text in ["", "0", "601", "-1", "abc", "1.5", " 5"] {
            sut.idText = text
            XCTAssertNil(sut.parsedID, text)
        }
    }

    func testInvalidInputFailsWithoutCallingService() async {
        await load("601")

        XCTAssertNotNil(sut.state.failureMessage)
        XCTAssertTrue(service.requestedIDs.isEmpty)
        XCTAssertTrue(notifier.sent.isEmpty)
    }

    // MARK: - Loading

    func testInitialStateIsIdle() {
        XCTAssertTrue(sut.state.isIdle)
    }

    func testSetsLoadingStateWhileRequestIsInFlight() {
        sut.idText = "1"
        sut.load()

        XCTAssertTrue(sut.isLoading)
    }

    func testSuccessfulLoadPublishesBreed() async {
        await load("69")

        XCTAssertEqual(service.requestedIDs, [69])
        XCTAssertEqual(sut.state.loadedBreed?.id, "69")
        XCTAssertFalse(sut.isLoading)
    }

    func testFailedLoadPublishesErrorMessage() async {
        service.handler = { _ in throw BreedServiceError.notFound }

        await load("69")

        XCTAssertEqual(sut.state.failureMessage, BreedServiceError.notFound.localizedDescription)
    }

    func testNewLoadSupersedesInFlightLoad() async {
        service.handler = { id in
            // Slow first request; it is cancelled when the second one starts.
            if id == 1 { try await Task.sleep(nanoseconds: 300_000_000) }
            return .fixture(id: id)
        }

        sut.idText = "1"
        sut.load()
        let first = sut.task

        sut.idText = "2"
        sut.load()

        await sut.task?.value
        await first?.value

        XCTAssertEqual(sut.state.loadedBreed?.id, "2")
        XCTAssertEqual(notifier.sent.count, 1)
    }

    // MARK: - Notifications

    func testSendsNotificationWhenPermissionGranted() async {
        await load("69")

        XCTAssertEqual(notifier.sent.count, 1)
        XCTAssertEqual(notifier.sent.first?.body, "Catahoula Leopard Dog")
        XCTAssertEqual(notifier.requestCount, 0)
        XCTAssertFalse(sut.notificationsDenied)
    }

    func testRequestsPermissionOnFirstLoadAndSendsWhenGranted() async {
        makeSUT(permission: .notDetermined)

        await load("69")

        XCTAssertEqual(notifier.requestCount, 1)
        XCTAssertEqual(notifier.sent.count, 1)
        XCTAssertFalse(sut.notificationsDenied)
    }

    func testDoesNotSendWhenPromptIsDeclined() async {
        makeSUT(permission: .notDetermined)
        notifier.grantsOnRequest = false

        await load("69")

        XCTAssertEqual(notifier.requestCount, 1)
        XCTAssertTrue(notifier.sent.isEmpty)
        XCTAssertTrue(sut.notificationsDenied)
        XCTAssertNotNil(sut.state.loadedBreed)
    }

    func testDeniedPermissionSkipsPromptAndNotification() async {
        makeSUT(permission: .denied)

        await load("69")

        XCTAssertEqual(notifier.requestCount, 0)
        XCTAssertTrue(notifier.sent.isEmpty)
        XCTAssertTrue(sut.notificationsDenied)
        XCTAssertNotNil(sut.state.loadedBreed)
    }

    func testNotificationFailureDoesNotAffectLoadedState() async {
        notifier.sendError = URLError(.unknown)

        await load("69")

        XCTAssertNotNil(sut.state.loadedBreed)
    }

    func testNoNotificationWhenFetchFails() async {
        service.handler = { _ in throw BreedServiceError.http(status: 500) }

        await load("69")

        XCTAssertTrue(notifier.sent.isEmpty)
        XCTAssertEqual(notifier.requestCount, 0)
    }

    func testRefreshPicksUpPermissionChangedInSystemSettings() async {
        makeSUT(permission: .denied)
        await sut.refreshNotificationPermission()
        XCTAssertTrue(sut.notificationsDenied)

        notifier.currentPermission = .granted
        await sut.refreshNotificationPermission()
        XCTAssertFalse(sut.notificationsDenied)
    }
}
