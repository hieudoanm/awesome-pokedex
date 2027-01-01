import AppKit

@MainActor
public final class PokemonChooserController: NSObject {
    private let teamStore: TeamStore
    private var window: NSWindow?
    private var slotIndex = 0
    private let generationPopup = NSPopUpButton()
    private let searchField = NSSearchField()
    private let gridStack = NSStackView()

    public init(teamStore: TeamStore) {
        self.teamStore = teamStore
        super.init()
        configureGenerationPopup()
    }

    public func show(for slot: Int) {
        slotIndex = slot
        teamStore.selectSlot(slot)
        let window = window ?? makeWindow()
        self.window = window
        searchField.stringValue = ""
        generationPopup.isEnabled = true
        selectGenerationForActiveSlot()
        renderGrid()
        if !window.isVisible { window.center() }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    public func hide() {
        window?.orderOut(nil)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 560),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Choose Base Pokémon"
        window.isReleasedWhenClosed = false
        window.contentView = makeContentView()
        return window
    }

    private func makeContentView() -> NSView {
        configureSearchField()
        let clearButton = NSButton(
            title: "Clear Slot",
            target: self,
            action: #selector(clearSlot)
        )
        let controls = NSStackView(views: [generationPopup, searchField, clearButton])
        controls.orientation = .horizontal
        controls.spacing = 10

        configureGridStack()
        let scrollView = PokemonChooserLayout.makeScrollView(gridStack: gridStack)

        let content = NSStackView(views: [controls, scrollView])
        content.orientation = .vertical
        content.alignment = .centerX
        content.spacing = 12
        content.edgeInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
        return GlassEffect.windowBackground(containing: content)
    }

    private func configureGenerationPopup() {
        generationPopup.removeAllItems()
        for generation in PokemonGeneration.allCases {
            generationPopup.addItem(withTitle: generation.menuTitle)
            generationPopup.lastItem?.representedObject = generation.rawValue
        }
        generationPopup.target = self
        generationPopup.action = #selector(generationChanged)
    }

    private func configureSearchField() {
        searchField.placeholderString = "Search selected generation"
        searchField.target = self
        searchField.action = #selector(searchChanged)
        searchField.sendsWholeSearchString = false
        searchField.sendsSearchStringImmediately = true
        searchField.widthAnchor.constraint(equalToConstant: 190).isActive = true
    }

    private func configureGridStack() {
        gridStack.orientation = .vertical
        gridStack.alignment = .centerX
        gridStack.spacing = 10
        gridStack.edgeInsets = NSEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
    }

    private func selectGenerationForActiveSlot() {
        if let lockedGeneration = teamStore.generationFilter {
            generationPopup.selectItem(at: lockedGeneration.rawValue - 1)
            generationPopup.isEnabled = false
            searchField.placeholderString = "Search \(lockedGeneration.title)"
            return
        }
        generationPopup.isEnabled = true
        searchField.placeholderString = "Search selected generation"
        let generation = teamStore.activeMonster.map {
            PokemonGeneration.generation(for: $0.id)
        } ?? .one
        generationPopup.selectItem(at: generation.rawValue - 1)
    }

    private func renderGrid() {
        for view in gridStack.arrangedSubviews {
            gridStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        let monsters = visibleMonsters()
        guard !monsters.isEmpty else {
            gridStack.addArrangedSubview(PokemonChooserLayout.makeEmptyLabel())
            return
        }
        for row in chunked(monsters, size: 5) {
            let rowStack = NSStackView()
            rowStack.orientation = .horizontal
            rowStack.alignment = .centerY
            rowStack.spacing = 8
            for monster in row {
                rowStack.addArrangedSubview(makeMonsterCard(monster))
            }
            gridStack.addArrangedSubview(rowStack)
        }
    }

    private func makeMonsterCard(_ monster: PocketMonster) -> PokemonChooserCard {
        PokemonChooserCard(
            monster: monster,
            image: teamStore.image(for: monster),
            target: self,
            action: #selector(selectMonster(_:))
        )
    }

    private func visibleMonsters() -> [PocketMonster] {
        let query = searchField.stringValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let generation = selectedGeneration()
        let candidates = teamStore.baseMonsters(in: generation)
        guard !query.isEmpty else { return candidates }
        let numericQuery = Int(query.replacingOccurrences(of: "#", with: ""))
        return candidates.filter { monster in
            monster.name.lowercased().contains(query)
                || monster.displayName.lowercased().contains(query)
                || String(monster.id).hasPrefix(query)
                || numericQuery == monster.id
        }
    }

    private func selectedGeneration() -> PokemonGeneration {
        let raw = generationPopup.selectedItem?.representedObject as? Int ?? 1
        return PokemonGeneration(rawValue: raw) ?? .one
    }

    private func chunked(
        _ monsters: [PocketMonster],
        size: Int
    ) -> [[PocketMonster]] {
        stride(from: 0, to: monsters.count, by: size).map { start in
            Array(monsters[start ..< min(start + size, monsters.count)])
        }
    }

    @objc private func generationChanged() {
        renderGrid()
    }

    @objc private func searchChanged() {
        renderGrid()
    }

    @objc private func selectMonster(_ sender: NSButton) {
        guard let monster = teamStore.monster(withID: sender.tag),
              teamStore.isInGenerationPool(monster) else { return }
        teamStore.assign(monster, to: slotIndex)
        window?.close()
    }

    @objc private func clearSlot() {
        teamStore.clear(slot: slotIndex)
        window?.close()
    }

    // Test seams — internal, exercised through @testable import.
    var testGenerationPopup: NSPopUpButton { generationPopup }
    var testSearchField: NSSearchField { searchField }
    var testGridStack: NSStackView { gridStack }
    var testWindow: NSWindow? { window }

    func renderGridForTesting() {
        renderGrid()
    }

    func clearSlotForTesting() {
        clearSlot()
    }

    func searchForTesting(_ query: String) {
        searchField.stringValue = query
        searchChanged()
    }
}
