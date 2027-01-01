@testable import PokebarCore
import XCTest

final class PokemonTypeTests: XCTestCase {
    func testTypeChartContainsEighteenTypes() {
        XCTAssertEqual(PokemonType.allCases.count, 18)
    }

    func testKeySuperEffectiveMatchups() {
        XCTAssertEqual(PokemonType.effectiveness(of: .fighting, against: .normal), 2)
        XCTAssertEqual(PokemonType.effectiveness(of: .fairy, against: .dragon), 2)
        XCTAssertEqual(PokemonType.effectiveness(of: .ground, against: .electric), 2)
    }

    func testKeyResistanceAndImmunityMatchups() {
        XCTAssertEqual(PokemonType.effectiveness(of: .steel, against: .fire), 0.5)
        XCTAssertEqual(PokemonType.effectiveness(of: .electric, against: .ground), 0)
        XCTAssertEqual(PokemonType.effectiveness(of: .fighting, against: .ghost), 0)
        XCTAssertEqual(PokemonType.effectiveness(of: .poison, against: .steel), 0)
    }

    func testDualTypeMultipliersCompose() {
        XCTAssertEqual(
            PokemonType.effectiveness(of: .rock, against: [.fire, .flying]),
            4
        )
        XCTAssertEqual(
            PokemonType.effectiveness(of: .electric, against: [.water, .ground]),
            0
        )
    }
}
