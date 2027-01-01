import AppKit
@testable import PokebarCore
import XCTest

@MainActor
final class TeamAnalysisViewTests: XCTestCase {
    func testRenderShowsScoresCoverageWeaknessesRolesAndRecommendations() {
        let view = TeamAnalysisView()
        view.render(analysis: makeAnalysis(filledSlots: 4))

        XCTAssertEqual(view.testScoreLabel.stringValue, "82/100")
        XCTAssertTrue(view.testComponentsLabel.stringValue.contains("Defense 31/35"))
        XCTAssertTrue(view.testCoverageLabel.stringValue.contains("STAB coverage 14/18"))
        XCTAssertTrue(view.testCoverageLabel.stringValue.contains("average BST 540"))
        XCTAssertTrue(view.testWeaknessLabel.stringValue.contains("Electric ×2"))
        XCTAssertTrue(view.testRolesLabel.stringValue.contains("physical offense"))
        XCTAssertTrue(view.testRecommendationLabel.stringValue.contains("Fill 2 empty slots"))
        XCTAssertTrue(view.testOptimizeButton.isEnabled)
    }

    func testRenderWithoutWeaknessesUsesStableEmptyStateAndFullTeamDisablesFill() {
        let view = TeamAnalysisView()
        var analysis = makeAnalysis(filledSlots: 6)
        analysis = TeamAnalysis(
            totalScore: analysis.totalScore,
            defensiveScore: analysis.defensiveScore,
            offensiveScore: analysis.offensiveScore,
            statScore: analysis.statScore,
            roleScore: analysis.roleScore,
            completenessScore: analysis.completenessScore,
            filledSlots: analysis.filledSlots,
            averageBaseStatTotal: analysis.averageBaseStatTotal,
            sharedWeaknesses: [],
            offensiveCoverage: analysis.offensiveCoverage,
            offensiveGaps: [],
            roles: analysis.roles,
            recommendations: ["Balanced species core; refine movesets, abilities, and items next."]
        )
        view.render(analysis: analysis)

        XCTAssertEqual(view.testWeaknessLabel.stringValue, "Shared weaknesses: none")
        XCTAssertTrue(view.testCoverageLabel.stringValue.contains("no type gaps"))
        XCTAssertFalse(view.testOptimizeButton.isEnabled)
    }

    func testActionButtonsForwardCallbacks() {
        let view = TeamAnalysisView()
        view.render(analysis: makeAnalysis(filledSlots: 3))
        var optimizeCount = 0
        var rebuildCount = 0
        view.onOptimizeEmptySlots = { optimizeCount += 1 }
        view.onRebuildTeam = { rebuildCount += 1 }

        view.testOptimizeButton.performClick(nil)
        view.testRebuildButton.performClick(nil)

        XCTAssertEqual(optimizeCount, 1)
        XCTAssertEqual(rebuildCount, 1)
    }

    private func makeAnalysis(filledSlots: Int) -> TeamAnalysis {
        TeamAnalysis(
            totalScore: 82,
            defensiveScore: 31,
            offensiveScore: 22,
            statScore: 14,
            roleScore: 8,
            completenessScore: 7,
            filledSlots: filledSlots,
            averageBaseStatTotal: 540,
            sharedWeaknesses: [
                TypeMatchup(type: .electric, weakCount: 2, resistantCount: 1, immuneCount: 0),
            ],
            offensiveCoverage: Array(PokemonType.allCases.prefix(14)),
            offensiveGaps: [.rock, .steel],
            roles: [.physicalOffense, .specialOffense, .speedControl],
            recommendations: [
                "Fill 2 empty slots to complete the team.",
                "Add super-effective STAB coverage for Rock, Steel.",
            ]
        )
    }
}
