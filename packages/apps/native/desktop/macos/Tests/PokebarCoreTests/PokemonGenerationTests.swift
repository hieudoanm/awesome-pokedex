@testable import PokebarCore
import XCTest

final class PokemonGenerationTests: XCTestCase {
    func testNationalDexBoundariesMapToGenerations() {
        XCTAssertEqual(PokemonGeneration.generation(for: 1), .one)
        XCTAssertEqual(PokemonGeneration.generation(for: 151), .one)
        XCTAssertEqual(PokemonGeneration.generation(for: 152), .two)
        XCTAssertEqual(PokemonGeneration.generation(for: 386), .three)
        XCTAssertEqual(PokemonGeneration.generation(for: 493), .four)
        XCTAssertEqual(PokemonGeneration.generation(for: 649), .five)
        XCTAssertEqual(PokemonGeneration.generation(for: 721), .six)
        XCTAssertEqual(PokemonGeneration.generation(for: 809), .seven)
        XCTAssertEqual(PokemonGeneration.generation(for: 905), .eight)
        XCTAssertEqual(PokemonGeneration.generation(for: 906), .nine)
    }

    func testEveryGenerationHasMenuTitle() {
        XCTAssertEqual(PokemonGeneration.allCases.count, 9)
        XCTAssertEqual(PokemonGeneration.one.menuTitle, "Generation I · 1–151")
        XCTAssertEqual(PokemonGeneration.nine.menuTitle, "Generation IX · 906+")
    }
}
