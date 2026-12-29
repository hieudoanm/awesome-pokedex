# 00 — Overview

Awesome Pokédex is a curated, machine-readable Pokédex: structured data on
Pokémon species, moves, abilities, types and related resources, validated
in CI and rendered as a fast static site on GitHub Pages.

## Scope

- Species data: names, types, base stats, evolution chains, generation
- Moves, abilities, items and type effectiveness
- Curated external resources: databases, APIs, tools, communities
- Derived artifacts: JSON, SQLite, README exports

## Non-goals

- Not a game engine, battle simulator or ROM-hacking toolkit
- Not a mirror of any single upstream database — curation with validation
- No server runtime, accounts or telemetry

## Shape

Same pipeline as the sibling awesome-* repos: `packages/data` holds the
CSV/JSON sources of truth and validation/export scripts; `packages/landing`
renders them as a searchable static export. See `docs/04-architecture.md`.
