import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class BottomBarControllerTests: XCTestCase {
    func testFrameCentersNativeSizeStripAboveDock() {
        let visible = NSRect(x: 100, y: 74, width: 1400, height: 820)
        let frame = BottomBarController.frame(in: visible, entryCount: 6)
        XCTAssertEqual(frame.width, 604, accuracy: 0.01)
        XCTAssertEqual(frame.height, 96, accuracy: 0.01)
        XCTAssertEqual(frame.midX, visible.midX, accuracy: 0.01)
        XCTAssertEqual(frame.minY, visible.minY, accuracy: 0.01)
    }

    func testShowCreatesTransparentNonactivatingTeamStripPanel() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)))
        let controller = BottomBarController(
            teamStore: context.team,
            evolutionCycler: context.cycler
        )
        controller.show()
        defer { controller.hide() }
        let panel = controller.testPanel
        XCTAssertTrue(controller.isVisible)
        XCTAssertEqual(panel?.level, .statusBar)
        XCTAssertFalse(panel?.canBecomeKey ?? true)
        XCTAssertTrue(panel?.styleMask.contains(.nonactivatingPanel) ?? false)
        XCTAssertFalse(panel?.isOpaque ?? true)
        XCTAssertFalse(panel?.hasShadow ?? true)
        XCTAssertTrue(panel?.contentView === controller.testStripStack)
        XCTAssertEqual(controller.testStripStack.arrangedSubviews.count, 6)
    }

    func testEmptyTeamShowsSixClickablePlaceholders() {
        let context = makeContext()
        let controller = BottomBarController(
            teamStore: context.team,
            evolutionCycler: context.cycler
        )
        controller.show()
        defer { controller.hide() }
        XCTAssertTrue(controller.isVisible)
        XCTAssertEqual(controller.testStripStack.arrangedSubviews.count, 6)
        let first = controller.testStripStack.arrangedSubviews.first as? NSButton
        XCTAssertEqual(first?.toolTip, "Empty slot 1 — choose a Pokémon")
        XCTAssertNotNil(first?.image)
    }

    func testRenderShowsOnlyFilledSlotsAndForwardsSelection() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)), to: 0)
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 4)), to: 2)
        let controller = BottomBarController(
            teamStore: context.team,
            evolutionCycler: context.cycler
        )
        var selected: [Int] = []
        controller.onSelectSlot = { selected.append($0) }
        controller.show()
        defer { controller.hide() }
        XCTAssertEqual(controller.testStripStack.arrangedSubviews.count, 6)
        let buttons = controller.testStripStack.arrangedSubviews.compactMap { $0 as? NSButton }
        XCTAssertEqual(buttons.map(\.tag), [0, 1, 2, 3, 4, 5])
        buttons[2].performClick(nil)
        XCTAssertEqual(selected, [2])
    }

    func testRenderUsesCurrentEvolutionStage() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)))
        let controller = BottomBarController(
            teamStore: context.team,
            evolutionCycler: context.cycler
        )
        controller.show()
        defer { controller.hide() }
        context.cycler.advanceForTesting()
        controller.render()
        let button = controller.testStripStack.arrangedSubviews.first as? NSButton
        XCTAssertEqual(button?.toolTip, "#0002 Ivysaur — edit slot 1")
        XCTAssertEqual(button?.imageScaling, .scaleNone)
        XCTAssertEqual(button?.isBordered, false)
    }

    func testToggleVisibilityAndScreenParameterNotification() {
        let context = makeContext()
        let controller = BottomBarController(
            teamStore: context.team,
            evolutionCycler: context.cycler
        )
        controller.toggleVisibility()
        XCTAssertTrue(controller.isVisible)
        XCTAssertFalse(controller.testPanel?.canBecomeMain ?? true)
        NotificationCenter.default.post(
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
        controller.toggleVisibility()
        XCTAssertFalse(controller.isVisible)
    }

    private struct Context {
        let team: TeamStore
        let cycler: EvolutionCycleController
    }

    private func makeContext() -> Context {
        let store = PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 4, name: "charmander", speciesId: 4, evolutionIds: [4]),
        ])
        return Context(
            team: TeamStore(pokemonStore: store),
            cycler: EvolutionCycleController(store: store)
        )
    }
}
