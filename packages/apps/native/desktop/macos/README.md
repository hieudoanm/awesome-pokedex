# Pokebar for macOS

A small native AppKit Pokémon team builder. The glass-styled main window has
six team slots; clicking a slot opens a separate chooser that shows only base
Pokémon and groups them by generation. A transparent Dock companion mirrors the
six slots, using dashed placeholders until Pokémon are assigned.

## Build

Run from this directory:

```bash
make build
```

The build creates:

```text
build/Pokebar.app
```

It bundles:

- `packages/landing/src/data/pocket-monsters.json` for id/name/evolution
  metadata
- `packages/assets/images/front/*.png` for local front sprites

## Refresh sprites

The app does not download sprites at runtime. Refresh the local corpus first:

```bash
make sprites
make build
```

`make sprites` calls `pnpm --filter @awesome-pokedex/data download:front-sprites`
from the repository root. PokéAPI currently exposes `front_default` sprites for
1,343 of the 1,351 records; the remaining eight Koraidon/Miraidon form records
use a missing-sprite placeholder.

## Run

```bash
make run
```

The six main-window slots use the same card treatment as the chooser: filled
slots show the current evolution sprite and name in a glass card, while empty
slots show the dashed placeholder. Clicking anywhere on a slot card edits that
slot; the active slot has a persistent accent border.

Team-builder controls in the main window:

- click a slot (or press return) to open the generation chooser
- left/right arrow keys switch the active slot
- space assigns a random base Pokémon to the active slot
- delete clears the active slot

The chooser always lists unevolved/base Pokémon rather than evolved forms or
alternate forms. Pokémon appear as glass cards with native sprites and names
pinned at the bottom; clicking anywhere on a card chooses it. The search field
filters base Pokémon across all generations by name or dex number. Teams are
persisted locally. Assigned Pokémon are treated as
evolution families: the compact window and transparent Dock strip advance the
displayed stage every ten seconds. Empty Dock slots remain visible as clickable
dashed placeholders; filled slots use native-resolution 96×96 sprites and a
subtle animation. Sprite animations are disabled when macOS Reduce Motion is
enabled.

Closing the main window does not quit Pokebar or remove the Dock companion;
click Pokebar's Dock icon to reopen the team window. The Touch Bar remains
available as a separate Pokédex browser with navigation and evolution-chain
controls. The app requires macOS 13 or later; physical
Touch Bar output requires a MacBook Pro model with a Touch Bar.
