import AppKit

@MainActor
public final class TouchBarController: NSObject, NSTouchBarDelegate {
    public var onSelectSlot: ((Int) -> Void)? {
        get { teamStrip.onSelectSlot }
        set { teamStrip.onSelectSlot = newValue }
    }

    private var cachedTouchBar: NSTouchBar?
    private let teamStrip: TouchBarTeamStrip

    public init(teamStore: TeamStore, evolutionCycler: EvolutionCycleController) {
        teamStrip = TouchBarTeamStrip(
            teamStore: teamStore,
            evolutionCycler: evolutionCycler
        )
        super.init()
    }

    public func makeTouchBar() -> NSTouchBar {
        if let cachedTouchBar { return cachedTouchBar }
        let touchBar = NSTouchBar()
        touchBar.delegate = self
        touchBar.defaultItemIdentifiers = [.monsterTeam]
        cachedTouchBar = touchBar
        debugTouchBar("makeTouchBar created team-only Touch Bar")
        render()
        return touchBar
    }

    public func touchBar(
        _: NSTouchBar,
        makeItemForIdentifier identifier: NSTouchBarItem.Identifier
    ) -> NSTouchBarItem? {
        debugTouchBar("makeItemForIdentifier \(identifier.rawValue)")
        guard identifier == .monsterTeam else { return nil }
        let item = NSCustomTouchBarItem(identifier: identifier)
        item.view = teamStrip
        return item
    }

    public func render() {
        teamStrip.render()
    }

    private func debugTouchBar(_ message: String) {
        guard ProcessInfo.processInfo.environment["POKEDEX_TOUCHBAR_DEBUG"] == "1"
        else { return }
        FileHandle.standardError.write(Data("touchbar-debug: \(message)\n".utf8))
    }

    /// Test seam — internal, exercised through @testable import.
    var testTeamStrip: TouchBarTeamStrip { teamStrip }
}
