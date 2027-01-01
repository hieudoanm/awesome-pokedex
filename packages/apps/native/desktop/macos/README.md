# Pokebar for macOS

A small native AppKit Pokémon team builder. The glass-styled main window has
six team slots; clicking a slot opens a separate chooser that shows only base
Pokémon and groups them by generation. A transparent Dock companion and a
team-only Touch Bar strip mirror the six slots, using dashed placeholders until
Pokémon are assigned. The main window also scores team balance, can restrict
selection and optimization to one generation, and can build a deterministic
optimized team.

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

- `packages/landing/src/data/pocket-monsters.json` for id/name/evolution,
  type, and base-stat metadata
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
- the **Generation pool** popup scopes manual choices, random assignment, and
  optimizer candidates to one generation (or all generations)
- **Optimize Empty Slots** keeps every assigned slot and fills empty slots
- **Rebuild Optimized Team** asks for confirmation, then replaces the full team
  using the selected generation pool

The chooser always lists unevolved/base Pokémon rather than evolved forms or
alternate forms. Pokémon appear as padded glass cards with native sprites and
names pinned at the bottom; clicking anywhere on a card chooses it. The
generation picker remains active while searching, and the search field filters
only base Pokémon from the selected generation by name or dex number. Choosing
a team-level generation pool locks the chooser to that generation. The pool and
team are persisted locally; changing the pool does not delete existing
assignments, but new manual/random/optimizer selections come only from the
pool. Assigned Pokémon are treated as evolution families: the compact window
and transparent Dock strip advance the displayed stage every ten seconds.
Empty Dock slots remain visible as clickable dashed placeholders; filled slots
use native-resolution 96×96 sprites and a subtle animation. Sprite animations
are disabled when macOS Reduce Motion is enabled.

The analysis panel scores the current team out of 100 across defensive synergy,
super-effective STAB coverage, base-stat total, role breadth, and completeness.
It lists shared weaknesses, offensive gaps, detected roles, and practical
recommendations. Optimization is deterministic, keeps team members unique, and
preserves already-assigned slots when filling empty slots. Rebuilding uses only
the selected generation pool; optimizing empty slots still treats explicit
existing assignments as fixed even if they were chosen before the pool changed.
Species are evaluated through the highest-base-stat-total member of their
evolution family. This is a species/type/base-stat heuristic: movesets,
abilities, held items, EVs/IVs, and format-specific rules are intentionally
outside the offline model.

Closing the main window moves Pokebar into menu-bar mode: the Dock icon is
hidden, while the transparent Dock companion and menu-bar status item keep
running. Choosing **Quit** from Pokebar's Dock menu also moves the app into
menu-bar mode instead of terminating it. Use the menu-bar item to reopen the
team builder, show or hide the bottom companion, or quit Pokebar completely;
the in-app **Cmd+Q** menu command also performs a real quit. System logout,
restart, and shutdown termination are not intercepted.

The Touch Bar is deliberately team-only: six compact slots mirror the current
evolution stage, highlight the active slot, show placeholders for empty slots,
and open the chooser when clicked. The menu-bar icon uses the active team slot
(or the first filled slot) and animates in step with the ten-second evolution
cycle. The app requires macOS 13 or later; physical Touch Bar output requires a
MacBook Pro model with a Touch Bar.
