import AppKit

@MainActor
final class TeamSlotCard: NSView {
    let button: NSButton
    private let imageView = NSImageView()
    private let nameLabel = NSTextField(labelWithString: "")
    private let isActiveSlot: Bool
    private var trackingArea: NSTrackingArea?
    private let contentInsets = NSEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)

    init(
        slot: Int,
        monster: PocketMonster?,
        image: NSImage?,
        isActive: Bool,
        target: AnyObject,
        action: Selector
    ) {
        button = NSButton()
        isActiveSlot = isActive
        super.init(frame: NSRect(x: 0, y: 0, width: 128, height: 144))
        configureCard(slot: slot, monster: monster, image: image)
        configureButton(slot: slot, monster: monster, target: target, action: action)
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
        layer?.borderWidth = isActiveSlot ? 2 : 1.5
        layer?.borderColor = NSColor.controlAccentColor.withAlphaComponent(0.75).cgColor
    }

    override func mouseExited(with _: NSEvent) {
        applyInactiveBorder()
    }

    private func configureCard(slot: Int, monster: PocketMonster?, image: NSImage?) {
        wantsLayer = true
        layer?.cornerRadius = 14
        widthAnchor.constraint(equalToConstant: 128).isActive = true
        heightAnchor.constraint(equalToConstant: 144).isActive = true
        applyInactiveBorder()

        imageView.image = monster == nil ? EmptySlotPlaceholder.image : image
        imageView.imageScaling = .scaleNone
        imageView.widthAnchor.constraint(equalToConstant: 96).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 96).isActive = true

        nameLabel.stringValue = monster?.displayName ?? "Slot \(slot + 1)"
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

        let tint = monster == nil
            ? NSColor.systemGray.withAlphaComponent(0.08)
            : NSColor.systemCyan.withAlphaComponent(0.10)
        let glass = GlassEffect.wrap(content, cornerRadius: 14, tintColor: tint, interactive: true)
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
        slot: Int,
        monster: PocketMonster?,
        target: AnyObject,
        action: Selector
    ) {
        button.title = ""
        button.isBordered = false
        button.tag = slot
        button.target = target
        button.action = action
        button.toolTip = monster.map {
            "\($0.dexNumber) \($0.displayName) · edit slot \(slot + 1)"
        } ?? "Empty slot \(slot + 1) — choose a Pokémon"
        button.setAccessibilityLabel(button.toolTip)
        button.translatesAutoresizingMaskIntoConstraints = false
        addSubview(button)
        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: topAnchor),
            button.leadingAnchor.constraint(equalTo: leadingAnchor),
            button.trailingAnchor.constraint(equalTo: trailingAnchor),
            button.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    private func applyInactiveBorder() {
        layer?.borderWidth = isActiveSlot ? 2 : 0
        layer?.borderColor = isActiveSlot
            ? NSColor.controlAccentColor.withAlphaComponent(0.8).cgColor
            : nil
    }

    // Test seams — internal, exercised through @testable import.
    var testImageView: NSImageView { imageView }
    var testNameLabel: NSTextField { nameLabel }
    var testContentInsets: NSEdgeInsets { contentInsets }
}
