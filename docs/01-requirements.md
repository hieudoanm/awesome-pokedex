# 01 — Requirements

## Functional

- FR-1: species, moves, abilities, types and items are stored as structured
  flat files (CSV/JSON) — never hardcoded in the landing
- FR-2: every entry validates against the schema in CI (types, stats ranges,
  generation, cross-references)
- FR-3: exports regenerate deterministically: `resources.json`, SQLite,
  README
- FR-4: the landing renders a searchable, filterable directory as a static
  export on GitHub Pages

## Non-functional

- NFR-1: deterministic, offline builds — no network in the render pipeline
- NFR-2: static export only; no API routes or server features
- NFR-3: data edits are small-reviewable diffs in flat files
- NFR-4: typecheck/lint/test gates pass on every change

## Platform matrix

| Surface | Target |
| --- | --- |
| Landing | GitHub Pages (static) |
| Data | pnpm workspace package, Node scripts |
