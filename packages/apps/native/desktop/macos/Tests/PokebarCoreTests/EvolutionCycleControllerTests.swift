@testable import PokebarCore
import XCTest

@MainActor
final class EvolutionCycleControllerTests: XCTestCase {
    func testCycleStartsWithFirstEvolution() {
        let controller = EvolutionCycleController(store: makeStore())
        let bulbasaur = controller.displayedMonster(for: monster(1))
        XCTAssertEqual(bulbasaur.id, 1)
        XCTAssertEqual(controller.cycleIndex, 0)
    }

    func testAdvanceCyclesThroughEvolutionChain() {
        let controller = EvolutionCycleController(store: makeStore())
        var notifications = 0
        controller.onAdvance = { notifications += 1 }
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(1)).id, 2)
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(1)).id, 3)
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(1)).id, 1)
        XCTAssertEqual(notifications, 3)
    }

    func testSameCycleIndexAppliesIndependentlyToDifferentChainLengths() {
        let controller = EvolutionCycleController(store: makeStore())
        controller.advanceForTesting()
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(1)).id, 3)
        XCTAssertEqual(controller.displayedMonster(for: monster(4)).id, 4)
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(1)).id, 1)
        XCTAssertEqual(controller.displayedMonster(for: monster(4)).id, 5)
    }

    func testSingleMonsterChainStillAdvancesGlobalCycle() {
        let controller = EvolutionCycleController(store: makeStore())
        var notifications = 0
        controller.onAdvance = { notifications += 1 }
        controller.advanceForTesting()
        XCTAssertEqual(controller.displayedMonster(for: monster(6)).id, 6)
        XCTAssertEqual(notifications, 1)
    }

    func testStartAdvancesAutomaticallyAndStopCancelsTimer() async throws {
        let controller = EvolutionCycleController(store: makeStore())
        controller.start(interval: 0.01)
        controller.start(interval: 0.01)
        try await Task.sleep(nanoseconds: 55_000_000)
        controller.stop()
        let indexAfterStop = controller.cycleIndex
        XCTAssertGreaterThan(indexAfterStop, 0)
        try await Task.sleep(nanoseconds: 25_000_000)
        XCTAssertEqual(controller.cycleIndex, indexAfterStop)
    }

    private func monster(_ id: Int) -> PocketMonster {
        PocketMonster(id: id, name: "monster-\(id)", evolutionIds: evolutionIDs(for: id))
    }

    private func evolutionIDs(for id: Int) -> [Int] {
        switch id {
        case 1, 2, 3: [1, 2, 3]
        case 4, 5: [4, 5]
        default: [id]
        }
    }

    private func makeStore() -> PokemonStore {
        PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 4, name: "charmander", speciesId: 4, evolutionIds: [4, 5]),
            PocketMonster(id: 5, name: "charmeleon", speciesId: 5, evolutionIds: [4, 5]),
            PocketMonster(id: 6, name: "charizard", speciesId: 6, evolutionIds: [6]),
        ])
    }
}
