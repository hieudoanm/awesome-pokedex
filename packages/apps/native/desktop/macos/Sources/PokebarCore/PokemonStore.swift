import AppKit

public struct BaseStats: Decodable, Equatable, Sendable {
    public let hp: Int
    public let attack: Int
    public let defense: Int
    public let specialAttack: Int
    public let specialDefense: Int
    public let speed: Int

    public init(
        hp: Int,
        attack: Int,
        defense: Int,
        specialAttack: Int,
        specialDefense: Int,
        speed: Int
    ) {
        self.hp = hp
        self.attack = attack
        self.defense = defense
        self.specialAttack = specialAttack
        self.specialDefense = specialDefense
        self.speed = speed
    }

    public var total: Int {
        hp + attack + defense + specialAttack + specialDefense + speed
    }
}

public struct PocketMonster: Decodable, Equatable, Sendable {
    public let id: Int
    public let name: String
    public let sprite: String?
    public let speciesId: Int
    public let evolutionIds: [Int]
    public let types: [String]
    public let baseStats: BaseStats?

    public init(
        id: Int,
        name: String,
        sprite: String? = nil,
        speciesId: Int? = nil,
        evolutionIds: [Int]? = nil,
        types: [String] = [],
        baseStats: BaseStats? = nil
    ) {
        self.id = id
        self.name = name
        self.sprite = sprite
        self.speciesId = speciesId ?? id
        self.evolutionIds = evolutionIds ?? [id]
        self.types = types
        self.baseStats = baseStats
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case sprite
        case speciesId
        case evolutionIds
        case types
        case baseStats
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        sprite = try container.decodeIfPresent(String.self, forKey: .sprite)
        speciesId = try container.decodeIfPresent(Int.self, forKey: .speciesId) ?? id
        evolutionIds =
            try container.decodeIfPresent([Int].self, forKey: .evolutionIds) ?? [id]
        types = try container.decodeIfPresent([String].self, forKey: .types) ?? []
        baseStats = try container.decodeIfPresent(BaseStats.self, forKey: .baseStats)
    }

    public var displayName: String {
        name
            .split(separator: "-")
            .map { part in
                guard let first = part.first else { return "" }
                return first.uppercased() + part.dropFirst()
            }
            .joined(separator: " ")
    }

    public var dexNumber: String {
        "#\(String(format: "%04d", id))"
    }

    public var spriteFileName: String {
        "\(id).png"
    }
}

@MainActor
public final class PokemonStore {
    public private(set) var monsters: [PocketMonster] = []
    public private(set) var index = 0
    public private(set) var loadError: String?

    public var current: PocketMonster? {
        guard !monsters.isEmpty else { return nil }
        return monsters[index]
    }

    public var positionText: String {
        guard !monsters.isEmpty else { return "0 of 0" }
        return "\(index + 1) of \(monsters.count)"
    }

    public var currentEvolutionChain: [PocketMonster] {
        guard let current else { return [] }
        return evolutionChain(for: current)
    }

    /// Production entry point: loads the corpus bundled in `bundle`
    /// (the app bundle by default).
    public init(bundle: Bundle = .main) {
        load(bundle: bundle)
    }

    /// Fixture entry point: navigation logic over an in-memory corpus,
    /// bypassing bundle IO entirely.
    public init(monsters: [PocketMonster]) {
        self.monsters = monsters.sorted { $0.id < $1.id }
        if monsters.isEmpty {
            loadError = "pocket-monsters.json contains no monsters"
        }
    }

    /// Decode-and-sort, split from bundle IO so the parsing contract is
    /// testable without a bundle.
    public static func decodeMonsters(from data: Data) throws -> [PocketMonster] {
        let decoded = try JSONDecoder().decode([PocketMonster].self, from: data)
        return decoded.sorted { $0.id < $1.id }
    }

    public func image(for monster: PocketMonster) -> NSImage? {
        image(for: monster, bundle: .main)
    }

    public func image(for monster: PocketMonster, bundle: Bundle) -> NSImage? {
        if let resourceURL = bundle.resourceURL {
            let imageURL = resourceURL
                .appendingPathComponent("front", isDirectory: true)
                .appendingPathComponent(monster.spriteFileName)
            if let image = NSImage(contentsOf: imageURL) { return image }
        }
        return NSImage(
            systemSymbolName: "questionmark.square",
            accessibilityDescription: "Missing sprite"
        )
    }

    public func monster(withID id: Int) -> PocketMonster? {
        monsters.first { $0.id == id }
    }

    public func evolutionChain(for monster: PocketMonster) -> [PocketMonster] {
        var ids = monster.evolutionIds
        if !ids.contains(monster.id) { ids.insert(monster.id, at: 0) }
        let chain = ids.compactMap { self.monster(withID: $0) }
        return chain.isEmpty ? [monster] : chain
    }

    public func showMonster(id: Int) {
        guard let newIndex = monsters.firstIndex(where: { $0.id == id }) else { return }
        index = newIndex
    }

    public func showPrevious() {
        guard !monsters.isEmpty else { return }
        index = (index - 1 + monsters.count) % monsters.count
    }

    public func showNext() {
        guard !monsters.isEmpty else { return }
        index = (index + 1) % monsters.count
    }

    public func showRandom() {
        guard monsters.count > 1 else { return }
        var next = index
        while next == index {
            next = Int.random(in: 0 ..< monsters.count)
        }
        index = next
    }

    private func load(bundle: Bundle) {
        guard
            let url = bundle.url(
                forResource: "pocket-monsters",
                withExtension: "json"
            )
        else {
            loadError = "pocket-monsters.json is missing from the app bundle"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            monsters = try Self.decodeMonsters(from: data)
            if monsters.isEmpty {
                loadError = "pocket-monsters.json contains no monsters"
            }
        } catch {
            loadError = error.localizedDescription
        }
    }
}
