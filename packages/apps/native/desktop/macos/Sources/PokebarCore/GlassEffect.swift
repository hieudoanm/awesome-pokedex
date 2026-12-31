import AppKit

@MainActor
public enum GlassEffect {
    public static func wrap(
        _ contentView: NSView,
        cornerRadius: CGFloat,
        tintColor: NSColor? = nil,
        interactive: Bool = false
    ) -> NSView {
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView()
            glass.style = .regular
            glass.cornerRadius = cornerRadius
            glass.tintColor = tintColor
            if #available(macOS 27.0, *) {
                glass.effectIsInteractive = interactive
            }
            glass.contentView = contentView
            return glass
        }

        let fallback = NSVisualEffectView()
        fallback.material = .popover
        fallback.blendingMode = .withinWindow
        fallback.state = .active
        fallback.wantsLayer = true
        fallback.layer?.cornerRadius = cornerRadius
        fallback.layer?.masksToBounds = true
        contentView.translatesAutoresizingMaskIntoConstraints = false
        fallback.addSubview(contentView)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: fallback.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: fallback.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: fallback.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: fallback.bottomAnchor),
        ])
        return fallback
    }

    public static func windowBackground(containing contentView: NSView) -> NSView {
        let background = NSVisualEffectView()
        background.material = .underWindowBackground
        background.blendingMode = .behindWindow
        background.state = .active
        contentView.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(contentView)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: background.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: background.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: background.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: background.bottomAnchor),
        ])
        return background
    }
}
