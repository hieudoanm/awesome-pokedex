# `packages/apps` — application shells

Native application surfaces built on the curated Pokédex dataset. Unlike the
static landing site, these are compiled platform binaries that bundle the data
and the mirrored sprites directly — they work fully offline once built.

## Applications

| path | platform | description |
| --- | --- | --- |
| [`native/desktop/macos`](./native/desktop/macos/README.md) | macOS 13+ (Touch Bar) | Pokebar AppKit team builder: animated Touch Bar browser, glass six-slot team cards, generation chooser, and persistent transparent Dock companion |

## Conventions

- Apps consume the shared corpus rather than fetching at runtime:
  `packages/landing/src/data/pocket-monsters.json` for id/name metadata and
  `packages/assets/images/front/*.png` for sprites.
- Refresh the corpus before building, not inside the app:
  `pnpm --filter @awesome-pokedex/data download:front-sprites` keeps the
  sprite mirror current (1,343 of 1,351 records expose `front_default`
  sprites upstream; the remainder use a missing-sprite placeholder).
- Each app directory carries its own README with build/run instructions and
  owns its native toolchain (make, SwiftPM, Xcode project files).
- Keep platform code thin: sprite/metadata lookup logic lives in the shared
  data artifacts, not reimplemented per shell.
