@testable import PokebarCore
import XCTest

/// Builds throwaway fixture bundles on disk so the production bundle-loading
/// paths are exercised exactly as the app hits them — no test-only branches.
private func makeFixtureBundle(
    json: String?,
    sprites: [String: Data] = [:]
) throws -> (Bundle, URL) {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let bundleURL = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    let frontURL = bundleURL.appendingPathComponent("front", isDirectory: true)
    try FileManager.default.createDirectory(at: frontURL, withIntermediateDirectories: true)
    if let json {
        try json.write(
            to: bundleURL.appendingPathComponent("pocket-monsters.json"),
            atomically: true,
            encoding: .utf8
        )
    }
    for (name, data) in sprites {
        try data.write(to: frontURL.appendingPathComponent(name))
    }
    let bundle = try XCTUnwrap(Bundle(path: bundleURL.path))
    return (bundle, root)
}

/// 1x1 transparent PNG, valid enough for NSImage to decode.
private let tinyPNG = Data(base64Encoded:
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGIAAf//Aw0ACtC0AAAAAElFTkSuQmCC")!

@MainActor
final class BundleFixtureTests: XCTestCase {
    func testBundleWithValidCorpusLoadsMonsters() throws {
        let json = """
        [
          {"id": 6, "name": "charizard", "sprite": "https://example.test/6.png"},
          {"id": 1, "name": "bulbasaur", "sprite": "https://example.test/1.png"}
        ]
        """
        let (bundle, root) = try makeFixtureBundle(json: json)
        defer { try? FileManager.default.removeItem(at: root) }

        let store = PokemonStore(bundle: bundle)
        XCTAssertNil(store.loadError)
        XCTAssertEqual(store.monsters.map(\.id), [1, 6], "corpus must be sorted by dex id")
        XCTAssertEqual(store.positionText, "1 of 2")
    }

    func testBundleWithCorruptJsonSurfacesDecodeError() throws {
        let (bundle, root) = try makeFixtureBundle(json: "{ not valid json")
        defer { try? FileManager.default.removeItem(at: root) }

        let store = PokemonStore(bundle: bundle)
        XCTAssertNotNil(store.loadError)
        XCTAssertNotEqual(store.loadError, "pocket-monsters.json is missing from the app bundle")
        XCTAssertTrue(store.monsters.isEmpty)
    }

    func testBundleWithEmptyCorpusReportsEmptyError() throws {
        let (bundle, root) = try makeFixtureBundle(json: "[]")
        defer { try? FileManager.default.removeItem(at: root) }

        let store = PokemonStore(bundle: bundle)
        XCTAssertEqual(store.loadError, "pocket-monsters.json contains no monsters")
    }

    func testImageLoadsSpriteFromBundleResources() throws {
        let (bundle, root) = try makeFixtureBundle(json: nil, sprites: ["1.png": tinyPNG])
        defer { try? FileManager.default.removeItem(at: root) }

        let store = PokemonStore(monsters: [PocketMonster(id: 1, name: "bulbasaur")])
        let image = store.image(for: store.monsters[0], bundle: bundle)
        XCTAssertNotNil(image)
        XCTAssertGreaterThan(image?.size.width ?? 0, 0, "a decoded sprite has real dimensions")
    }

    func testImageFallsBackWhenSpriteFileAbsent() throws {
        let (bundle, root) = try makeFixtureBundle(json: nil)
        defer { try? FileManager.default.removeItem(at: root) }

        let store = PokemonStore(monsters: [PocketMonster(id: 10001, name: "koraidon-form")])
        let image = store.image(for: store.monsters[0], bundle: bundle)
        XCTAssertNotNil(image, "missing files must fall back to the placeholder symbol")
    }

    func testConvenienceImageOverloadResolves() {
        let store = PokemonStore(monsters: [PocketMonster(id: 25, name: "pikachu")])
        // The single-argument overload consults Bundle.main; in the test host
        // there is no sprite, so the placeholder is still a valid non-nil result.
        XCTAssertNotNil(store.image(for: store.monsters[0]))
    }
}
