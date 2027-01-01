import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class SpriteIconRendererTests: XCTestCase {
    func testTouchBarAnimationFramesUseFixedCanvasAndDistinctPositions() throws {
        let image = try makeImageWithOpaqueCenter()
        let monster = PocketMonster(id: 98766, name: "frametest")
        let frames = SpriteIconRenderer.touchBarAnimationFrames(
            for: monster,
            image: image
        )
        XCTAssertEqual(frames.count, 8)
        XCTAssertTrue(frames.allSatisfy { $0.size == NSSize(width: 42, height: 30) })
        XCTAssertNotEqual(frames[0].tiffRepresentation, frames[2].tiffRepresentation)
    }

    func testMenuBarAnimationFramesUseSquareCanvasAndDistinctPositions() throws {
        let image = try makeImageWithOpaqueCenter()
        let monster = PocketMonster(id: 98768, name: "menutest")
        let frames = SpriteIconRenderer.menuBarAnimationFrames(
            for: monster,
            image: image
        )
        XCTAssertEqual(frames.count, 8)
        XCTAssertTrue(frames.allSatisfy { $0.size == NSSize(width: 22, height: 22) })
        XCTAssertNotEqual(frames[0].tiffRepresentation, frames[2].tiffRepresentation)
    }

    func testResizedCopyUsesRequestedDimensions() throws {
        let image = try makeImageWithOpaqueCenter()
        let resized = SpriteIconRenderer.resizedCopy(
            of: image,
            size: NSSize(width: 24, height: 24)
        )
        XCTAssertEqual(resized.size, NSSize(width: 24, height: 24))
        XCTAssertNotNil(resized.tiffRepresentation)
    }

    func testTouchBarAnimationFramesAreEmptyWithoutDecodableImage() {
        let monster = PocketMonster(id: 98767, name: "emptytest")
        XCTAssertTrue(SpriteIconRenderer.touchBarAnimationFrames(for: monster, image: nil).isEmpty)
    }

    private func makeImageWithOpaqueCenter() throws -> NSImage {
        let width = 8
        let height = 8
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        for y in 3 ..< 5 {
            for x in 2 ..< 6 {
                let offset = (y * width + x) * 4
                pixels[offset] = 255
                pixels[offset + 1] = 255
                pixels[offset + 2] = 255
                pixels[offset + 3] = 255
            }
        }
        let cgImage = try pixels.withUnsafeMutableBytes { buffer -> CGImage in
            let baseAddress = try XCTUnwrap(buffer.baseAddress)
            let context = try XCTUnwrap(CGContext(
                data: baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            return try XCTUnwrap(context.makeImage())
        }
        return NSImage(cgImage: cgImage, size: NSSize(width: width, height: height))
    }
}
