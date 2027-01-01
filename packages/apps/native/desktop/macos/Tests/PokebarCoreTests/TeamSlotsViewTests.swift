import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class TeamSlotsViewTests: XCTestCase {
    func testRenderCreatesSixClickableSlotCards() {
        let context = makeContext()
        let view = TeamSlotsView(teamStore: context.team, evolutionCycler: context.cycler)
        view.render()
        XCTAssertEqual(view.testStack.arrangedSubviews.count, 6)
        let first = view.testStack.arrangedSubviews.first as? TeamSlotCard
        XCTAssertNotNil(first)
        XCTAssertEqual(first?.testNameLabel.stringValue, "Slot 1")
        XCTAssertEqual(first?.testNameLabel.alignment, .center)
        XCTAssertEqual(first?.bounds.width, 128)
        XCTAssertEqual(first?.bounds.height, 144)
        XCTAssertEqual(first?.testContentInsets.top, 14)
        XCTAssertEqual(first?.testContentInsets.left, 16)
        XCTAssertEqual(first?.testContentInsets.bottom, 14)
        XCTAssertEqual(first?.testContentInsets.right, 16)
        XCTAssertEqual(first?.testImageView.imageScaling, .scaleNone)
        XCTAssertNotNil(first?.testImageView.image)
        XCTAssertEqual(first?.button.isBordered, false)
        XCTAssertEqual(first?.button.toolTip, "Empty slot 1 — choose a Pokémon")
        XCTAssertEqual(first?.layer?.borderWidth, 2)
        first?.updateTrackingAreas()
        first?.updateTrackingAreas()
    }

    func testClickingSlotCardForwardsIndex() {
        let context = makeContext()
        let view = TeamSlotsView(teamStore: context.team, evolutionCycler: context.cycler)
        var selected: [Int] = []
        view.onSelectSlot = { selected.append($0) }
        view.render()
        let fourth = view.testStack.arrangedSubviews[3] as? TeamSlotCard
        fourth?.button.performClick(nil)
        XCTAssertEqual(selected, [3])
    }

    func testAssignedSlotUsesCurrentEvolutionStage() throws {
        let context = makeContext()
        try context.team.assign(XCTUnwrap(context.team.monster(withID: 1)))
        let view = TeamSlotsView(teamStore: context.team, evolutionCycler: context.cycler)
        context.cycler.advanceForTesting()
        view.render()
        let first = view.testStack.arrangedSubviews.first as? TeamSlotCard
        XCTAssertEqual(first?.testNameLabel.stringValue, "Ivysaur")
        XCTAssertEqual(first?.button.toolTip, "#0002 Ivysaur · edit slot 1")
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
        ])
        return Context(
            team: TeamStore(pokemonStore: store),
            cycler: EvolutionCycleController(store: store)
        )
    }
}
