import Foundation

public enum PokemonType: String, CaseIterable, Sendable {
    case normal
    case fire
    case water
    case electric
    case grass
    case ice
    case fighting
    case poison
    case ground
    case flying
    case psychic
    case bug
    case rock
    case ghost
    case dragon
    case dark
    case steel
    case fairy

    public var displayName: String {
        rawValue.capitalized
    }

    static func effectiveness(
        of attacking: PokemonType,
        against defendingTypes: [PokemonType]
    ) -> Double {
        defendingTypes.reduce(1) { result, defending in
            result * effectiveness(of: attacking, against: defending)
        }
    }

    static func effectiveness(
        of attacking: PokemonType,
        against defending: PokemonType
    ) -> Double {
        if noEffectRelations[attacking]?.contains(defending) == true { return 0 }
        if superEffectiveRelations[attacking]?.contains(defending) == true { return 2 }
        if notVeryEffectiveRelations[attacking]?.contains(defending) == true { return 0.5 }
        return 1
    }

    private static let superEffectiveRelations: [PokemonType: Set<PokemonType>] = [
        .fire: [.grass, .ice, .bug, .steel],
        .water: [.fire, .ground, .rock],
        .electric: [.water, .flying],
        .grass: [.water, .ground, .rock],
        .ice: [.grass, .ground, .flying, .dragon],
        .fighting: [.normal, .ice, .rock, .dark, .steel],
        .poison: [.grass, .fairy],
        .ground: [.fire, .electric, .poison, .rock, .steel],
        .flying: [.grass, .fighting, .bug],
        .psychic: [.fighting, .poison],
        .bug: [.grass, .psychic, .dark],
        .rock: [.fire, .ice, .flying, .bug],
        .ghost: [.psychic, .ghost],
        .dragon: [.dragon],
        .dark: [.psychic, .ghost],
        .steel: [.ice, .rock, .fairy],
        .fairy: [.fighting, .dragon, .dark],
    ]

    private static let notVeryEffectiveRelations: [PokemonType: Set<PokemonType>] = [
        .normal: [.rock, .steel],
        .fire: [.fire, .water, .rock, .dragon],
        .water: [.water, .grass, .dragon],
        .electric: [.grass, .electric, .dragon],
        .grass: [.fire, .grass, .poison, .flying, .bug, .dragon, .steel],
        .ice: [.fire, .water, .ice, .steel],
        .fighting: [.poison, .flying, .psychic, .bug, .fairy],
        .poison: [.poison, .ground, .rock, .ghost],
        .ground: [.grass, .bug],
        .flying: [.electric, .rock, .steel],
        .psychic: [.psychic, .steel],
        .bug: [.fire, .fighting, .poison, .flying, .ghost, .steel, .fairy],
        .rock: [.fighting, .ground, .steel],
        .ghost: [.dark],
        .dragon: [.steel],
        .dark: [.fighting, .dark, .fairy],
        .steel: [.fire, .water, .electric, .steel],
        .fairy: [.fire, .poison, .steel],
    ]

    private static let noEffectRelations: [PokemonType: Set<PokemonType>] = [
        .normal: [.ghost],
        .electric: [.ground],
        .fighting: [.ghost],
        .poison: [.steel],
        .ground: [.flying],
        .psychic: [.dark],
        .ghost: [.normal],
        .dragon: [.fairy],
    ]
}
