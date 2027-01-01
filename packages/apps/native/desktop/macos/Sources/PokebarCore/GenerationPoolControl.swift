import AppKit

@MainActor
public final class GenerationPoolControl: NSView {
    public var onSelectGeneration: ((PokemonGeneration?) -> Void)?

    private let popup = NSPopUpButton()

    public init(selectedGeneration: PokemonGeneration?) {
        super.init(frame: .zero)
        configureView(selectedGeneration: selectedGeneration)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    public func selectGeneration(_ generation: PokemonGeneration?) {
        popup.selectItem(at: generation?.rawValue ?? 0)
    }

    private func configureView(selectedGeneration: PokemonGeneration?) {
        configurePopup(selectedGeneration: selectedGeneration)
        let label = NSTextField(labelWithString: "Generation pool")
        label.font = .systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .secondaryLabelColor

        let row = NSStackView(views: [label, popup])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor),
            row.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    private func configurePopup(selectedGeneration: PokemonGeneration?) {
        popup.removeAllItems()
        popup.addItem(withTitle: "All Generations")
        popup.lastItem?.representedObject = 0
        for generation in PokemonGeneration.allCases {
            popup.addItem(withTitle: generation.menuTitle)
            popup.lastItem?.representedObject = generation.rawValue
        }
        selectGeneration(selectedGeneration)
        popup.target = self
        popup.action = #selector(generationChanged)
    }

    @objc private func generationChanged() {
        let raw = popup.selectedItem?.representedObject as? Int ?? 0
        onSelectGeneration?(raw == 0 ? nil : PokemonGeneration(rawValue: raw))
    }

    /// Test seam — internal, exercised through @testable import.
    var testPopup: NSPopUpButton { popup }
}
