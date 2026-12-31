import Foundation

@MainActor
public final class EvolutionCycleController {
    public private(set) var cycleIndex = 0
    public var onAdvance: (() -> Void)?

    private let store: PokemonStore
    private var cycleTask: Task<Void, Never>?

    public init(store: PokemonStore) {
        self.store = store
    }

    public func start(interval: TimeInterval = 10) {
        stop()
        let nanoseconds = UInt64(interval * 1_000_000_000)
        cycleTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: nanoseconds)
                guard !Task.isCancelled, let self else { return }
                advance()
            }
        }
    }

    public func stop() {
        cycleTask?.cancel()
        cycleTask = nil
    }

    public func displayedMonster(for monster: PocketMonster) -> PocketMonster {
        let chain = store.evolutionChain(for: monster)
        guard !chain.isEmpty else { return monster }
        return chain[cycleIndex % chain.count]
    }

    private func advance() {
        cycleIndex += 1
        onAdvance?()
    }

    /// Test seam — internal, exercised through @testable import.
    func advanceForTesting() {
        advance()
    }
}
