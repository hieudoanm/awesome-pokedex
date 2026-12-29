# @awesome-pokedex/data

Data package for awesome-pokedex. It contains the curated-directory dataset
scripts plus the generated PokéAPI corpus requested for the Pokédex.

## PokéAPI corpus

`scripts/sync-pokeapi.ts` paginates `https://pokeapi.co/api/v2/pokemon/`,
fetches every referenced Pokémon detail document, and writes the complete corpus
with docslite. Remote sprite URLs stay inside the Pokémon documents; images are
not downloaded by default.

```bash
pnpm sync:pokeapi             # refresh db/pokeapi.docslite
pnpm export:docslite:jsonl    # refresh db/*.jsonl from the docslite database
pnpm sync:pokeapi:images      # optional explicit sprite mirror (not default)
```

Generated outputs in `db/`:

- `pokeapi.docslite` — binary docslite database
  - `pokemon`: 1,351 complete PokéAPI detail documents, keyed by string `_id`
  - `sync_metadata`: latest sync counts and source metadata
- `pokemon.jsonl` — one Pokémon document per line
- `sync_metadata.jsonl` — one metadata document per line

The database files are generated but intentionally trackable in git. The
resumable API cache in `.cache/` is local-only and ignored. Set `DOCS_LITE_BIN`
to override the docslite executable path.

## Curated directory dataset

The curated-directory schema and validators live in `resources.ts`,
`schema.json`, `collections.json`, and the `scripts/to-*` exporters. Their
commands are:

```bash
pnpm validate       # schema/URL/duplicate checks
pnpm export:json    # resources CSV → JSON/public mirrors
pnpm export:sqlite  # resources CSV → SQLite
pnpm export:readme  # resources CSV → root README.md
pnpm typecheck      # tsc --noEmit
pnpm lint           # prettier --check
```

`resources.csv` is the canonical source for curated entries when that dataset is
present; never hand-edit its generated exports.
