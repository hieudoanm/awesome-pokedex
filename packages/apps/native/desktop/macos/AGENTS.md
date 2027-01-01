# AGENTS.md — packages/apps/native/desktop/macos

Native AppKit macOS team-builder app using local Pokémon front sprites. A
compact glass main window holds six team slots plus a species/type/base-stat
analysis panel and generation-pool control, a separate chooser groups base
Pokémon by generation, and a transparent animated Dock companion mirrors all
six slots (empty slots use placeholders). Assigned Pokémon cycle through their
evolution stages every ten seconds. The app is intentionally independent of the pnpm/Turborepo build.

## Commands

```bash
make build    # swift build + assemble build/Pokebar.app
make run      # build and open the app
make sprites  # refresh packages/assets/images/front through packages/data
make clean    # remove .build/ and build/
swift test    # unit tests over PokebarCore
swift test --enable-code-coverage   # CI enforces >=90% lines on the core library
```

## Conventions

- Swift Package Manager builds the executable; `Makefile` assembles the macOS
  `.app` bundle and copies runtime resources.
- `Info.plist` is the bundle manifest; `Sources/Pokebar/` is the app
  source.
- `packages/landing/src/data/pocket-monsters.json` supplies Pokémon
  id/name/evolution/type/base-stat metadata;
  `packages/assets/images/front/<id>.png` supplies local sprites.
- Do not download sprites in the app at runtime. Refresh them through
  `pnpm --filter @awesome-pokedex/data download:front-sprites`.
- Testable logic lives in the `PokebarCore` library target
  (store, navigation, decoding, Touch Bar rendering); the executable target
  stays untestable glue (`main.swift`, `AppDelegate`). New behavior belongs in
  the core target with tests.
- Keep the app native AppKit and macOS 13+. Data loading lives in
  `PokemonStore.swift`; generation/base-Pokémon classification in
  `PokemonGeneration.swift`; six-slot state, generation-pool state, and
  persistence in `TeamStore.swift`; the generation-pool control in
  `GenerationPoolControl.swift`; the compact team window view in
  `TeamSlotsView.swift`;
  the separate generation chooser in `PokemonChooserController.swift` plus
  `PokemonChooserCard.swift`/`PokemonChooserLayout.swift`;
  evolution cycling in `EvolutionCycleController.swift`; the transparent Dock
  companion in `BottomBarController.swift`; Touch Bar team-strip presentation
  in `TouchBarController.swift` plus `TouchBarTeamStrip.swift`; menu-bar
  presentation in `MenuBarController.swift`; Dock-quit/menu-bar-mode decisions
  in `DockTerminationController.swift`; the type chart in `PokemonType.swift`;
  scoring in `TeamAnalyzer.swift`/`TeamAnalysis.swift`; deterministic candidate
  selection in `TeamOptimizer.swift`; analysis UI in `TeamAnalysisView.swift`;
  frame animation in `FrameAnimationController.swift`; and window glue in
  `AppDelegate.swift`.
  Animations must respect `accessibilityDisplayShouldReduceMotion`. Dock Quit
  may be converted into menu-bar mode only when the quit Apple event is
  verifiably sent by `com.apple.dock`; logout/restart/shutdown and ordinary
  termination must still terminate normally.
