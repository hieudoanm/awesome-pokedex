# `@awesome-pokedex/assets`

Static binary assets mirrored into the repository so the dataset does not
depend on a hotlinked third-party host.

## Contents

- [`images/`](./images/README.md) — Pokémon front sprites, mirrored from the
  PokeAPI sprite collection.

## Conventions

- Files in this package are **mirrored artifacts** — refresh them through the
  sync pipeline rather than hand-editing or hand-adding files:

  ```bash
  pnpm --filter @awesome-pokedex/data download:front-sprites
  # equivalently: node packages/data/scripts/download-front-sprites.ts
  ```

  `download:front-sprites` mirrors the narrower `front_default` corpus used
  by offline app bundles. Full sprite mirroring remains opt-in through
  `sync:pokeapi:images` / `--download-images`.
- Filenames follow upstream PokeAPI numbering verbatim (`<dex>.png` for base
  forms, `10000+` for alternate forms) — never rename them, because the data
  pipeline maps documents to files by that numbering.
