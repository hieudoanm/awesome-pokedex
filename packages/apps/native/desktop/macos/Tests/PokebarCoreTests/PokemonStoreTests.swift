@testable import PokebarCore
import XCTest

@MainActor
final class PokemonStoreTests: XCTestCase {
    func testDecodeMonstersReadsEvolutionMetadata() throws {
        let json = """
        [
          {
            "id": 1,
            "name": "bulbasaur",
            "sprite": "https://example.com/1.png",
            "speciesId": 1,
            "evolutionIds": [1, 2, 3]
          }
        ]
        """
        let monsters = try PokemonStore.decodeMonsters(from: Data(json.utf8))
        XCTAssertEqual(monsters.count, 1)
        XCTAssertEqual(monsters[0].speciesId, 1)
        XCTAssertEqual(monsters[0].evolutionIds, [1, 2, 3])
    }

    func testDecodeMonstersDefaultsMissingEvolutionMetadata() throws {
        let json = """
        [{"id": 25, "name": "pikachu", "sprite": null}]
        """
        let monsters = try PokemonStore.decodeMonsters(from: Data(json.utf8))
        XCTAssertEqual(monsters[0].speciesId, 25)
        XCTAssertEqual(monsters[0].evolutionIds, [25])
    }

    func testEvolutionChainReturnsCanonicalFamily() {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
        ])
        store.showMonster(id: 2)
        XCTAssertEqual(store.current?.name, "ivysaur")
        XCTAssertEqual(store.currentEvolutionChain.map(\.id), [1, 2, 3])
    }

    func testEvolutionChainIncludesCurrentAlternateForm() {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 386, name: "deoxys-normal", speciesId: 386, evolutionIds: [386]),
            PocketMonster(id: 10001, name: "deoxys-attack", speciesId: 386, evolutionIds: [386]),
        ])
        store.showMonster(id: 10001)
        XCTAssertEqual(store.currentEvolutionChain.map(\.id), [10001, 386])
    }

    func testNavigationWrapsAtCorpusBoundaries() {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur"),
            PocketMonster(id: 2, name: "ivysaur"),
        ])
        store.showPrevious()
        XCTAssertEqual(store.current?.id, 2)
        store.showNext()
        XCTAssertEqual(store.current?.id, 1)
        XCTAssertEqual(store.positionText, "1 of 2")
    }

    func testRandomSelectionChangesCurrentMonster() {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur"),
            PocketMonster(id: 2, name: "ivysaur"),
        ])
        store.showRandom()
        XCTAssertEqual(store.current?.id, 2)
    }

    func testEmptyStoreNavigationAndChainAreSafe() {
        let store = PokemonStore(monsters: [])
        store.showPrevious()
        store.showNext()
        store.showRandom()
        store.showMonster(id: 1)
        XCTAssertNil(store.current)
        XCTAssertTrue(store.currentEvolutionChain.isEmpty)
        XCTAssertEqual(store.positionText, "0 of 0")
    }

    func testUnknownEvolutionChainFallsBackToInputMonster() {
        let store = PokemonStore(monsters: [])
        let unknown = PocketMonster(id: 99, name: "unknown", evolutionIds: [98])
        XCTAssertEqual(store.evolutionChain(for: unknown).map(\.id), [99])
    }
}
