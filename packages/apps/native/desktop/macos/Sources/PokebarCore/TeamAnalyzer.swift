import Foundation

@MainActor
public final class TeamAnalyzer {
    private let store: PokemonStore
    private var representativeCache: [Int: PocketMonster] = [:]

    public init(store: PokemonStore) {
        self.store = store
    }

    public func analyze(slots: [PocketMonster?]) -> TeamAnalysis {
        let assigned = slots.compactMap(\.self)
        let representatives = assigned.map { battleRepresentative(for: $0) }
        let matchups = defensiveMatchups(for: representatives)
        let coverage = offensiveCoverage(for: representatives)
        let roles = roles(for: representatives)
        let averageBST = representatives.isEmpty
            ? 0
            : Double(representatives.map { $0.baseStats?.total ?? 0 }.reduce(0, +))
            / Double(representatives.count)

        let defensiveScore = defensiveScore(for: matchups, isEmpty: representatives.isEmpty)
        let offensiveScore = score(
            Double(coverage.count) / Double(PokemonType.allCases.count),
            maximum: 25
        )
        let statScore = score(min(averageBST / 680, 1), maximum: 15)
        let roleScore = score(
            Double(roles.count) / Double(TeamRole.allCases.count),
            maximum: 10
        )
        let completenessScore = score(
            Double(assigned.count) / Double(TeamStore.slotCount),
            maximum: 15
        )
        let total = defensiveScore + offensiveScore + statScore + roleScore + completenessScore
        let gaps = PokemonType.allCases.filter { !coverage.contains($0) }
        let shared = sharedWeaknesses(from: matchups)
        return TeamAnalysis(
            totalScore: total,
            defensiveScore: defensiveScore,
            offensiveScore: offensiveScore,
            statScore: statScore,
            roleScore: roleScore,
            completenessScore: completenessScore,
            filledSlots: assigned.count,
            averageBaseStatTotal: averageBST,
            sharedWeaknesses: shared,
            offensiveCoverage: coverage,
            offensiveGaps: gaps,
            roles: roles,
            recommendations: recommendations(
                filledSlots: assigned.count,
                sharedWeaknesses: shared,
                offensiveGaps: gaps,
                roles: roles,
                statScore: statScore
            )
        )
    }

    func battleRepresentative(for monster: PocketMonster) -> PocketMonster {
        if let cached = representativeCache[monster.id] { return cached }
        var best = monster
        for candidate in store.evolutionChain(for: monster) {
            let candidateTotal = candidate.baseStats?.total ?? 0
            let bestTotal = best.baseStats?.total ?? 0
            if candidateTotal > bestTotal || (candidateTotal == bestTotal && candidate.id < best.id) {
                best = candidate
            }
        }
        representativeCache[monster.id] = best
        return best
    }

    private func defensiveMatchups(for team: [PocketMonster]) -> [TypeMatchup] {
        PokemonType.allCases.map { attacking in
            var weak = 0
            var resistant = 0
            var immune = 0
            for monster in team {
                let multiplier = PokemonType.effectiveness(
                    of: attacking,
                    against: pokemonTypes(for: monster)
                )
                if multiplier == 0 { immune += 1 } else if multiplier < 1 { resistant += 1 } else if multiplier > 1 { weak += 1 }
            }
            return TypeMatchup(
                type: attacking,
                weakCount: weak,
                resistantCount: resistant,
                immuneCount: immune
            )
        }
    }

    private func offensiveCoverage(for team: [PocketMonster]) -> [PokemonType] {
        let attackTypes = Set(team.flatMap { pokemonTypes(for: $0) })
        return PokemonType.allCases.filter { defending in
            attackTypes.contains {
                PokemonType.effectiveness(of: $0, against: defending) > 1
            }
        }
    }

    private func roles(for team: [PocketMonster]) -> [TeamRole] {
        var found = Set<TeamRole>()
        for monster in team {
            guard let stats = monster.baseStats else { continue }
            if stats.attack >= 95, stats.attack >= stats.specialAttack - 10 {
                found.insert(.physicalOffense)
            }
            if stats.specialAttack >= 95, stats.specialAttack >= stats.attack - 10 {
                found.insert(.specialOffense)
            }
            if stats.hp + stats.defense >= 165 { found.insert(.physicalBulk) }
            if stats.hp + stats.specialDefense >= 165 { found.insert(.specialBulk) }
            if stats.speed >= 95 { found.insert(.speedControl) }
        }
        return TeamRole.allCases.filter { found.contains($0) }
    }

    private func defensiveScore(for matchups: [TypeMatchup], isEmpty: Bool) -> Int {
        guard !isEmpty else { return 0 }
        var penalty = 0.0
        var coveredAttacks = 0
        for matchup in matchups {
            let answers = matchup.resistantCount + matchup.immuneCount
            if matchup.weakCount >= 3 { penalty += 8 } else if matchup.weakCount == 2 { penalty += 5 } else if matchup.weakCount == 1, answers == 0 { penalty += 2 }
            if answers == 0 { penalty += 1 } else { coveredAttacks += 1 }
        }
        let resistanceBonus = min(5, Double(coveredAttacks) / 4)
        return Int(max(0, min(35, 30 + resistanceBonus - penalty)).rounded())
    }

    private func sharedWeaknesses(from matchups: [TypeMatchup]) -> [TypeMatchup] {
        matchups
            .filter { $0.weakCount >= 2 }
            .sorted {
                if $0.weakCount != $1.weakCount { return $0.weakCount > $1.weakCount }
                return PokemonType.allCases.firstIndex(of: $0.type) ?? 0
                    < PokemonType.allCases.firstIndex(of: $1.type) ?? 0
            }
    }

    private func pokemonTypes(for monster: PocketMonster) -> [PokemonType] {
        monster.types.compactMap { PokemonType(rawValue: $0) }
    }

    private func score(_ ratio: Double, maximum: Int) -> Int {
        Int((max(0, min(1, ratio)) * Double(maximum)).rounded())
    }

    private func recommendations(
        filledSlots: Int,
        sharedWeaknesses: [TypeMatchup],
        offensiveGaps: [PokemonType],
        roles: [TeamRole],
        statScore: Int
    ) -> [String] {
        var output: [String] = []
        if filledSlots < TeamStore.slotCount {
            output.append("Fill \(TeamStore.slotCount - filledSlots) empty slots to complete the team.")
        }
        if let weakness = sharedWeaknesses.first {
            output.append(
                "Reduce the shared \(weakness.type.displayName) weakness affecting \(weakness.weakCount) slots."
            )
        }
        if !offensiveGaps.isEmpty {
            let names = offensiveGaps.prefix(4).map(\.displayName).joined(separator: ", ")
            output.append("Add super-effective STAB coverage for \(names).")
        }
        if roles.count < 4 {
            output.append("Broaden attacking, bulk, and speed roles across the team.")
        }
        if filledSlots > 0, statScore < 10 {
            output.append("Prefer stronger final-evolution representatives where possible.")
        }
        if output.isEmpty {
            output.append("Balanced species core; refine movesets, abilities, and items next.")
        }
        return output
    }
}
