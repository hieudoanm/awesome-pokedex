import Foundation

@MainActor
public final class TeamOptimizer {
    private let candidates: [PocketMonster]
    private let analyzer: TeamAnalyzer

    public init(candidates: [PocketMonster], analyzer: TeamAnalyzer) {
        self.candidates = Self.diverseCandidates(candidates, analyzer: analyzer)
        self.analyzer = analyzer
    }

    public func optimizedTeam(preserving slots: [PocketMonster?]) -> [PocketMonster?] {
        var result = normalized(slots)
        let fixedSlots = result.map { $0 != nil }

        for slot in result.indices where result[slot] == nil {
            guard let best = bestCandidate(for: slot, in: result) else { continue }
            result[slot] = best
        }

        for _ in 0 ..< 4 {
            var improved = false
            for slot in result.indices where !fixedSlots[slot] {
                guard let replacement = bestReplacement(for: slot, in: result) else { continue }
                result[slot] = replacement
                improved = true
            }
            if !improved { break }
        }
        return result
    }

    public var candidateCount: Int {
        candidates.count
    }

    private func bestCandidate(for slot: Int, in slots: [PocketMonster?]) -> PocketMonster? {
        var best: (monster: PocketMonster, score: Int, statTotal: Int)?
        for candidate in candidates where !slots.contains(where: { $0?.id == candidate.id }) {
            var trial = slots
            trial[slot] = candidate
            let score = analyzer.analyze(slots: trial).totalScore
            let statTotal = analyzer.battleRepresentative(for: candidate).baseStats?.total ?? 0
            guard let current = best else {
                best = (candidate, score, statTotal)
                continue
            }
            if score > current.score || (score == current.score && statTotal > current.statTotal) {
                best = (candidate, score, statTotal)
            }
        }
        return best?.monster
    }

    private func bestReplacement(for slot: Int, in slots: [PocketMonster?]) -> PocketMonster? {
        let currentScore = analyzer.analyze(slots: slots).totalScore
        guard currentScore < 100 else { return nil }
        var best: (monster: PocketMonster, score: Int)?
        for candidate in candidates where slots[slot]?.id != candidate.id {
            if slots.indices.contains(where: { index in
                index != slot && slots[index]?.id == candidate.id
            }) { continue }
            var trial = slots
            trial[slot] = candidate
            let score = analyzer.analyze(slots: trial).totalScore
            if score > currentScore, score > (best?.score ?? currentScore) {
                best = (candidate, score)
            }
        }
        return best?.monster
    }

    private func normalized(_ slots: [PocketMonster?]) -> [PocketMonster?] {
        var result = Array(slots.prefix(TeamStore.slotCount))
        while result.count < TeamStore.slotCount { result.append(nil) }
        return result
    }

    private static func diverseCandidates(
        _ input: [PocketMonster],
        analyzer: TeamAnalyzer
    ) -> [PocketMonster] {
        let ranked = input.sorted {
            let left = analyzer.battleRepresentative(for: $0).baseStats?.total ?? 0
            let right = analyzer.battleRepresentative(for: $1).baseStats?.total ?? 0
            if left != right { return left > right }
            return $0.id < $1.id
        }
        var selected = Array(ranked.prefix(100))
        for type in PokemonType.allCases {
            let typed = ranked.filter { candidate in
                analyzer.battleRepresentative(for: candidate).types.contains(type.rawValue)
            }
            selected.append(contentsOf: typed.prefix(5))
        }
        var unique: [Int: PocketMonster] = [:]
        for candidate in selected { unique[candidate.id] = candidate }
        return unique.values.sorted { $0.id < $1.id }
    }
}
