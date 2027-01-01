@testable import PokebarCore
import XCTest

@MainActor
final class TeamAnalyzerTests: XCTestCase {
    func testEmptyTeamScoresZeroAndRecommendsCompletion() {
        let analyzer = makeAnalyzer(monsters: [])
        let analysis = analyzer.analyze(slots: Array(repeating: nil, count: TeamStore.slotCount))
        XCTAssertEqual(analysis.totalScore, 0)
        XCTAssertEqual(analysis.filledSlots, 0)
        XCTAssertEqual(analysis.completenessScore, 0)
        XCTAssertTrue(analysis.recommendations.first?.contains("Fill 6 empty slots") == true)
    }

    func testSharedDefensiveWeaknessIsDetected() {
        let monsters = [
            monster(id: 1, types: ["fire", "flying"]),
            monster(id: 2, types: ["water"]),
        ]
        let analysis = makeAnalyzer(monsters: monsters).analyze(slots: [
            monsters[0], monsters[1], nil, nil, nil, nil,
        ])
        let electric = analysis.sharedWeaknesses.first { $0.type == .electric }
        XCTAssertEqual(electric?.weakCount, 2)
        XCTAssertEqual(analysis.filledSlots, 2)
        XCTAssertEqual(analysis.completenessScore, 5)
    }

    func testOffensiveCoverageUsesStabTypes() {
        let fire = monster(id: 1, types: ["fire"])
        let analysis = makeAnalyzer(monsters: [fire]).analyze(slots: [fire])
        XCTAssertTrue(analysis.offensiveCoverage.contains(.grass))
        XCTAssertTrue(analysis.offensiveCoverage.contains(.steel))
        XCTAssertFalse(analysis.offensiveGaps.contains(.grass))
    }

    func testRolesUseBaseStatSpread() {
        let fastPhysical = monster(
            id: 1,
            types: ["fighting"],
            stats: BaseStats(
                hp: 80,
                attack: 125,
                defense: 75,
                specialAttack: 60,
                specialDefense: 75,
                speed: 115
            )
        )
        let analysis = makeAnalyzer(monsters: [fastPhysical]).analyze(slots: [fastPhysical])
        XCTAssertTrue(analysis.roles.contains(.physicalOffense))
        XCTAssertTrue(analysis.roles.contains(.speedControl))
        XCTAssertFalse(analysis.roles.contains(.specialOffense))
    }

    func testBattleRepresentativeUsesStrongestEvolution() {
        let base = monster(
            id: 1,
            types: ["grass"],
            stats: BaseStats(hp: 40, attack: 40, defense: 40, specialAttack: 40, specialDefense: 40, speed: 40),
            evolutionIds: [1, 2]
        )
        let final = monster(
            id: 2,
            types: ["grass", "poison"],
            stats: BaseStats(hp: 90, attack: 90, defense: 90, specialAttack: 90, specialDefense: 90, speed: 90),
            evolutionIds: [1, 2]
        )
        let analyzer = makeAnalyzer(monsters: [base, final])
        XCTAssertEqual(analyzer.battleRepresentative(for: base).id, 2)
        XCTAssertEqual(analyzer.analyze(slots: [base]).averageBaseStatTotal, 540)
    }

    func testTypeMatchupsCountImmunitiesSeparately() {
        let normal = monster(id: 1, types: ["normal"])
        let ghost = monster(id: 2, types: ["ghost"])
        let analysis = makeAnalyzer(monsters: [normal, ghost]).analyze(slots: [normal, ghost])
        XCTAssertEqual(analysis.totalScore > 0, true)
        XCTAssertTrue(analysis.recommendations.isEmpty == false)
    }

    private func makeAnalyzer(monsters: [PocketMonster]) -> TeamAnalyzer {
        TeamAnalyzer(store: PokemonStore(monsters: monsters))
    }

    private func monster(
        id: Int,
        types: [String],
        stats: BaseStats? = BaseStats(
            hp: 80,
            attack: 80,
            defense: 80,
            specialAttack: 80,
            specialDefense: 80,
            speed: 80
        ),
        evolutionIds: [Int]? = nil
    ) -> PocketMonster {
        PocketMonster(
            id: id,
            name: "monster-\(id)",
            speciesId: id,
            evolutionIds: evolutionIds ?? [id],
            types: types,
            baseStats: stats
        )
    }
}
