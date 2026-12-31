import AppKit

@MainActor
public final class TouchBarController: NSObject, NSTouchBarDelegate {
    public typealias ChangeHandler = () -> Void
    public var onChange: ChangeHandler?

    private let store: PokemonStore
    private var cachedTouchBar: NSTouchBar?
    private let spriteView = NSImageView()
    private let nameLabel = NSTextField(labelWithString: "")
    private let evolutionStack = NSStackView()
    private lazy var spriteAnimationController = FrameAnimationController {
        [spriteView] image in spriteView.image = image
    }

    public init(store: PokemonStore) {
        self.store = store
        super.init()
        configureViews()
    }

    public func makeTouchBar() -> NSTouchBar {
        if let cachedTouchBar { return cachedTouchBar }
        let touchBar = NSTouchBar()
        touchBar.delegate = self
        touchBar.defaultItemIdentifiers = [
            .previousMonster,
            .monsterImage,
            .monsterName,
            .monsterEvolution,
            .nextMonster,
            .randomMonster,
        ]
        cachedTouchBar = touchBar
        debugTouchBar("makeTouchBar created \(touchBar.defaultItemIdentifiers.count) default items")
        render()
        return touchBar
    }

    public func touchBar(
        _: NSTouchBar,
        makeItemForIdentifier identifier: NSTouchBarItem.Identifier
    ) -> NSTouchBarItem? {
        debugTouchBar("makeItemForIdentifier \(identifier.rawValue)")
        switch identifier {
        case .previousMonster:
            return buttonItem(
                identifier,
                symbol: "chevron.left",
                title: "Previous",
                action: #selector(showPrevious)
            )
        case .monsterImage:
            let item = NSCustomTouchBarItem(identifier: identifier)
            item.view = spriteView
            return item
        case .monsterName:
            let item = NSCustomTouchBarItem(identifier: identifier)
            item.view = nameLabel
            return item
        case .monsterEvolution:
            let item = NSCustomTouchBarItem(identifier: identifier)
            item.view = evolutionStack
            return item
        case .nextMonster:
            return buttonItem(
                identifier,
                symbol: "chevron.right",
                title: "Next",
                action: #selector(showNext)
            )
        case .randomMonster:
            return buttonItem(
                identifier,
                symbol: "shuffle",
                title: "Random",
                action: #selector(showRandom)
            )
        default:
            return nil
        }
    }

    @objc public func showPrevious() {
        store.showPrevious()
        render()
        onChange?()
    }

    @objc public func showNext() {
        store.showNext()
        render()
        onChange?()
    }

    @objc public func showRandom() {
        store.showRandom()
        render()
        onChange?()
    }

    public func render() {
        guard let monster = store.current else {
            spriteAnimationController.update(frames: [])
            spriteView.image = nil
            nameLabel.stringValue = "No data"
            return
        }
        let image = store.image(for: monster)
        let frames = SpriteIconRenderer.touchBarAnimationFrames(
            for: monster,
            image: image
        )
        spriteAnimationController.update(
            frames: frames.isEmpty ? image.map { [$0] } ?? [] : frames
        )
        spriteView.toolTip = "\(monster.dexNumber) \(monster.displayName)"
        nameLabel.stringValue = "\(monster.dexNumber) \(monster.displayName)"
        renderEvolutionChain()
    }

    @objc private func selectEvolution(_ sender: NSButton) {
        store.showMonster(id: sender.tag)
        render()
        onChange?()
    }

    private func renderEvolutionChain() {
        for view in evolutionStack.arrangedSubviews {
            evolutionStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        for evolution in store.currentEvolutionChain {
            let image = store.image(for: evolution)?.copy() as? NSImage
            image?.size = NSSize(width: 24, height: 24)
            let button = NSButton()
            button.image = image
            button.isBordered = evolution.id == store.current?.id
            button.tag = evolution.id
            button.target = self
            button.action = #selector(selectEvolution(_:))
            button.toolTip = "\(evolution.dexNumber) \(evolution.displayName)"
            button.widthAnchor.constraint(equalToConstant: 28).isActive = true
            button.heightAnchor.constraint(equalToConstant: 28).isActive = true
            evolutionStack.addArrangedSubview(button)
        }
    }

    private func debugTouchBar(_ message: String) {
        guard ProcessInfo.processInfo.environment["POKEDEX_TOUCHBAR_DEBUG"] == "1"
        else { return }
        FileHandle.standardError.write(Data("touchbar-debug: \(message)\n".utf8))
    }

    // Test seams — internal, exercised through @testable import.
    var testSpriteView: NSImageView { spriteView }
    var testNameLabel: NSTextField { nameLabel }
    var testEvolutionStack: NSStackView { evolutionStack }

    private func configureViews() {
        spriteView.imageScaling = .scaleProportionallyUpOrDown
        spriteView.frame = NSRect(x: 0, y: 0, width: 42, height: 30)
        spriteView.widthAnchor.constraint(equalToConstant: 42).isActive = true
        spriteView.heightAnchor.constraint(equalToConstant: 30).isActive = true

        nameLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        nameLabel.textColor = .white
        nameLabel.lineBreakMode = .byTruncatingTail
        nameLabel.widthAnchor.constraint(equalToConstant: 112).isActive = true

        evolutionStack.orientation = .horizontal
        evolutionStack.alignment = .centerY
        evolutionStack.spacing = 2
    }

    private func buttonItem(
        _ identifier: NSTouchBarItem.Identifier,
        symbol: String,
        title: String,
        action: Selector
    ) -> NSCustomTouchBarItem {
        let item = NSCustomTouchBarItem(identifier: identifier)
        let button = if let image = NSImage(
            systemSymbolName: symbol,
            accessibilityDescription: title
        ) {
            NSButton(image: image, target: self, action: action)
        } else {
            NSButton(title: title, target: self, action: action)
        }
        button.widthAnchor.constraint(equalToConstant: 34).isActive = true
        item.view = button
        return item
    }
}
