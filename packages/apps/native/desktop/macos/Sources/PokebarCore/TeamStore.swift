import AppKit

@MainActor
public final class TeamStore {
    public static let slotCount = 6
    public private(set) var slots: [PocketMonster?]
    public private(set) var activeSlotIndex = 0
    public private(set) var generationFilter: PokemonGeneration?
    public var onChange: (() -> Void)?

    private let pokemonStore: PokemonStore
    private let userDefaults: UserDefaults?
    private let defaultsKey = "awesome-pokedex.team-slots"
    private let generationDefaultsKey = "awesome-pokedex.team-generation"

    public init(pokemonStore: PokemonStore, userDefaults: UserDefaults? = nil) {
        self.pokemonStore = pokemonStore
        self.userDefaults = userDefaults
        slots = Array(repeating: nil, count: Self.slotCount)
        generationFilter = restoreGenerationFilter()
        restore()
    }

    public var activeMonster: PocketMonster? {
        slots[activeSlotIndex]
    }

    public func selectGenerationFilter(_ generation: PokemonGeneration?) {
        guard generationFilter != generation else { return }
        generationFilter = generation
        userDefaults?.set(generation?.rawValue ?? 0, forKey: generationDefaultsKey)
        onChange?()
    }

    public func selectSlot(_ index: Int) {
        guard slots.indices.contains(index), index != activeSlotIndex else { return }
        activeSlotIndex = index
        onChange?()
    }

    public func assign(_ monster: PocketMonster, to slot: Int? = nil) {
        let targetSlot = slot ?? activeSlotIndex
        guard slots.indices.contains(targetSlot) else { return }
        slots[targetSlot] = canonicalBase(for: monster)
        activeSlotIndex = targetSlot
        persist()
        onChange?()
    }

    public func assignAll(_ newSlots: [PocketMonster?]) {
        for index in slots.indices {
            guard newSlots.indices.contains(index) else {
                slots[index] = nil
                continue
            }
            slots[index] = newSlots[index].map { canonicalBase(for: $0) }
        }
        persist()
        onChange?()
    }

    public func clear(slot: Int) {
        guard slots.indices.contains(slot) else { return }
        slots[slot] = nil
        persist()
        onChange?()
    }

    public func baseMonsters(in generation: PokemonGeneration) -> [PocketMonster] {
        pokemonStore.monsters.filter { monster in
            isBaseMonster(monster) && PokemonGeneration.generation(for: monster.id) == generation
        }
    }

    public func availableBaseMonsters() -> [PocketMonster] {
        if let generationFilter { return baseMonsters(in: generationFilter) }
        return PokemonGeneration.allCases.flatMap { baseMonsters(in: $0) }
    }

    public func isInGenerationPool(_ monster: PocketMonster) -> Bool {
        guard let generationFilter else { return true }
        return PokemonGeneration.generation(for: monster.id) == generationFilter
    }

    public func isBaseMonster(_ monster: PocketMonster) -> Bool {
        monster.evolutionIds.first == monster.id
    }

    public func monster(withID id: Int) -> PocketMonster? {
        pokemonStore.monster(withID: id)
    }

    public func image(for monster: PocketMonster) -> NSImage? {
        pokemonStore.image(for: monster)
    }

    private func canonicalBase(for monster: PocketMonster) -> PocketMonster {
        guard let baseID = monster.evolutionIds.first,
              let base = pokemonStore.monster(withID: baseID)
        else { return monster }
        return base
    }

    private func restoreGenerationFilter() -> PokemonGeneration? {
        guard let raw = userDefaults?.object(forKey: generationDefaultsKey) as? Int,
              raw > 0
        else { return nil }
        return PokemonGeneration(rawValue: raw)
    }

    private func restore() {
        guard let ids = userDefaults?.array(forKey: defaultsKey) as? [Int] else { return }
        for (index, id) in ids.prefix(Self.slotCount).enumerated() {
            slots[index] = id > 0 ? pokemonStore.monster(withID: id) : nil
        }
    }

    private func persist() {
        userDefaults?.set(slots.map { $0?.id ?? 0 }, forKey: defaultsKey)
    }
}
