import AppKit

@MainActor
final class PokemonChooserCard: NSView {
    let button: NSButton
    private let nameLabel = NSTextField(labelWithString: "")
    private var trackingArea: NSTrackingArea?
    private let contentInsets = NSEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)

    init(
        monster: PocketMonster,
        image: NSImage?,
        target: AnyObject,
        action: Selector
    ) {
        button = NSButton()
        super.init(frame: NSRect(x: 0, y: 0, width: 128, height: 144))
        configureCard(monster: monster, image: image)
        configureButton(monster: monster, target: target, action: action)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea { removeTrackingArea(trackingArea) }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with _: NSEvent) {
        layer?.borderWidth = 1.5
        layer?.borderColor = NSColor.controlAccentColor.withAlphaComponent(0.75).cgColor
    }

    override func mouseExited(with _: NSEvent) {
        layer?.borderWidth = 0
    }

    private func configureCard(monster: PocketMonster, image: NSImage?) {
        wantsLayer = true
        layer?.cornerRadius = 14
        widthAnchor.constraint(equalToConstant: 128).isActive = true
        heightAnchor.constraint(equalToConstant: 144).isActive = true

        let imageView = NSImageView()
        imageView.image = image
        imageView.imageScaling = .scaleNone
        imageView.widthAnchor.constraint(equalToConstant: 96).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 96).isActive = true

        nameLabel.stringValue = monster.displayName
        nameLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        nameLabel.alignment = .center
        nameLabel.lineBreakMode = .byTruncatingTail
        nameLabel.maximumNumberOfLines = 1

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .vertical)
        let content = NSStackView(views: [imageView, spacer, nameLabel])
        content.orientation = .vertical
        content.alignment = .centerX
        content.spacing = 3
        content.edgeInsets = contentInsets
        content.widthAnchor.constraint(equalToConstant: 128).isActive = true
        content.heightAnchor.constraint(equalToConstant: 144).isActive = true

        let glass = GlassEffect.wrap(
            content,
            cornerRadius: 14,
            tintColor: NSColor.systemCyan.withAlphaComponent(0.08),
            interactive: true
        )
        glass.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glass)
        NSLayoutConstraint.activate([
            glass.topAnchor.constraint(equalTo: topAnchor),
            glass.leadingAnchor.constraint(equalTo: leadingAnchor),
            glass.trailingAnchor.constraint(equalTo: trailingAnchor),
            glass.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    private func configureButton(
        monster: PocketMonster,
        target: AnyObject,
        action: Selector
    ) {
        button.title = ""
        button.isBordered = false
        button.tag = monster.id
        button.target = target
        button.action = action
        button.toolTip = "Choose \(monster.dexNumber) \(monster.displayName)"
        button.setAccessibilityLabel(
            "Choose \(monster.dexNumber) \(monster.displayName)"
        )
        button.translatesAutoresizingMaskIntoConstraints = false
        addSubview(button)
        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: topAnchor),
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    /// Test seams — internal, exercised through @testable import.
    var testNameLabel: NSTextField { nameLabel }
    var testContentInsets: NSEdgeInsets { contentInsets }
}
