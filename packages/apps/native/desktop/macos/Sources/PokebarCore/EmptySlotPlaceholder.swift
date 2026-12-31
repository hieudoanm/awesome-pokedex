import AppKit

@MainActor
enum EmptySlotPlaceholder {
    static let image: NSImage = {
        let image = NSImage(size: NSSize(width: 96, height: 96))
        image.lockFocus()
        let color = NSColor.white.withAlphaComponent(0.42)
        color.setStroke()
        let circle = NSBezierPath(
            ovalIn: NSRect(x: 25, y: 25, width: 46, height: 46)
        )
        circle.lineWidth = 3
        circle.setLineDash([5, 4], count: 2, phase: 0)
        circle.stroke()
        let plus = NSBezierPath()
        plus.lineWidth = 4
        plus.lineCapStyle = .round
        plus.move(to: NSPoint(x: 37, y: 48))
        plus.line(to: NSPoint(x: 59, y: 48))
        plus.move(to: NSPoint(x: 48, y: 37))
        plus.line(to: NSPoint(x: 48, y: 59))
        plus.stroke()
        image.unlockFocus()
        return image
    }()
}
