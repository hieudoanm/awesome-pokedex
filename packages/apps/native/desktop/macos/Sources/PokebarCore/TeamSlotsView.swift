import AppKit

@MainActor
public final class TeamSlotsView: NSView {
    public var onSelectSlot: ((Int) -> Void)?

    private let teamStore: TeamStore
    private let evolutionCycler: EvolutionCycleController
    private let stack = NSStackView()

    public init(teamStore: TeamStore, evolutionCycler: EvolutionCycleController) {
        self.teamStore = teamStore
        self.evolutionCycler = evolutionCycler
        super.init(frame: .zero)
        configureView()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    public func render() {
        for view in stack.arrangedSubviews {
            stack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        for index in 0 ..< TeamStore.slotCount {
            stack.addArrangedSubview(makeSlotCard(index: index))
        }
    }

    private func configureView() {
        stack.orientation = .horizontal
        stack.alignment = .centerY
        stack.spacing = 8
        stack.edgeInsets = NSEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    private func makeSlotCard(index: Int) -> TeamSlotCard {
        let monster = teamStore.slots[index]
        let displayed = monster.map { evolutionCycler.displayedMonster(for: $0) }
        return TeamSlotCard(
            slot: index,
            monster: displayed,
            image: displayed.flatMap { teamStore.image(for: $0) },
            isActive: index == teamStore.activeSlotIndex,
            target: self,
            action: #selector(selectSlot(_:))
        )
    }

    @objc private func selectSlot(_ sender: NSButton) {
        onSelectSlot?(sender.tag)
    }

    /// Test seam — internal, exercised through @testable import.
    var testStack: NSStackView { stack }
}
