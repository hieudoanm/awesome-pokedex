import AppKit

@MainActor
public final class TouchBarWindow: NSWindow {
    public var touchBarProvider: TouchBarController?

    override public init(
        contentRect: NSRect,
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }

    override public func makeTouchBar() -> NSTouchBar? {
        touchBarProvider?.makeTouchBar()
    }
}
