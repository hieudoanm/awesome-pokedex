# 09 — Testing strategy

## Data package

- Schema validation tests: controlled vocabularies, ranges, references
- Parser round-trip tests incl. derived fields
- Export determinism: regenerating produces byte-identical output

## Landing

- Component smoke tests for every route (vitest)
- Coverage thresholds enforced per package
- Static gates: typecheck, eslint, prettier

## CI

- `ci-landing.yaml` — quality + build + deploy to Pages
- `resource-health.yaml` — scheduled URL health checks
