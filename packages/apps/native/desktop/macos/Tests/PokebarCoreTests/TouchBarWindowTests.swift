import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class TouchBarWindowTests: XCTestCase {
    func testMakeTouchBarDelegatesToProvider() {
        let controller = TouchBarController(store: PokemonStore(monsters: [
            PocketMonster(id: 1, name: "bulbasaur"),
        ]))
        let window = TouchBarWindow(
            contentRect: NSRect(x: 0, y: 0, width: 100, height: 100),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        window.touchBarProvider = controller
        XCTAssertTrue(window.makeTouchBar() === controller.makeTouchBar())
    }

    func testMakeTouchBarIsNilWithoutProvider() {
        let window = TouchBarWindow(
            contentRect: NSRect(x: 0, y: 0, width: 100, height: 100),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        XCTAssertNil(window.makeTouchBar())
    }
}
