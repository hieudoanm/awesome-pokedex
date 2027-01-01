import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class PokemonChooserControllerTests: XCTestCase {
    func testChooserDeclaresNineGenerationGroups() {
        let controller = PokemonChooserController(teamStore: makeTeam())
        XCTAssertEqual(controller.testGenerationPopup.numberOfItems, 9)
        XCTAssertEqual(
            controller.testGenerationPopup.itemTitle(at: 0),
            "Generation I · 1–151"
        )
        XCTAssertEqual(
            controller.testGenerationPopup.itemTitle(at: 8),
            "Generation IX · 906+"
        )
    }

    func testShownChooserContainsOnlyBasePokemonButtons() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        let buttons = flattenButtons(in: controller.testGridStack)
        XCTAssertEqual(buttons.map(\.tag), [1, 4])
        XCTAssertFalse(buttons.map(\.tag).contains(2))
        XCTAssertFalse(buttons.map(\.tag).contains(3))
    }

    func testChoosingPokemonAssignsSlotAndClosesChooser() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 2)
        let buttons = flattenButtons(in: controller.testGridStack)
        buttons.first?.performClick(nil)
        XCTAssertEqual(team.slots[2]?.id, 1)
        XCTAssertEqual(team.activeSlotIndex, 2)
        XCTAssertEqual(controller.testWindow?.isVisible, false)
    }

    func testHideOrdersChooserOutWithoutClosingIt() {
        let controller = PokemonChooserController(teamStore: makeTeam())
        controller.show(for: 0)
        XCTAssertEqual(controller.testWindow?.isVisible, true)
        controller.hide()
        XCTAssertEqual(controller.testWindow?.isVisible, false)
        controller.show(for: 0)
        XCTAssertEqual(controller.testWindow?.isVisible, true)
        controller.testWindow?.close()
    }

    func testGenerationPoolLocksChooserToSelectedGeneration() {
        let team = makeTeam()
        team.selectGenerationFilter(.two)
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        XCTAssertEqual(controller.testGenerationPopup.indexOfSelectedItem, 1)
        XCTAssertFalse(controller.testGenerationPopup.isEnabled)
        XCTAssertEqual(controller.testSearchField.placeholderString, "Search Generation II")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [152])
    }

    func testGenerationPoolRejectsOutsideMonsterSelection() {
        let team = makeTeam()
        team.selectGenerationFilter(.two)
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        let valid = flattenButtons(in: controller.testGridStack).first
        let outside = NSButton()
        outside.tag = 1
        outside.target = valid?.target as? NSObject
        outside.action = valid?.action
        outside.performClick(nil)
        XCTAssertNil(team.slots[0])
        XCTAssertEqual(controller.testWindow?.isVisible, true)
    }

    func testGenerationChangeRebuildsRows() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        controller.testGenerationPopup.selectItem(at: 1)
        _ = controller.testGenerationPopup.target?.perform(
            controller.testGenerationPopup.action,
            with: controller.testGenerationPopup
        )
        var buttons = flattenButtons(in: controller.testGridStack)
        XCTAssertEqual(buttons.map(\.tag), [152])
        controller.renderGridForTesting()
        buttons = flattenButtons(in: controller.testGridStack)
        XCTAssertEqual(buttons.map(\.tag), [152])
    }

    func testAssignedSlotChoosesItsGenerationAndClearRemovesIt() throws {
        let team = makeTeam()
        try team.assign(XCTUnwrap(team.monster(withID: 152)), to: 4)
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 4)
        XCTAssertEqual(controller.testGenerationPopup.indexOfSelectedItem, 1)
        controller.clearSlotForTesting()
        XCTAssertNil(team.slots[4])
        XCTAssertEqual(controller.testWindow?.isVisible, false)
    }

    func testUnknownMonsterSelectionIsIgnored() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        let valid = flattenButtons(in: controller.testGridStack).first
        let invalid = NSButton()
        invalid.tag = 999
        invalid.target = valid?.target as? NSObject
        invalid.action = valid?.action
        invalid.performClick(nil)
        XCTAssertNil(team.slots[0])
        XCTAssertEqual(controller.testWindow?.isVisible, true)
    }

    func testPokemonAppearsInClickableGlassCardWithNameAtBottom() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        let button = flattenButtons(in: controller.testGridStack).first
        let card = button?.superview as? PokemonChooserCard
        XCTAssertNotNil(card)
        XCTAssertEqual(card?.bounds.width, 128)
        XCTAssertEqual(card?.bounds.height, 144)
        XCTAssertEqual(card?.testContentInsets.top, 14)
        XCTAssertEqual(card?.testContentInsets.left, 16)
        XCTAssertEqual(card?.testContentInsets.bottom, 14)
        XCTAssertEqual(card?.testContentInsets.right, 16)
        XCTAssertEqual(card?.testNameLabel.stringValue, "Bulbasaur")
        XCTAssertEqual(card?.testNameLabel.alignment, .center)
        XCTAssertEqual(button?.toolTip, "Choose #0001 Bulbasaur")
        XCTAssertEqual(button?.isBordered, false)
    }

    func testSearchFiltersBasePokemonWithinSelectedGeneration() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        controller.searchForTesting("chiko")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [])
        XCTAssertTrue(controller.testGenerationPopup.isEnabled)
        selectGeneration(at: 1, in: controller)
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [152])
        XCTAssertTrue(controller.testGenerationPopup.isEnabled)
        controller.searchForTesting("")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [152])
    }

    func testSearchMatchesDexNumberAndShowsEmptyState() {
        let team = makeTeam()
        let controller = PokemonChooserController(teamStore: team)
        controller.show(for: 0)
        defer { controller.testWindow?.close() }
        controller.searchForTesting("1")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [1])
        controller.searchForTesting("#0001")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [1])
        selectGeneration(at: 1, in: controller)
        controller.searchForTesting("#0152")
        XCTAssertEqual(flattenButtons(in: controller.testGridStack).map(\.tag), [152])
        controller.searchForTesting("missing")
        XCTAssertTrue(flattenButtons(in: controller.testGridStack).isEmpty)
        let labels = flattenLabels(in: controller.testGridStack)
        XCTAssertEqual(labels.last?.stringValue, "No base Pokémon match this search")
    }

    private func selectGeneration(at index: Int, in controller: PokemonChooserController) {
        controller.testGenerationPopup.selectItem(at: index)
        _ = controller.testGenerationPopup.target?.perform(
            controller.testGenerationPopup.action,
            with: controller.testGenerationPopup
        )
    }

    private func flattenButtons(in view: NSView) -> [NSButton] {
        view.subviews.flatMap { child -> [NSButton] in
            if let button = child as? NSButton { return [button] }
            return flattenButtons(in: child)
        }
    }

    private func flattenLabels(in view: NSView) -> [NSTextField] {
        view.subviews.flatMap { child -> [NSTextField] in
            if let label = child as? NSTextField { return [label] }
            return flattenLabels(in: child)
        }
    }

    private func makeTeam() -> TeamStore {
        TeamStore(pokemonStore: PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 4, name: "charmander", speciesId: 4, evolutionIds: [4]),
            PocketMonster(id: 152, name: "chikorita", speciesId: 152, evolutionIds: [152]),
        ]))
    }
}
