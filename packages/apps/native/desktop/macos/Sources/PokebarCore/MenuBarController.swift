import AppKit

@MainActor
public final class MenuBarController: NSObject {
    public var onShowTeamBuilder: (() -> Void)?
    public var onToggleBottomBar: (() -> Void)?
    public var onQuit: (() -> Void)?

    private let teamStore: TeamStore
    private let evolutionCycler: EvolutionCycleController
    private let statusBar: NSStatusBar
    private let menu = NSMenu()
    private var statusItem: NSStatusItem?
    private var toggleBottomBarItem: NSMenuItem?
    private lazy var spriteAnimationController = FrameAnimationController {
        [weak self] image in
        self?.statusItem?.button?.image = image
    }

    public init(
        teamStore: TeamStore,
        evolutionCycler: EvolutionCycleController,
        statusBar: NSStatusBar = .system
    ) {
        self.teamStore = teamStore
        self.evolutionCycler = evolutionCycler
        self.statusBar = statusBar
        super.init()
        configureMenu()
    }

    public func show() {
        if statusItem == nil {
            statusItem = statusBar.statusItem(withLength: NSStatusItem.squareLength)
        }
        statusItem?.menu = menu
        statusItem?.button?.imageScaling = .scaleProportionallyUpOrDown
        render()
    }

    public func hide() {
        spriteAnimationController.stop()
        if let statusItem {
            statusBar.removeStatusItem(statusItem)
        }
        statusItem = nil
    }

    public func render() {
        guard let statusItem else { return }
        guard let representative = representativeSlot() else {
            spriteAnimationController.update(frames: [placeholderImage()])
            statusItem.button?.toolTip = "Pokebar — empty team"
            statusItem.button?.setAccessibilityLabel("Pokebar, empty team")
            return
        }

        let displayed = evolutionCycler.displayedMonster(for: representative.monster)
        let image = teamStore.image(for: displayed)
        var frames = SpriteIconRenderer.menuBarAnimationFrames(
            for: displayed,
            image: image
        )
        if frames.isEmpty, let image {
            frames = [
                SpriteIconRenderer.resizedCopy(
                    of: image,
                    size: NSSize(width: 22, height: 22)
                ),
            ]
        }
        if frames.isEmpty { frames = [placeholderImage()] }
        spriteAnimationController.update(frames: frames)
        statusItem.button?.toolTip =
            "Pokebar — slot \(representative.index + 1) \(displayed.dexNumber) \(displayed.displayName)"
        statusItem.button?.setAccessibilityLabel(
            "Pokebar, slot \(representative.index + 1), \(displayed.displayName)"
        )
    }

    public func setBottomBarVisible(_ visible: Bool) {
        toggleBottomBarItem?.title = visible ? "Hide Bottom Bar" : "Show Bottom Bar"
    }

    @objc func showTeamBuilder() {
        onShowTeamBuilder?()
    }

    @objc func toggleBottomBar() {
        onToggleBottomBar?()
    }

    @objc func quitApplication() {
        onQuit?()
    }

    private func representativeSlot() -> (index: Int, monster: PocketMonster)? {
        if let activeMonster = teamStore.activeMonster {
            return (teamStore.activeSlotIndex, activeMonster)
        }
        for (index, monster) in teamStore.slots.enumerated() {
            if let monster { return (index, monster) }
        }
        return nil
    }

    private func placeholderImage() -> NSImage {
        let image = SpriteIconRenderer.resizedCopy(
            of: EmptySlotPlaceholder.image,
            size: NSSize(width: 22, height: 22)
        )
        image.isTemplate = true
        return image
    }

    private func configureMenu() {
        menu.autoenablesItems = false
        let showItem = NSMenuItem(
            title: "Show Team Builder",
            action: #selector(showTeamBuilder),
            keyEquivalent: ""
        )
        showItem.target = self
        menu.addItem(showItem)

        let toggleItem = NSMenuItem(
            title: "Hide Bottom Bar",
            action: #selector(toggleBottomBar),
            keyEquivalent: ""
        )
        toggleItem.target = self
        menu.addItem(toggleItem)
        toggleBottomBarItem = toggleItem

        menu.addItem(.separator())
        let quitItem = NSMenuItem(
            title: "Quit Pokebar",
            action: #selector(quitApplication),
            keyEquivalent: ""
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    // Test seams — internal, exercised through @testable import.
    var testStatusItem: NSStatusItem? { statusItem }
    var testMenu: NSMenu { menu }
    var testToggleBottomBarItem: NSMenuItem? { toggleBottomBarItem }
}
