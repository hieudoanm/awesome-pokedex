import AppKit

@MainActor
public final class TeamAnalysisView: NSView {
    public var onOptimizeEmptySlots: (() -> Void)?
    public var onRebuildTeam: (() -> Void)?

    private let scoreLabel = NSTextField(labelWithString: "0/100")
    private let scoreProgress = NSProgressIndicator()
    private let componentsLabel = NSTextField(labelWithString: "")
    private let coverageLabel = NSTextField(wrappingLabelWithString: "")
    private let weaknessLabel = NSTextField(wrappingLabelWithString: "")
    private let rolesLabel = NSTextField(wrappingLabelWithString: "")
    private let recommendationLabel = NSTextField(wrappingLabelWithString: "")
    private lazy var optimizeButton = NSButton(
        title: "Optimize Empty Slots",
        target: self,
        action: #selector(optimizeEmptySlots)
    )
    private lazy var rebuildButton = NSButton(
        title: "Rebuild Optimized Team",
        target: self,
        action: #selector(rebuildTeam)
    )

    override public init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        configureView()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    public func render(analysis: TeamAnalysis) {
        scoreLabel.stringValue = "\(analysis.totalScore)/100"
        scoreLabel.textColor = scoreColor(for: analysis.totalScore)
        scoreProgress.doubleValue = Double(analysis.totalScore)
        componentsLabel.stringValue =
            "Defense \(analysis.defensiveScore)/35 · Offense \(analysis.offensiveScore)/25 · "
                + "Stats \(analysis.statScore)/15 · Roles \(analysis.roleScore)/10 · "
                + "Complete \(analysis.completenessScore)/15"

        let gapText = analysis.offensiveGaps.isEmpty
            ? "no type gaps"
            : "gaps: " + analysis.offensiveGaps.prefix(5).map(\.displayName).joined(separator: ", ")
        coverageLabel.stringValue =
            "STAB coverage \(analysis.offensiveCoverage.count)/\(PokemonType.allCases.count) · "
                + "average BST \(Int(analysis.averageBaseStatTotal.rounded())) · \(gapText)"
        weaknessLabel.stringValue = weaknessText(for: analysis.sharedWeaknesses)
        rolesLabel.stringValue = analysis.roles.isEmpty
            ? "Roles: none yet"
            : "Roles: " + analysis.roles.map(\.rawValue).joined(separator: ", ")
        recommendationLabel.stringValue = analysis.recommendations.joined(separator: "\n")
        optimizeButton.isEnabled = analysis.filledSlots < TeamStore.slotCount
    }

    private func configureView() {
        scoreLabel.font = .monospacedDigitSystemFont(ofSize: 28, weight: .bold)
        scoreLabel.alignment = .center
        scoreProgress.minValue = 0
        scoreProgress.maxValue = 100
        scoreProgress.widthAnchor.constraint(equalToConstant: 92).isActive = true

        let scoreColumn = NSStackView(views: [scoreLabel, scoreProgress])
        scoreColumn.orientation = .vertical
        scoreColumn.alignment = .centerX
        scoreColumn.spacing = 8
        scoreColumn.widthAnchor.constraint(equalToConstant: 104).isActive = true

        for label in [componentsLabel, coverageLabel, weaknessLabel, rolesLabel, recommendationLabel] {
            label.font = label == recommendationLabel
                ? .systemFont(ofSize: 11, weight: .medium)
                : .systemFont(ofSize: 11)
            label.textColor = label == recommendationLabel ? .labelColor : .secondaryLabelColor
            label.maximumNumberOfLines = label == recommendationLabel ? 3 : 2
            label.lineBreakMode = .byWordWrapping
        }
        componentsLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        componentsLabel.textColor = .labelColor

        optimizeButton.controlSize = .small
        rebuildButton.controlSize = .small
        let actions = NSStackView(views: [optimizeButton, rebuildButton])
        actions.orientation = .horizontal
        actions.spacing = 8

        let details = NSStackView(views: [
            componentsLabel,
            coverageLabel,
            weaknessLabel,
            rolesLabel,
            recommendationLabel,
            actions,
        ])
        details.orientation = .vertical
        details.alignment = .left
        details.spacing = 5

        let content = NSStackView(views: [scoreColumn, details])
        content.orientation = .horizontal
        content.alignment = .centerY
        content.spacing = 18
        content.edgeInsets = NSEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)

        let glass = GlassEffect.wrap(
            content,
            cornerRadius: 16,
            tintColor: NSColor.systemIndigo.withAlphaComponent(0.08),
            interactive: true
        )
        glass.translatesAutoresizingMaskIntoConstraints = false
        addSubview(glass)
        NSLayoutConstraint.activate([
            glass.topAnchor.constraint(equalTo: topAnchor),
            glass.leadingAnchor.constraint(equalTo: leadingAnchor),
            glass.trailingAnchor.constraint(equalTo: trailingAnchor),
            glass.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    private func weaknessText(for weaknesses: [TypeMatchup]) -> String {
        guard !weaknesses.isEmpty else { return "Shared weaknesses: none" }
        let text = weaknesses.prefix(4).map {
            "\($0.type.displayName) ×\($0.weakCount)"
        }.joined(separator: ", ")
        return "Shared weaknesses: \(text)"
    }

    private func scoreColor(for score: Int) -> NSColor {
        if score >= 80 { return .systemGreen }
        if score >= 60 { return .systemOrange }
        return .systemRed
    }

    @objc private func optimizeEmptySlots() {
        onOptimizeEmptySlots?()
    }

    @objc private func rebuildTeam() {
        onRebuildTeam?()
    }

    // Test seams — internal, exercised through @testable import.
    var testScoreLabel: NSTextField { scoreLabel }
    var testComponentsLabel: NSTextField { componentsLabel }
    var testCoverageLabel: NSTextField { coverageLabel }
    var testWeaknessLabel: NSTextField { weaknessLabel }
    var testRolesLabel: NSTextField { rolesLabel }
    var testRecommendationLabel: NSTextField { recommendationLabel }
    var testOptimizeButton: NSButton { optimizeButton }
    var testRebuildButton: NSButton { rebuildButton }
}
