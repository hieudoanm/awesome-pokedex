@testable import PokebarCore
import XCTest

@MainActor
final class TeamOptimizerTests: XCTestCase {
    func testOptimizerFillsEmptySlotsWithUniqueCandidatesAndPreservesFixedSlot() {
        let context = makeContext()
        var slots = Array(repeating: PocketMonster?.none, count: TeamStore.slotCount)
        slots[0] = context.candidates[0]
        let optimized = context.optimizer.optimizedTeam(preserving: slots)

        XCTAssertEqual(optimized.count, TeamStore.slotCount)
        XCTAssertEqual(optimized[0]?.id, context.candidates[0].id)
        XCTAssertEqual(optimized.compactMap(\.self).count, TeamStore.slotCount)
        XCTAssertEqual(Set(optimized.compactMap(\.self).map(\.id)).count, TeamStore.slotCount)
    }

    func testOptimizerImprovesScoreAndIsDeterministic() {
        let context = makeContext()
        let empty = Array(repeating: PocketMonster?.none, count: TeamStore.slotCount)
        let initialScore = context.analyzer.analyze(slots: empty).totalScore
        let first = context.optimizer.optimizedTeam(preserving: empty)
        let second = context.optimizer.optimizedTeam(preserving: empty)

        XCTAssertEqual(first, second)
        XCTAssertGreaterThan(
            context.analyzer.analyze(slots: first).totalScore,
            initialScore
        )
    }

    func testPreservedFullTeamIsNotReplaced() {
        let context = makeContext()
        let full = Array(context.candidates.prefix(TeamStore.slotCount)).map { Optional($0) }
        let optimized = context.optimizer.optimizedTeam(preserving: full)
        XCTAssertEqual(optimized, full)
    }

    private struct Context {
        let candidates: [PocketMonster]
        let analyzer: TeamAnalyzer
        let optimizer: TeamOptimizer
    }

    private func makeContext() -> Context {
        let types = ["fire", "water", "grass", "electric", "psychic", "fighting", "ground", "flying"]
        let candidates = types.enumerated().map { index, type in
            PocketMonster(
                id: index + 1,
                name: "monster-\(index + 1)",
                speciesId: index + 1,
                evolutionIds: [index + 1],
                types: [type],
                baseStats: BaseStats(
                    hp: 90,
                    attack: 105,
                    defense: 90,
                    specialAttack: 105,
                    specialDefense: 90,
                    speed: 100
                )
            )
        }
        let analyzer = TeamAnalyzer(store: PokemonStore(monsters: candidates))
        return Context(
            candidates: candidates,
            analyzer: analyzer,
            optimizer: TeamOptimizer(candidates: candidates, analyzer: analyzer)
        )
    }
}
