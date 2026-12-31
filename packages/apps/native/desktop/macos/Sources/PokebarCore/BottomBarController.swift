import AppKit

private final class BottomBarPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

@MainActor
public final class BottomBarController: NSObject {
    public var onSelectSlot: ((Int) -> Void)?

    private let teamStore: TeamStore
    private let evolutionCycler: EvolutionCycleController
    private var panel: BottomBarPanel?
    private let stripStack = NSStackView()
    private var animators: [SpriteAnimator] = []
    private var shouldShow = false

    public init(teamStore: TeamStore, evolutionCycler: EvolutionCycleController) {
        self.teamStore = teamStore
        self.evolutionCycler = evolutionCycler
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersDidChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    public var isVisible: Bool {
        panel?.isVisible ?? false
    }

    public func show() {
        shouldShow = true
        let panel = panel ?? makePanel()
        self.panel = panel
        render()
    }

    public func hide() {
        shouldShow = false
        panel?.orderOut(nil)
    }

    public func toggleVisibility() {
        isVisible ? hide() : show()
    }

    public func render() {
        guard let panel else { return }
        clearStrip()
        for slot in 0 ..< TeamStore.slotCount {
            guard let baseMonster = teamStore.slots[slot] else {
                stripStack.addArrangedSubview(makePlaceholderButton(slot: slot))
                continue
            }
            let displayed = evolutionCycler.displayedMonster(for: baseMonster)
            let button = makeMonsterButton(slot: slot, monster: displayed)
            stripStack.addArrangedSubview(button)
            let animator = SpriteAnimator(view: button)
            animator.startIdleAnimation()
            animator.playSelectionAnimation()
            animators.append(animator)
        }

        position(panel, entryCount: TeamStore.slotCount)
        if shouldShow { panel.orderFrontRegardless() }
    }

    static func frame(in visibleFrame: NSRect, entryCount: Int) -> NSRect {
        let count = max(1, entryCount)
        let width = CGFloat(count * 96 + max(0, count - 1) * 4 + 8)
        return NSRect(
            x: visibleFrame.midX - width / 2,
            y: visibleFrame.minY,
            width: width,
            height: 96
        )
    }

    private func makePanel() -> BottomBarPanel {
        let panel = BottomBarPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .ignoresCycle,
        ]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isReleasedWhenClosed = false
        panel.contentView = makeContentView()
        return panel
    }

    private func makeContentView() -> NSView {
        stripStack.orientation = .horizontal
        stripStack.alignment = .bottom
        stripStack.spacing = 4
        stripStack.edgeInsets = NSEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        return stripStack
    }

    private func makePlaceholderButton(slot: Int) -> NSButton {
        let button = NSButton()
        button.isBordered = false
        button.image = EmptySlotPlaceholder.image
        button.imageScaling = .scaleNone
        button.target = self
        button.action = #selector(selectSlot(_:))
        button.tag = slot
        button.toolTip = "Empty slot \(slot + 1) — choose a Pokémon"
        button.setAccessibilityLabel("Empty team slot \(slot + 1), choose a Pokémon")
        button.widthAnchor.constraint(equalToConstant: 96).isActive = true
        button.heightAnchor.constraint(equalToConstant: 96).isActive = true
        return button
    }

    private func makeMonsterButton(slot: Int, monster: PocketMonster) -> NSButton {
        let button = NSButton()
        button.isBordered = false
        button.image = teamStore.image(for: monster)
        button.imageScaling = .scaleNone
        button.target = self
        button.action = #selector(selectSlot(_:))
        button.tag = slot
        button.toolTip = "\(monster.dexNumber) \(monster.displayName) — edit slot \(slot + 1)"
        button.setAccessibilityLabel(
            "\(monster.dexNumber) \(monster.displayName), edit team slot \(slot + 1)"
        )
        button.widthAnchor.constraint(equalToConstant: 96).isActive = true
        button.heightAnchor.constraint(equalToConstant: 96).isActive = true
        return button
    }

    private func clearStrip() {
        animators.forEach { $0.stop() }
        animators.removeAll()
        for view in stripStack.arrangedSubviews {
            stripStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    private func position(_ panel: NSPanel, entryCount: Int) {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        panel.setFrame(
            Self.frame(in: screen.visibleFrame, entryCount: entryCount),
            display: true
        )
    }

    @objc private func selectSlot(_ sender: NSButton) {
        onSelectSlot?(sender.tag)
    }

    @objc private func screenParametersDidChange() {
        guard let panel, panel.isVisible else { return }
        position(panel, entryCount: TeamStore.slotCount)
    }

    // Test seams — internal, exercised through @testable import.
    var testPanel: NSWindow? { panel }
    var testStripStack: NSStackView { stripStack }
}
