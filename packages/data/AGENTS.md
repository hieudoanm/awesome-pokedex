# AGENTS.md — packages/data

Data package for awesome-pokedex. There are two data flows:

1. PokéAPI ingestion: `scripts/sync-pokeapi.ts` paginates
   `https://pokeapi.co/api/v2/pokemon/`, fetches every detail document, and
   writes `db/pokeapi.docslite` through the `docslite` CLI.
   `scripts/export-docslite-jsonl.ts` converts every docslite collection to
   `db/<collection>.jsonl`.
2. Curated-directory data: `resources.csv` (when present) is the canonical entry
   source for the awesome-list schema, validators and `to-*` exporters.

## Commands

```bash
pnpm sync:pokeapi             # PokéAPI → db/pokeapi.docslite (no image mirror)
pnpm export:docslite:jsonl    # db/pokeapi.docslite → db/*.jsonl
pnpm download:front-sprites   # db/pokemon.jsonl front_default → packages/assets/images/front
pnpm sync:pokeapi:images      # optional explicit sprite mirror, off by default
pnpm validate                 # curated schema/URL/duplicate checks
pnpm export:json              # curated CSV → JSON/public mirrors
pnpm export:sqlite            # curated CSV → SQLite
pnpm export:readme            # curated CSV → root README.md
pnpm test                     # node:test unit tests
pnpm typecheck                # tsc --noEmit
pnpm lint                     # prettier --check
pnpm format                   # prettier --write
```

## Conventions

- Scripts run natively on Node 26 type stripping — erasable TypeScript only.
- Keep PokéAPI payloads intact; importer additions use `_`-prefixed fields.
- PokéAPI `_id` is the decimal Pokémon id as a string because docslite requires
  string ids when supplied.
- Sprite URLs remain remote links in the documents. Do not mirror the full
  sprite corpus into `packages/assets` unless the user explicitly asks;
  `--download-images` is the opt-in escape hatch. The narrower
  `download:front-sprites` command mirrors only `front_default` files into
  `packages/assets/images/front/<id>.png` for offline app bundles.
- `db/*.docslite` and `db/*.jsonl` are generated local artifacts and stay
  gitignored; CI publishes refreshed copies as release assets. `.cache/` is a
  local resumable fetch cache and stays gitignored. Prettier also ignores `db/`
  because the files are large/generated.
- `pokeapi.docslite.lock` is docslite's advisory lock artifact; do not edit it.
- `DOCS_LITE_BIN` overrides the docslite executable used by the importer.
- For curated entries, never copy rows into the landing or hand-edit generated
  `README.md`, `resources.json` or `resources.db`.
