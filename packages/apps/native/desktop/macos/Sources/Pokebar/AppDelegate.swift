import AppKit
import PokebarCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: TouchBarWindow?
    private var keyMonitor: Any?
    private let store = PokemonStore()
    private lazy var touchBarController = TouchBarController(store: store)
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
    private let titleLabel = NSTextField(labelWithString: "Pokebar Team Builder")
    private let hintLabel = NSTextField(labelWithString: "")

    func applicationDidFinishLaunching(_: Notification) {
        NSApp.setActivationPolicy(.regular)
        installMenu()

        let mainWindow = TouchBarWindow(
            contentRect: NSRect(x: 0, y: 0, width: 780, height: 280),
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
        touchBarController.onChange = { [weak self] in
            self?.renderTeamSurfaces()
        }

        evolutionCycler.start()
        installKeyboardMonitor()
        bottomBarController.show()
        renderTeamSurfaces()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        if window?.isVisible != true {
            window?.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        return true
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard sender === window else { return true }
        sender.orderOut(nil)
        bottomBarController.show()
        return false
    }

    func windowWillClose(_ notification: Notification) {
        guard notification.object as? NSWindow === window else { return }
        bottomBarController.show()
    }

    private func renderTeamSurfaces() {
        if let loadError = store.loadError {
            hintLabel.stringValue = loadError
        } else {
            hintLabel.stringValue =
                "Click a slot to choose a base Pokémon by generation · ←/→ switch slots · space random · return edit"
        }
        teamSlotsView.render()
        bottomBarController.render()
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
        let content = NSStackView(views: [titleLabel, teamSlotsView, hintLabel])
        content.orientation = .vertical
        content.alignment = .centerX
        content.spacing = 12
        content.edgeInsets = NSEdgeInsets(top: 38, left: 24, bottom: 20, right: 24)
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
        let bases = PokemonGeneration.allCases.flatMap {
            teamStore.baseMonsters(in: $0)
        }
        if let monster = bases.randomElement() {
            teamStore.assign(monster)
        }
    }

    private func installMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: "Quit Pokebar",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)
        NSApp.mainMenu = mainMenu
    }
}
