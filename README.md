# Awesome Pokédex

A curated, machine-readable Pokédex: structured data on Pokémon species,
moves, abilities, types and items — validated in CI, exported as JSON and
SQLite, and rendered as a fast static site.

> Scaffold stage: the dataset and landing are being built out. See
> [`docs/`](docs/README.md) for the full specification.

## Use it

- **Browse** — the static explorer at
  [hieudoanm.github.io/awesome-pokedex](https://hieudoanm.github.io/awesome-pokedex/)
- **Consume** — the JSON exports per entity, or the single SQLite database,
  for your own apps, bots and analyses. Every fact carries its source game
  generation, and the dataset is validated in CI on every change.
- **Pokebar for macOS** — build the offline AppKit team builder in
  [`packages/apps/native/desktop/macos`](packages/apps/native/desktop/macos/README.md)
  with `make run`; it provides generation-scoped team analysis and
  optimization, a team-only Touch Bar strip, menu-bar mode, and a persistent
  transparent Dock companion

## License

CC0 1.0 — see [LICENSE](LICENSE).
