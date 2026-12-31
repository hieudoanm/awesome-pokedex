import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class GlassEffectTests: XCTestCase {
    func testWrapUsesLiquidGlassWhenAvailable() {
        let content = NSStackView(views: [NSTextField(labelWithString: "Glass")])
        let wrapped = GlassEffect.wrap(content, cornerRadius: 18)
        if #available(macOS 26.0, *) {
            let glass = wrapped as? NSGlassEffectView
            XCTAssertNotNil(glass)
            XCTAssertEqual(glass?.cornerRadius, 18)
            XCTAssertTrue(glass?.contentView === content)
        } else {
            XCTAssertTrue(wrapped is NSVisualEffectView)
        }
    }

    func testWindowBackgroundUsesBehindWindowMaterial() {
        let background = GlassEffect.windowBackground(containing: NSView())
        let effect = background as? NSVisualEffectView
        XCTAssertNotNil(effect)
        XCTAssertEqual(effect?.material, .underWindowBackground)
        XCTAssertEqual(effect?.blendingMode, .behindWindow)
    }
}
