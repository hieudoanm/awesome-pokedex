import AppKit

@MainActor
final class TouchBarTeamStrip: NSStackView {
    var onSelectSlot: ((Int) -> Void)?

    private let teamStore: TeamStore
    private let evolutionCycler: EvolutionCycleController
    private var animators: [FrameAnimationController] = []

    init(teamStore: TeamStore, evolutionCycler: EvolutionCycleController) {
        self.teamStore = teamStore
        self.evolutionCycler = evolutionCycler
        super.init(frame: .zero)
        orientation = .horizontal
        alignment = .centerY
        spacing = 8
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func render() {
        animators.forEach { $0.stop() }
        animators.removeAll()
        for view in arrangedSubviews {
            removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        for slot in 0 ..< TeamStore.slotCount {
            addArrangedSubview(makeSlotButton(slot))
        }
    }

    private func makeSlotButton(_ slot: Int) -> NSButton {
        let button = NSButton()
        button.tag = slot
        button.target = self
        button.action = #selector(selectSlot(_:))
        button.isBordered = slot == teamStore.activeSlotIndex
        button.widthAnchor.constraint(equalToConstant: 44).isActive = true
        button.heightAnchor.constraint(equalToConstant: 30).isActive = true

        guard let baseMonster = teamStore.slots[slot] else {
            configureEmptySlot(button, slot: slot)
            return button
        }

        let displayed = evolutionCycler.displayedMonster(for: baseMonster)
        let image = teamStore.image(for: displayed)
        var frames = SpriteIconRenderer.touchBarAnimationFrames(
            for: displayed,
            image: image
        )
        if frames.isEmpty, let image {
            frames = [
                SpriteIconRenderer.resizedCopy(
                    of: image,
                    size: NSSize(width: 42, height: 30)
                ),
            ]
        }
        let animator = FrameAnimationController { [weak button] frame in
            button?.image = frame
        }
        animator.update(frames: frames)
        animators.append(animator)
        button.toolTip = "\(displayed.dexNumber) \(displayed.displayName) — edit slot \(slot + 1)"
        button.setAccessibilityLabel(
            "\(displayed.dexNumber) \(displayed.displayName), edit team slot \(slot + 1)"
        )
        return button
    }

    private func configureEmptySlot(_ button: NSButton, slot: Int) {
        button.image = SpriteIconRenderer.resizedCopy(
            of: EmptySlotPlaceholder.image,
            size: NSSize(width: 30, height: 28)
        )
        button.toolTip = "Empty slot \(slot + 1) — choose a Pokémon"
        button.setAccessibilityLabel("Empty team slot \(slot + 1), choose a Pokémon")
    }

    @objc private func selectSlot(_ sender: NSButton) {
        onSelectSlot?(sender.tag)
    }

    /// Test seam — internal, exercised through @testable import.
    var testAnimatorCount: Int { animators.count }
}
