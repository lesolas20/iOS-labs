import XCTest
@testable import DogBreeds

final class BreedServiceTests: XCTestCase {
    private var sut: BreedService!

    override func setUp() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        sut = BreedService(session: URLSession(configuration: configuration))
    }

    override func tearDown() {
        StubURLProtocol.handler = nil
    }

    private func stub(status: Int, body: String = "{}") {
        StubURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            return (response, Data(body.utf8))
        }
    }

    private func assertFetchFails(
        with expected: BreedServiceError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await sut.fetchBreed(id: 1)
            XCTFail("Expected \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? BreedServiceError, expected, file: file, line: line)
        }
    }

    func testBuildsRequestWithPathAndAPIKey() async throws {
        var captured: URLRequest?
        StubURLProtocol.handler = { request in
            captured = request
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, Data(#"{"id":"69","name":"X"}"#.utf8))
        }

        _ = try await sut.fetchBreed(id: 69)

        XCTAssertEqual(captured?.url?.path, "/v1/breeds/69")
        XCTAssertEqual(captured?.value(forHTTPHeaderField: "x-api-key"), Config.apiKey)
    }

    func testDecodesSuccessfulResponse() async throws {
        stub(status: 200, body: #"{"id":"69","name":"Catahoula Leopard Dog"}"#)

        let breed = try await sut.fetchBreed(id: 69)

        XCTAssertEqual(breed.id, "69")
        XCTAssertEqual(breed.name, "Catahoula Leopard Dog")
    }

    func test404MapsToNotFound() async {
        stub(status: 404)
        await assertFetchFails(with: .notFound)
    }

    func testOtherStatusMapsToHTTPError() async {
        stub(status: 500)
        await assertFetchFails(with: .http(status: 500))
    }

    func testMalformedJSONThrowsDecodingError() async {
        stub(status: 200, body: "not json")

        do {
            _ = try await sut.fetchBreed(id: 1)
            XCTFail("Expected a decoding error")
        } catch {
            XCTAssertTrue(error is DecodingError)
        }
    }

    func testTransportErrorIsPropagated() async {
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }

        do {
            _ = try await sut.fetchBreed(id: 1)
            XCTFail("Expected a URL error")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .notConnectedToInternet)
        }
    }
}
