# 12 — Operations

## Recurring tasks

- New generations/releases: extend datasets, bump schema if needed
- Resource health: scheduled workflow reports dead URLs
- Dependency updates: Renovate (weekly batching, grouped non-major)

## Security posture

- Static site, no server surface, no telemetry
- Dependencies pinned; lockfile committed
- Never commit secrets or signing material (none exist)

## Failure modes

- Stale artifacts → CI freshness check fails; regenerate and commit
- Broken upstream data source → pin and vendor, don't fetch at build time
- Validation failure blocks merge — fix data, not the validator,
  unless the schema itself is wrong

## Conventions

- Conventional Commits enforced by commitlint
- Prettier via lint-staged on commit
