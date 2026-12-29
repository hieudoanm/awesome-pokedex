# 05 — Data model

## Entities

- **Species**: id (national dex number), name, types, base stats
  (hp/attack/defense/sp-atk/sp-def/speed), generation, evolution references
- **Move**: id, name, type, category (physical/special/status), power,
  accuracy, pp
- **Ability**: id, name, description
- **Type**: id, name, effectiveness relations
- **Resource**: curated external link with metadata (per the awesome-*
  resource schema)

## Invariants

- Species ids are stable and unique; never renumbered
- Types come from the controlled vocabulary of 18 types
- Base stats are integers in a sane range; totals consistent
- Evolution references must resolve to existing species ids
- Empty metadata stays empty — never inferred

## Derived fields

Slugs/types are derived at parse time, not stored redundantly.
