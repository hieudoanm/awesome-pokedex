import AppKit

@MainActor
enum SpriteIconRenderer {
    private static var touchBarFrameCache: [Int: [NSImage]] = [:]
    private static var menuBarFrameCache: [Int: [NSImage]] = [:]

    static func resizedCopy(of image: NSImage, size: NSSize) -> NSImage {
        let resized = NSImage(size: size, flipped: false) { rect in
            NSGraphicsContext.current?.imageInterpolation = .high
            image.draw(in: rect)
            return true
        }
        resized.isTemplate = false
        return resized
    }

    static func menuBarAnimationFrames(
        for monster: PocketMonster,
        image: NSImage?
    ) -> [NSImage] {
        if let cached = menuBarFrameCache[monster.id] { return cached }
        let frames = animationFrames(
            image: image,
            canvasSize: NSSize(width: 22, height: 22),
            maximumContentSize: 18,
            offsets: [0, -0.5, -1, -0.5, 0, 0.5, 1, 0.5]
        )
        menuBarFrameCache[monster.id] = frames
        return frames
    }

    static func touchBarAnimationFrames(
        for monster: PocketMonster,
        image: NSImage?
    ) -> [NSImage] {
        if let cached = touchBarFrameCache[monster.id] { return cached }
        let frames = animationFrames(
            image: image,
            canvasSize: NSSize(width: 42, height: 30),
            maximumContentSize: 26,
            offsets: [0, -0.8, -1.5, -0.8, 0, 0.8, 1.5, 0.8]
        )
        touchBarFrameCache[monster.id] = frames
        return frames
    }

    private static func animationFrames(
        image: NSImage?,
        canvasSize: NSSize,
        maximumContentSize: CGFloat,
        offsets: [CGFloat]
    ) -> [NSImage] {
        guard let image,
              let cropped = trimmedCGImage(from: image)
        else { return [] }
        let scale = maximumContentSize / CGFloat(max(cropped.width, cropped.height))
        let contentSize = NSSize(
            width: CGFloat(cropped.width) * scale,
            height: CGFloat(cropped.height) * scale
        )
        let content = NSImage(cgImage: cropped, size: contentSize)
        return offsets.map { offset in
            let frame = NSImage(
                size: canvasSize,
                flipped: false
            ) { _ in
                NSGraphicsContext.current?.imageInterpolation = .high
                let rect = NSRect(
                    x: (canvasSize.width - contentSize.width) / 2,
                    y: (canvasSize.height - contentSize.height) / 2 + offset,
                    width: contentSize.width,
                    height: contentSize.height
                )
                content.draw(in: rect)
                return true
            }
            frame.isTemplate = false
            return frame
        }
    }

    private static func trimmedCGImage(from image: NSImage) -> CGImage? {
        guard let cgImage = cgImage(from: image) else { return nil }
        let width = cgImage.width
        let height = cgImage.height
        guard width > 1, height > 1 else { return nil }

        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        var minX = width
        var minY = height
        var maxX = -1
        var maxY = -1

        pixels.withUnsafeMutableBytes { buffer in
            guard let baseAddress = buffer.baseAddress,
                  let context = CGContext(
                      data: baseAddress,
                      width: width,
                      height: height,
                      bitsPerComponent: 8,
                      bytesPerRow: width * 4,
                      space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                  )
            else { return }
            context.clear(CGRect(x: 0, y: 0, width: width, height: height))
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

            for y in 0 ..< height {
                for x in 0 ..< width {
                    let alpha = buffer[(y * width + x) * 4 + 3]
                    guard alpha > 0 else { continue }
                    minX = min(minX, x)
                    minY = min(minY, y)
                    maxX = max(maxX, x)
                    maxY = max(maxY, y)
                }
            }
        }

        guard maxX >= minX, maxY >= minY else { return nil }
        let cropRect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX + 1,
            height: maxY - minY + 1
        )
        return cgImage.cropping(to: cropRect)
    }

    private static func cgImage(from image: NSImage) -> CGImage? {
        var rect = CGRect(origin: .zero, size: image.size)
        return image.cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }
}
