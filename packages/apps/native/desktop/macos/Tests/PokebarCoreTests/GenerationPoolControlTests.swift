import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class GenerationPoolControlTests: XCTestCase {
    func testDeclaresAllGenerationsAndNineGenerationPoolItems() {
        let control = GenerationPoolControl(selectedGeneration: nil)
        XCTAssertEqual(control.testPopup.numberOfItems, 10)
        XCTAssertEqual(control.testPopup.itemTitle(at: 0), "All Generations")
        XCTAssertEqual(control.testPopup.itemTitle(at: 1), "Generation I · 1–151")
        XCTAssertEqual(control.testPopup.itemTitle(at: 9), "Generation IX · 906+")
        XCTAssertEqual(control.testPopup.indexOfSelectedItem, 0)
    }

    func testInitialGenerationIsSelected() {
        let control = GenerationPoolControl(selectedGeneration: .nine)
        XCTAssertEqual(control.testPopup.indexOfSelectedItem, 9)
    }

    func testSelectionForwardsGenerationOrNilForAll() {
        let control = GenerationPoolControl(selectedGeneration: nil)
        var selections: [PokemonGeneration?] = []
        control.onSelectGeneration = { selections.append($0) }

        control.testPopup.selectItem(at: 2)
        performPopupAction(control)
        control.testPopup.selectItem(at: 0)
        performPopupAction(control)

        XCTAssertEqual(selections.count, 2)
        XCTAssertEqual(selections[0], .two)
        XCTAssertNil(selections[1])
    }

    private func performPopupAction(_ control: GenerationPoolControl) {
        _ = control.testPopup.target?.perform(
            control.testPopup.action,
            with: control.testPopup
        )
    }
}
