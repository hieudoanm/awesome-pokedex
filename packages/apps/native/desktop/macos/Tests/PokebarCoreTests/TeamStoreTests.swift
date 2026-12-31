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
