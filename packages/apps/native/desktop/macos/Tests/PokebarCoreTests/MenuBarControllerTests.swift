import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class MenuBarControllerTests: XCTestCase {
    func testShowCreatesStatusItemWithExpectedMenu() {
        let controller = makeContext().controller
        controller.show()
        defer { controller.hide() }

        XCTAssertNotNil(controller.testStatusItem)
        XCTAssertTrue(controller.testStatusItem?.menu === controller.testMenu)
        XCTAssertEqual(controller.testMenu.items.count, 4)
        XCTAssertEqual(controller.testMenu.items[0].title, "Show Team Builder")
        XCTAssertEqual(controller.testMenu.items[1].title, "Hide Bottom Bar")
        XCTAssertTrue(controller.testMenu.items[2].isSeparatorItem)
        XCTAssertEqual(controller.testMenu.items[3].title, "Quit Pokebar")
    }

    func testMenuActionsForwardCallbacksAndBottomBarTitleUpdates() {
        let controller = makeContext().controller
        controller.show()
        defer { controller.hide() }
        var shown = 0
        var toggled = 0
        var quit = 0
        controller.onShowTeamBuilder = { shown += 1 }
        controller.onToggleBottomBar = { toggled += 1 }
        controller.onQuit = { quit += 1 }

        controller.showTeamBuilder()
        controller.toggleBottomBar()
        controller.quitApplication()
        controller.setBottomBarVisible(false)

        XCTAssertEqual(shown, 1)
        XCTAssertEqual(toggled, 1)
        XCTAssertEqual(quit, 1)
        XCTAssertEqual(controller.testToggleBottomBarItem?.title, "Show Bottom Bar")
    }

    func testRenderUsesActiveSlotAndCurrentEvolutionStage() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)))
        context.controller.show()
        defer { context.controller.hide() }

        XCTAssertEqual(
            context.controller.testStatusItem?.button?.toolTip,
            "Pokebar — slot 1 #0001 Bulbasaur"
        )
        XCTAssertNotNil(context.controller.testStatusItem?.button?.image)

        context.cycler.advanceForTesting()
        context.controller.render()
        XCTAssertEqual(
            context.controller.testStatusItem?.button?.toolTip,
            "Pokebar — slot 1 #0002 Ivysaur"
        )
    }

    func testRenderFallsBackToFirstFilledSlotWhenActiveSlotIsEmpty() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)), to: 2)
        context.team.selectSlot(0)
        context.controller.show()
        defer { context.controller.hide() }

        XCTAssertEqual(
            context.controller.testStatusItem?.button?.toolTip,
            "Pokebar — slot 3 #0001 Bulbasaur"
        )
    }

    func testEmptyTeamUsesPlaceholderStateAndHideRemovesStatusItem() {
        let controller = makeContext().controller
        controller.show()
        XCTAssertEqual(controller.testStatusItem?.button?.toolTip, "Pokebar — empty team")
        XCTAssertNotNil(controller.testStatusItem?.button?.image)
        controller.hide()
        XCTAssertNil(controller.testStatusItem)
    }

    private struct Context {
        let team: TeamStore
        let cycler: EvolutionCycleController
        let controller: MenuBarController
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
            controller: MenuBarController(
                teamStore: team,
                evolutionCycler: cycler
            )
        )
    }
}
