import Foundation

public enum TeamRole: String, CaseIterable, Sendable {
    case physicalOffense = "physical offense"
    case specialOffense = "special offense"
    case physicalBulk = "physical bulk"
    case specialBulk = "special bulk"
    case speedControl = "speed control"
}

public struct TypeMatchup: Equatable, Sendable {
    public let type: PokemonType
    public let weakCount: Int
    public let resistantCount: Int
    public let immuneCount: Int

    public init(
        type: PokemonType,
        weakCount: Int,
        resistantCount: Int,
        immuneCount: Int
    ) {
        self.type = type
        self.weakCount = weakCount
        self.resistantCount = resistantCount
        self.immuneCount = immuneCount
    }
}

public struct TeamAnalysis: Equatable, Sendable {
    public let totalScore: Int
    public let defensiveScore: Int
    public let offensiveScore: Int
    public let statScore: Int
    public let roleScore: Int
    public let completenessScore: Int
    public let filledSlots: Int
    public let averageBaseStatTotal: Double
    public let sharedWeaknesses: [TypeMatchup]
    public let offensiveCoverage: [PokemonType]
    public let offensiveGaps: [PokemonType]
    public let roles: [TeamRole]
    public let recommendations: [String]

    public init(
        totalScore: Int,
        defensiveScore: Int,
        offensiveScore: Int,
        statScore: Int,
        roleScore: Int,
        completenessScore: Int,
        filledSlots: Int,
        averageBaseStatTotal: Double,
        sharedWeaknesses: [TypeMatchup],
        offensiveCoverage: [PokemonType],
        offensiveGaps: [PokemonType],
        roles: [TeamRole],
        recommendations: [String]
    ) {
        self.totalScore = totalScore
        self.defensiveScore = defensiveScore
        self.offensiveScore = offensiveScore
        self.statScore = statScore
        self.roleScore = roleScore
        self.completenessScore = completenessScore
        self.filledSlots = filledSlots
        self.averageBaseStatTotal = averageBaseStatTotal
        self.sharedWeaknesses = sharedWeaknesses
        self.offensiveCoverage = offensiveCoverage
        self.offensiveGaps = offensiveGaps
        self.roles = roles
        self.recommendations = recommendations
    }
}
