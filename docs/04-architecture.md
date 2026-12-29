# 04 — Architecture

## Packages

```
awesome-pokedex/
├── packages/
│   ├── data/       # sources of truth + validate/export scripts
│   └── landing/    # Next.js static export — renders the data
├── assets/         # branding pipeline (SVG masters → PNG/ICO)
├── docs/           # this series
└── .github/        # CI: landing deploy + resource health
```

## Layering

```
landing components → generated JSON artifacts → flat-file sources
```

- The landing reads generated JSON at build time; it never parses CSV
- Generated artifacts are committed; CI fails if stale
- No generated file is ever hand-edited

## Data flow

1. Contributor edits flat files in `packages/data`
2. `validate` checks schema + invariants
3. `export:*` regenerates JSON/SQLite/README
4. `next build` renders the static site from the JSON
5. GitHub Actions deploys `out/` to Pages
