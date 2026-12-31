import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class FrameAnimationControllerTests: XCTestCase {
    func testUpdateAppliesFirstFrameImmediately() {
        var applied: [NSSize] = []
        let controller = FrameAnimationController { image in
            applied.append(image.size)
        }
        controller.update(frames: [NSImage(size: NSSize(width: 11, height: 13))])
        XCTAssertEqual(applied, [NSSize(width: 11, height: 13)])
        controller.stop()
    }

    func testAnimationAdvancesToLaterFrames() async throws {
        try XCTSkipIf(NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
        var applied: [NSSize] = []
        let controller = FrameAnimationController(frameInterval: 0.01) { image in
            applied.append(image.size)
        }
        controller.update(frames: [
            NSImage(size: NSSize(width: 11, height: 13)),
            NSImage(size: NSSize(width: 17, height: 19)),
        ])
        try await Task.sleep(nanoseconds: 35_000_000)
        controller.stop()
        XCTAssertTrue(applied.contains(NSSize(width: 17, height: 19)))
    }
}
