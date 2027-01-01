@testable import PokebarCore
import XCTest

@MainActor
final class TeamStoreTests: XCTestCase {
    func testTeamStartsWithSixEmptySlots() {
        let team = TeamStore(pokemonStore: makeStore())
        XCTAssertEqual(team.slots.count, 6)
        XCTAssertTrue(team.slots.allSatisfy { $0 == nil })
        XCTAssertEqual(team.activeSlotIndex, 0)
    }

    func testAssignCanonicalizesEvolvedMonsterToBaseMonster() throws {
        let team = TeamStore(pokemonStore: makeStore())
        let ivysaur = try XCTUnwrap(team.monster(withID: 2))
        team.assign(ivysaur, to: 3)
        XCTAssertEqual(team.slots[3]?.id, 1)
        XCTAssertEqual(team.activeSlotIndex, 3)
    }

    func testBaseMonsterFilteringExcludesEvolutionsAndAlternateForms() {
        let team = TeamStore(pokemonStore: makeStore())
        let generationOne = team.baseMonsters(in: .one)
        XCTAssertEqual(generationOne.map(\.id), [1, 4, 7])
    }

    func testGenerationFilteringUsesNationalDexRanges() {
        let team = TeamStore(pokemonStore: makeStore())
        XCTAssertEqual(team.baseMonsters(in: .two).map(\.id), [152])
        XCTAssertEqual(team.baseMonsters(in: .nine).map(\.id), [906])
    }

    func testGenerationPoolDefaultsToAllAndFiltersAvailableBases() throws {
        let team = TeamStore(pokemonStore: makeStore())
        XCTAssertNil(team.generationFilter)
        XCTAssertEqual(team.availableBaseMonsters().map(\.id), [1, 4, 7, 152, 906])
        var notifications = 0
        team.onChange = { notifications += 1 }
        team.selectGenerationFilter(.two)
        XCTAssertEqual(team.generationFilter, .two)
        XCTAssertEqual(team.availableBaseMonsters().map(\.id), [152])
        XCTAssertTrue(try team.isInGenerationPool(XCTUnwrap(team.monster(withID: 152))))
        XCTAssertFalse(try team.isInGenerationPool(XCTUnwrap(team.monster(withID: 1))))
        XCTAssertEqual(notifications, 1)
        team.selectGenerationFilter(nil)
        XCTAssertNil(team.generationFilter)
        XCTAssertEqual(notifications, 2)
    }

    func testGenerationPoolPersistsAndRestores() throws {
        let suite = "TeamStoreTests.generation.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = TeamStore(pokemonStore: makeStore(), userDefaults: defaults)
        first.selectGenerationFilter(.nine)
        let restored = TeamStore(pokemonStore: makeStore(), userDefaults: defaults)
        XCTAssertEqual(restored.generationFilter, .nine)
        XCTAssertEqual(restored.availableBaseMonsters().map(\.id), [906])
    }

    func testAssignAllCanonicalizesAndPersistsSlots() throws {
        let suite = "TeamStoreTests.assignAll.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let team = TeamStore(pokemonStore: makeStore(), userDefaults: defaults)
        var notifications = 0
        team.onChange = { notifications += 1 }
        try team.assignAll([
            XCTUnwrap(team.monster(withID: 2)),
            nil,
            XCTUnwrap(team.monster(withID: 4)),
        ])
        XCTAssertEqual(team.slots[0]?.id, 1)
        XCTAssertNil(team.slots[1])
        XCTAssertEqual(team.slots[2]?.id, 4)
        XCTAssertEqual(notifications, 1)
        XCTAssertEqual(
            defaults.array(forKey: "awesome-pokedex.team-slots") as? [Int],
            [1, 0, 4, 0, 0, 0]
        )
    }

    func testClearAndSelectSlotNotifyChanges() throws {
        let team = TeamStore(pokemonStore: makeStore())
        var notifications = 0
        team.onChange = { notifications += 1 }
        try team.assign(XCTUnwrap(team.monster(withID: 1)))
        team.selectSlot(2)
        team.clear(slot: 2)
        XCTAssertEqual(team.activeSlotIndex, 2)
        XCTAssertNil(team.slots[2])
        XCTAssertEqual(notifications, 3)
    }

    func testPersistsAndRestoresSlotIDs() throws {
        let suite = "TeamStoreTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = TeamStore(pokemonStore: makeStore(), userDefaults: defaults)
        try first.assign(XCTUnwrap(first.monster(withID: 2)), to: 4)
        let restored = TeamStore(pokemonStore: makeStore(), userDefaults: defaults)
        XCTAssertEqual(restored.slots[4]?.id, 1)
    }

    private func makeStore() -> PokemonStore {
        PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 4, name: "charmander", speciesId: 4, evolutionIds: [4]),
            PocketMonster(id: 7, name: "squirtle", speciesId: 7, evolutionIds: [7]),
            PocketMonster(id: 152, name: "chikorita", speciesId: 152, evolutionIds: [152]),
            PocketMonster(id: 906, name: "sprigatito", speciesId: 906, evolutionIds: [906]),
            PocketMonster(id: 10001, name: "venusaur-mega", speciesId: 3, evolutionIds: [1, 2, 3]),
        ])
    }
}
