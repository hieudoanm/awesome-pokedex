import Foundation

public enum PokemonGeneration: Int, CaseIterable, Sendable {
    case one = 1
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9

    public static func generation(for monsterID: Int) -> PokemonGeneration {
        switch monsterID {
        case 1 ... 151: .one
        case 152 ... 251: .two
        case 252 ... 386: .three
        case 387 ... 493: .four
        case 494 ... 649: .five
        case 650 ... 721: .six
        case 722 ... 809: .seven
        case 810 ... 905: .eight
        default: .nine
        }
    }

    public var title: String {
        let numerals = [
            1: "I", 2: "II", 3: "III", 4: "IV", 5: "V",
            6: "VI", 7: "VII", 8: "VIII", 9: "IX",
        ]
        return "Generation \(numerals[rawValue] ?? "\(rawValue)")"
    }

    public var rangeDescription: String {
        switch self {
        case .one: "1–151"
        case .two: "152–251"
        case .three: "252–386"
        case .four: "387–493"
        case .five: "494–649"
        case .six: "650–721"
        case .seven: "722–809"
        case .eight: "810–905"
        case .nine: "906+"
        }
    }

    public var menuTitle: String {
        "\(title) · \(rangeDescription)"
    }
}
