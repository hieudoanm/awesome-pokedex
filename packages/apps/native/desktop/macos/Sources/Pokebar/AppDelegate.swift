import AppKit
import PokebarCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: TouchBarWindow?
    private var keyMonitor: Any?
    private let store = PokemonStore()
    private lazy var touchBarController = TouchBarController(
        teamStore: teamStore,
        evolutionCycler: evolutionCycler
    )
    private lazy var teamStore = TeamStore(
        pokemonStore: store,
        userDefaults: .standard
    )
    private lazy var evolutionCycler = EvolutionCycleController(store: store)
    private lazy var teamSlotsView = TeamSlotsView(
        teamStore: teamStore,
        evolutionCycler: evolutionCycler
    )
    private lazy var chooserController = PokemonChooserController(teamStore: teamStore)
    private lazy var bottomBarController = BottomBarController(
        teamStore: teamStore,
        evolutionCycler: evolutionCycler
    )
    private lazy var menuBarController = MenuBarController(
        teamStore: teamStore,
        evolutionCycler: evolutionCycler
    )
    private lazy var teamAnalyzer = TeamAnalyzer(store: store)
    private let analysisView = TeamAnalysisView()
    private let dockTerminationController = DockTerminationController()
    private let titleLabel = NSTextField(labelWithString: "Pokebar Team Builder")
    private let hintLabel = NSTextField(labelWithString: "")
    private lazy var generationPoolControl = GenerationPoolControl(
        selectedGeneration: teamStore.generationFilter
    )

    func applicationDidFinishLaunching(_: Notification) {
        NSApp.setActivationPolicy(.regular)
        installMenu()

        let mainWindow = TouchBarWindow(
            contentRect: NSRect(x: 0, y: 0, width: 980, height: 560),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        mainWindow.title = "Pokebar"
        mainWindow.isOpaque = false
        mainWindow.backgroundColor = .clear
        mainWindow.titleVisibility = .hidden
        mainWindow.titlebarAppearsTransparent = true
        mainWindow.delegate = self
        mainWindow.isReleasedWhenClosed = false
        let touchBar = touchBarController.makeTouchBar()
        NSApp.touchBar = touchBar
        mainWindow.touchBarProvider = touchBarController
        mainWindow.touchBar = touchBar
        mainWindow.contentView = makeContentView()
        mainWindow.center()
        mainWindow.makeKeyAndOrderFront(nil)
        window = mainWindow

        teamStore.onChange = { [weak self] in
            self?.renderTeamSurfaces()
        }
        evolutionCycler.onAdvance = { [weak self] in
            self?.renderTeamSurfaces()
        }
        teamSlotsView.onSelectSlot = { [weak self] slot in
            self?.openChooser(for: slot)
        }
        bottomBarController.onSelectSlot = { [weak self] slot in
            self?.openChooser(for: slot)
        }
        touchBarController.onSelectSlot = { [weak self] slot in
            self?.openChooser(for: slot)
        }
        menuBarController.onShowTeamBuilder = { [weak self] in
            self?.showTeamBuilder()
        }
        menuBarController.onToggleBottomBar = { [weak self] in
            guard let self else { return }
            bottomBarController.toggleVisibility()
            menuBarController.setBottomBarVisible(bottomBarController.isVisible)
        }
        menuBarController.onQuit = { [weak self] in
            self?.quitApplication()
        }
        analysisView.onOptimizeEmptySlots = { [weak self] in
            self?.optimizeEmptySlots()
        }
        analysisView.onRebuildTeam = { [weak self] in
            self?.confirmRebuildOptimizedTeam()
        }
        generationPoolControl.onSelectGeneration = { [weak self] generation in
            guard let self else { return }
            chooserController.hide()
            teamStore.selectGenerationFilter(generation)
        }

        evolutionCycler.start()
        installKeyboardMonitor()
        bottomBarController.show()
        menuBarController.show()
        renderTeamSurfaces()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
        false
    }

    func applicationShouldTerminate(_: NSApplication) -> NSApplication.TerminateReply {
        let reply = dockTerminationController.terminationReply()
        if reply == .terminateCancel {
            enterMenuBarMode()
        }
        return reply
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        if window?.isVisible != true {
            showTeamBuilder()
        }
        return true
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard sender === window else { return true }
        enterMenuBarMode()
        return false
    }

    func windowWillClose(_ notification: Notification) {
        guard notification.object as? NSWindow === window else { return }
        enterMenuBarMode()
    }

    private func renderTeamSurfaces() {
        if let loadError = store.loadError {
            hintLabel.stringValue = loadError
        } else {
            hintLabel.stringValue =
                "Click a slot to choose a base Pokémon · ←/→ switch slots · space random · return edit · optimize or rebuild below"
        }
        teamSlotsView.render()
        bottomBarController.render()
        touchBarController.render()
        menuBarController.render()
        analysisView.render(analysis: teamAnalyzer.analyze(slots: teamStore.slots))
    }

    private func enterMenuBarMode() {
        window?.orderOut(nil)
        chooserController.hide()
        bottomBarController.show()
        menuBarController.show()
        NSApp.setActivationPolicy(.accessory)
    }

    private func showTeamBuilder() {
        NSApp.setActivationPolicy(.regular)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func optimizeEmptySlots() {
        let optimized = makeTeamOptimizer().optimizedTeam(preserving: teamStore.slots)
        teamStore.assignAll(optimized)
    }

    private func makeTeamOptimizer() -> TeamOptimizer {
        TeamOptimizer(
            candidates: teamStore.availableBaseMonsters(),
            analyzer: teamAnalyzer
        )
    }

    private func confirmRebuildOptimizedTeam() {
        if teamStore.slots.allSatisfy({ $0 == nil }) {
            rebuildOptimizedTeam()
            return
        }
        let alert = NSAlert()
        alert.messageText = "Replace the current team?"
        let scope = teamStore.generationFilter?.menuTitle ?? "all generations"
        alert.informativeText =
            "Pokebar will build a new optimized six-Pokémon team from \(scope). Use Optimize Empty Slots if you want to keep the current assignments."
        alert.addButton(withTitle: "Rebuild Team")
        alert.addButton(withTitle: "Cancel")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        rebuildOptimizedTeam()
    }

    private func rebuildOptimizedTeam() {
        let empty = Array(repeating: PocketMonster?.none, count: TeamStore.slotCount)
        teamStore.assignAll(makeTeamOptimizer().optimizedTeam(preserving: empty))
    }

    private func openChooser(for slot: Int) {
        teamStore.selectSlot(slot)
        chooserController.show(for: slot)
    }

    private func makeContentView() -> NSView {
        titleLabel.font = .systemFont(ofSize: 26, weight: .bold)
        titleLabel.alignment = .center
        hintLabel.font = .systemFont(ofSize: 12)
        hintLabel.textColor = .secondaryLabelColor
        hintLabel.alignment = .center

        teamSlotsView.render()
        analysisView.widthAnchor.constraint(equalToConstant: 880).isActive = true
        let content = NSStackView(views: [
            titleLabel,
            generationPoolControl,
            teamSlotsView,
            analysisView,
            hintLabel,
        ])
        content.orientation = .vertical
        content.alignment = .centerX
        content.spacing = 14
        content.edgeInsets = NSEdgeInsets(top: 38, left: 32, bottom: 24, right: 32)
        return GlassEffect.windowBackground(containing: content)
    }

    private func installKeyboardMonitor() {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) {
            [weak self] event in
            guard let self else { return event }
            return handleKeyDown(event)
        }
    }

    private func handleKeyDown(_ event: NSEvent) -> NSEvent? {
        guard window?.isKeyWindow == true,
              event.modifierFlags.intersection([.command, .option, .control]).isEmpty
        else { return event }

        switch event.keyCode {
        case 123:
            moveActiveSlot(by: -1)
            return nil
        case 124:
            moveActiveSlot(by: 1)
            return nil
        case 49:
            if !event.isARepeat { assignRandomBaseMonster() }
            return nil
        case 51:
            teamStore.clear(slot: teamStore.activeSlotIndex)
            return nil
        case 36, 76:
            openChooser(for: teamStore.activeSlotIndex)
            return nil
        default:
            return event
        }
    }

    private func moveActiveSlot(by offset: Int) {
        let next = (teamStore.activeSlotIndex + offset + TeamStore.slotCount)
            % TeamStore.slotCount
        teamStore.selectSlot(next)
    }

    private func assignRandomBaseMonster() {
        let bases = teamStore.availableBaseMonsters()
        if let monster = bases.randomElement() {
            teamStore.assign(monster)
        }
    }

    private func installMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        let quitItem = NSMenuItem(
            title: "Quit Pokebar",
            action: #selector(quitApplication),
            keyEquivalent: "q"
        )
        quitItem.target = self
        appMenu.addItem(quitItem)
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)
        NSApp.mainMenu = mainMenu
    }

    @objc private func quitApplication() {
        dockTerminationController.approveTermination()
        NSApp.terminate(nil)
    }
}
