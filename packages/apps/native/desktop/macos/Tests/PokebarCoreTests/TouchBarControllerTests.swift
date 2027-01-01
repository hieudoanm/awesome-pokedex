import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class TouchBarControllerTests: XCTestCase {
    func testTouchBarDeclaresOnlyTheTeamItem() {
        let controller = makeContext().controller
        let touchBar = controller.makeTouchBar()
        XCTAssertEqual(touchBar.defaultItemIdentifiers, [.monsterTeam])
    }

    func testTeamItemUsesSharedStripAndUnknownIdentifierReturnsNil() {
        let context = makeContext()
        let touchBar = context.controller.makeTouchBar()
        let item = context.controller.touchBar(touchBar, makeItemForIdentifier: .monsterTeam)
        XCTAssertTrue(item?.view === context.controller.testTeamStrip)
        let unknown = NSTouchBarItem.Identifier("unknown")
        XCTAssertNil(context.controller.touchBar(touchBar, makeItemForIdentifier: unknown))
    }

    func testTeamStripShowsSixPlaceholdersAndForwardsSelection() {
        let context = makeContext()
        context.controller.render()
        var selected: [Int] = []
        context.controller.onSelectSlot = { selected.append($0) }
        let buttons = teamButtons(in: context.controller)

        XCTAssertEqual(buttons.count, 6)
        XCTAssertEqual(buttons[3].toolTip, "Empty slot 4 — choose a Pokémon")
        XCTAssertNotNil(buttons[3].image)
        XCTAssertEqual(context.controller.testTeamStrip.testAnimatorCount, 0)
        buttons[3].performClick(nil)
        XCTAssertEqual(selected, [3])
    }

    func testFilledSlotUsesCurrentEvolutionStageAndActiveBorder() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)), to: 0)
        context.controller.render()
        var buttons = teamButtons(in: context.controller)
        XCTAssertEqual(buttons[0].toolTip, "#0001 Bulbasaur — edit slot 1")
        XCTAssertTrue(buttons[0].isBordered)
        XCTAssertEqual(context.controller.testTeamStrip.testAnimatorCount, 1)

        context.cycler.advanceForTesting()
        context.controller.render()
        buttons = teamButtons(in: context.controller)
        XCTAssertEqual(buttons[0].toolTip, "#0002 Ivysaur — edit slot 1")

        context.team.selectSlot(2)
        context.controller.render()
        buttons = teamButtons(in: context.controller)
        XCTAssertFalse(buttons[0].isBordered)
        XCTAssertTrue(buttons[2].isBordered)
    }

    func testMakeTouchBarCachesInstance() {
        let controller = makeContext().controller
        XCTAssertTrue(controller.makeTouchBar() === controller.makeTouchBar())
    }

    private func teamButtons(in controller: TouchBarController) -> [NSButton] {
        controller.testTeamStrip.arrangedSubviews.compactMap { $0 as? NSButton }
    }

    private struct Context {
        let team: TeamStore
        let cycler: EvolutionCycleController
        let controller: TouchBarController
    }

    private func makeContext() -> Context {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
        ])
        let team = TeamStore(pokemonStore: store)
        let cycler = EvolutionCycleController(store: store)
        return Context(
            team: team,
            cycler: cycler,
            controller: TouchBarController(
                teamStore: team,
                evolutionCycler: cycler
            )
        )
    }
}
