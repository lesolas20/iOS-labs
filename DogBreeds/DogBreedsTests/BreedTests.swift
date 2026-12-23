import XCTest
@testable import DogBreeds

final class BreedTests: XCTestCase {
    private func decode(_ json: String) throws -> Breed {
        try JSONDecoder().decode(Breed.self, from: Data(json.utf8))
    }

    func testDecodesFullPayload() throws {
        let breed = try decode("""
        {"id":"69","name":"Catahoula Leopard Dog","life_span":"10-14",
         "temperament":"Independent","origin":"Louisiana, United States",
         "description":"Desc","history":"Hist","alt_names":"Catahoula Cur"}
        """)

        XCTAssertEqual(breed.id, "69")
        XCTAssertEqual(breed.name, "Catahoula Leopard Dog")
        XCTAssertEqual(breed.lifeSpan, "10-14")
        XCTAssertEqual(breed.altNames, "Catahoula Cur")
        XCTAssertEqual(breed.temperament, "Independent")
        XCTAssertEqual(breed.origin, "Louisiana, United States")
        XCTAssertEqual(breed.description, "Desc")
        XCTAssertEqual(breed.history, "Hist")
    }

    func testAcceptsIntegerID() throws {
        XCTAssertEqual(try decode(#"{"id":7,"name":"X"}"#).id, "7")
    }

    func testMissingOptionalFieldsAreNil() throws {
        let breed = try decode(#"{"id":"1","name":"X"}"#)

        XCTAssertNil(breed.altNames)
        XCTAssertNil(breed.lifeSpan)
        XCTAssertNil(breed.temperament)
        XCTAssertNil(breed.origin)
        XCTAssertNil(breed.description)
        XCTAssertNil(breed.history)
    }

    func testMissingNameThrows() {
        XCTAssertThrowsError(try decode(#"{"id":"1"}"#))
    }
}
