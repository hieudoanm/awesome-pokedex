@testable import PokebarCore
import XCTest

final class PocketMonsterTests: XCTestCase {
    func testDisplayNameCapitalizesSingleWord() {
        let monster = PocketMonster(id: 25, name: "pikachu")
        XCTAssertEqual(monster.displayName, "Pikachu")
    }

    func testDisplayNameCapitalizesEveryHyphenPart() {
        let monster = PocketMonster(id: 122, name: "mr-mime")
        XCTAssertEqual(monster.displayName, "Mr Mime")
    }

    func testDisplayNameHandlesLongFormNames() {
        let monster = PocketMonster(id: 10001, name: "venusaur-mega-x-y")
        XCTAssertEqual(monster.displayName, "Venusaur Mega X Y")
    }

    func testDexNumberZeroPadsToFourDigits() {
        XCTAssertEqual(PocketMonster(id: 1, name: "bulbasaur").dexNumber, "#0001")
        XCTAssertEqual(PocketMonster(id: 25, name: "pikachu").dexNumber, "#0025")
        XCTAssertEqual(PocketMonster(id: 151, name: "mew").dexNumber, "#0151")
        XCTAssertEqual(PocketMonster(id: 1025, name: "pecharunt").dexNumber, "#1025")
    }

    func testDexNumberExtendsBeyondFourDigits() {
        XCTAssertEqual(PocketMonster(id: 10001, name: "x").dexNumber, "#10001")
    }

    func testSpriteFileNameIsDexNumberedPng() {
        XCTAssertEqual(PocketMonster(id: 6, name: "charizard").spriteFileName, "6.png")
        XCTAssertEqual(PocketMonster(id: 10020, name: "y").spriteFileName, "10020.png")
    }

    func testDecodingReadsUpstreamJsonShape() throws {
        let json = try XCTUnwrap("""
        [{"id": 1, "name": "bulbasaur", "sprite": "https://example.test/1.png"}]
        """.data(using: .utf8))
        let decoded = try JSONDecoder().decode([PocketMonster].self, from: json)
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded[0].id, 1)
        XCTAssertEqual(decoded[0].name, "bulbasaur")
        XCTAssertEqual(decoded[0].sprite, "https://example.test/1.png")
    }

    func testDecodingReadsTypesAndBaseStats() throws {
        let json = try XCTUnwrap("""
        [{
          "id": 1,
          "name": "bulbasaur",
          "types": ["grass", "poison"],
          "baseStats": {
            "hp": 45,
            "attack": 49,
            "defense": 49,
            "specialAttack": 65,
            "specialDefense": 65,
            "speed": 45
          }
        }]
        """.data(using: .utf8))
        let decoded = try JSONDecoder().decode([PocketMonster].self, from: json)
        XCTAssertEqual(decoded[0].types, ["grass", "poison"])
        XCTAssertEqual(decoded[0].baseStats?.specialAttack, 65)
        XCTAssertEqual(decoded[0].baseStats?.total, 318)
    }

    func testDecodingToleratesMissingSprite() throws {
        let json = try XCTUnwrap("""
        [{"id": 10001, "name": "koraidon-form"}]
        """.data(using: .utf8))
        let decoded = try JSONDecoder().decode([PocketMonster].self, from: json)
        XCTAssertNil(decoded[0].sprite)
    }

    func testDecodingRejectsMalformedDocuments() throws {
        let json = try XCTUnwrap("not json".data(using: .utf8))
        XCTAssertThrowsError(try JSONDecoder().decode([PocketMonster].self, from: json))
    }

    func testDecodingRejectsWrongFieldTypes() throws {
        let json = try XCTUnwrap("""
        [{"id": "one", "name": "bulbasaur"}]
        """.data(using: .utf8))
        XCTAssertThrowsError(try JSONDecoder().decode([PocketMonster].self, from: json))
    }

    func testEqualityComparesValue() {
        XCTAssertEqual(
            PocketMonster(id: 1, name: "bulbasaur", sprite: "s"),
            PocketMonster(id: 1, name: "bulbasaur", sprite: "s")
        )
        XCTAssertNotEqual(
            PocketMonster(id: 1, name: "bulbasaur"),
            PocketMonster(id: 2, name: "ivysaur")
        )
    }
}
