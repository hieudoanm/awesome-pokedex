import AppKit

@MainActor
enum PokemonChooserLayout {
    static func makeScrollView(gridStack: NSStackView) -> NSScrollView {
        let document = NSView()
        document.translatesAutoresizingMaskIntoConstraints = false
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        document.addSubview(gridStack)
        NSLayoutConstraint.activate([
            gridStack.topAnchor.constraint(equalTo: document.topAnchor),
            gridStack.leadingAnchor.constraint(equalTo: document.leadingAnchor),
            gridStack.trailingAnchor.constraint(equalTo: document.trailingAnchor),
            gridStack.bottomAnchor.constraint(equalTo: document.bottomAnchor),
            gridStack.widthAnchor.constraint(equalToConstant: 696),
        ])

        let scrollView = NSScrollView()
        scrollView.documentView = document
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .lineBorder
        scrollView.widthAnchor.constraint(equalToConstant: 720).isActive = true
        scrollView.heightAnchor.constraint(equalToConstant: 440).isActive = true
        return scrollView
    }

    static func makeEmptyLabel() -> NSTextField {
        let label = NSTextField(
            labelWithString: "No base Pokémon match this search"
        )
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .secondaryLabelColor
        label.alignment = .center
        return label
    }
}
