# awesome-pokedex data release

Machine-readable Pokédex artifacts, regenerated from [PokéAPI](https://pokeapi.co) by CI.

## Downloads

| File | Format | Contents |
| --- | --- | --- |
| [`pokeapi.docslite`](../../releases/latest/download/pokeapi.docslite) | [docslite](https://github.com/hieudoanm/docslite) database | Full PokéAPI Pokémon detail documents in a single-file embedded database — queryable with the `docslite` CLI or library |
| [`pokemon.jsonl`](../../releases/latest/download/pokemon.jsonl) | JSON Lines | One JSON document per line — the same Pokémon detail documents, ready for streaming ingestion into any pipeline |

## Usage

```bash
# docslite — query directly
docslite --db pokeapi.docslite find pokemon '{"name":"pikachu"}'

# jsonl — stream into anything
curl -L -o pokemon.jsonl https://github.com/hieudoanm/awesome-pokedex/releases/latest/download/pokemon.jsonl
head -1 pokemon.jsonl | jq .name
```

## Provenance

- Source: [PokéAPI](https://pokeapi.co) (`/api/v2/pokemon` index + detail documents)
- Pipeline: `packages/data` in this repo — `sync:pokeapi` ingests into docslite with a resumable cache; `export-docslite-jsonl` distils the JSONL mirror
- Sprite URLs inside documents point at the upstream [PokeAPI/sprites](https://github.com/PokeAPI/sprites) repository
- PokéAPI data is BSD-licensed; Pokémon names/sprites are © Nintendo/Creatures Inc./GAME FREAK inc. — this artifact is a technical mirror, not a license grant
