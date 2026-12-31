import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class TouchBarControllerTests: XCTestCase {
    func testTouchBarDeclaresNavigationAndEvolutionItems() {
        let controller = TouchBarController(store: makeStore())
        let touchBar = controller.makeTouchBar()
        XCTAssertEqual(touchBar.defaultItemIdentifiers.count, 6)
        XCTAssertTrue(touchBar.defaultItemIdentifiers.contains(.monsterEvolution))
    }

    func testEvolutionItemUsesHorizontalSpriteStrip() {
        let controller = TouchBarController(store: makeStore())
        let touchBar = controller.makeTouchBar()
        let item = controller.touchBar(touchBar, makeItemForIdentifier: .monsterEvolution)
        let stack = item?.view as? NSStackView
        XCTAssertNotNil(stack)
        XCTAssertEqual(stack?.orientation, .horizontal)
        XCTAssertEqual(stack?.arrangedSubviews.count, 3)
    }

    func testNavigationUpdatesRenderedName() {
        let controller = TouchBarController(store: makeStore())
        controller.render()
        XCTAssertEqual(controller.testNameLabel.stringValue, "#0001 Bulbasaur")
        controller.showNext()
        XCTAssertEqual(controller.testNameLabel.stringValue, "#0002 Ivysaur")
    }

    func testMakeTouchBarCachesInstance() {
        let controller = TouchBarController(store: makeStore())
        XCTAssertTrue(controller.makeTouchBar() === controller.makeTouchBar())
    }

    func testNavigationItemsUseButtonsAndUnknownIdentifierReturnsNil() {
        let controller = TouchBarController(store: makeStore())
        let touchBar = controller.makeTouchBar()
        for (identifier, selector) in [
            (NSTouchBarItem.Identifier.previousMonster, #selector(TouchBarController.showPrevious)),
            (NSTouchBarItem.Identifier.nextMonster, #selector(TouchBarController.showNext)),
            (NSTouchBarItem.Identifier.randomMonster, #selector(TouchBarController.showRandom)),
        ] {
            let item = controller.touchBar(touchBar, makeItemForIdentifier: identifier)
            let button = item?.view as? NSButton
            XCTAssertNotNil(button)
            XCTAssertEqual(button?.action, selector)
            XCTAssertTrue(button?.target === controller)
        }
        let unknown = NSTouchBarItem.Identifier("unknown")
        XCTAssertNil(controller.touchBar(touchBar, makeItemForIdentifier: unknown))
    }

    func testImageNameAndEvolutionItemsUseSharedViews() {
        let controller = TouchBarController(store: makeStore())
        let touchBar = controller.makeTouchBar()
        XCTAssertTrue(
            controller.touchBar(touchBar, makeItemForIdentifier: .monsterImage)?.view
                === controller.testSpriteView
        )
        XCTAssertTrue(
            controller.touchBar(touchBar, makeItemForIdentifier: .monsterName)?.view
                === controller.testNameLabel
        )
        XCTAssertTrue(
            controller.touchBar(touchBar, makeItemForIdentifier: .monsterEvolution)?.view
                === controller.testEvolutionStack
        )
    }

    func testPreviousWrapsAndRandomChangesSelection() {
        let controller = TouchBarController(store: makeStore())
        var notifications = 0
        controller.onChange = { notifications += 1 }
        controller.render()
        controller.showPrevious()
        XCTAssertEqual(controller.testNameLabel.stringValue, "#0003 Venusaur")
        controller.showRandom()
        XCTAssertNotEqual(controller.testNameLabel.stringValue, "#0003 Venusaur")
        XCTAssertEqual(notifications, 2)
    }

    func testSelectingEvolutionSpriteNavigatesToThatStage() {
        let controller = TouchBarController(store: makeStore())
        controller.render()
        let buttons = controller.testEvolutionStack.arrangedSubviews.compactMap { $0 as? NSButton }
        XCTAssertEqual(buttons.count, 3)
        buttons[1].performClick(nil)
        XCTAssertEqual(controller.testNameLabel.stringValue, "#0002 Ivysaur")
        XCTAssertTrue(buttons[1].toolTip?.contains("Ivysaur") == true)
    }

    func testEmptyStoreRendersNoDataState() {
        let controller = TouchBarController(store: PokemonStore(monsters: []))
        controller.render()
        XCTAssertNil(controller.testSpriteView.image)
        XCTAssertEqual(controller.testNameLabel.stringValue, "No data")
    }

    private func makeStore() -> PokemonStore {
        PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur", speciesId: 1, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 2, name: "ivysaur", speciesId: 2, evolutionIds: [1, 2, 3]),
            PocketMonster(id: 3, name: "venusaur", speciesId: 3, evolutionIds: [1, 2, 3]),
        ])
    }
}
