# `native` — compiled application family

Compiled native shells for the Pokédex corpus, grouped by form factor. Every
app in this tree is a platform binary built from committed source — no
runtime network access, no hotlinked assets.

## Families

| path | contents |
| --- | --- |
| [`desktop/`](./desktop/README.md) | Desktop shells — currently macOS (Pokebar AppKit team builder) |

## Shared contract

- **Bundle at build time**: metadata from
  `packages/landing/src/data/pocket-monsters.json`, sprites from
  `packages/assets/images/front/`. Apps are offline-complete once built.
- **Refresh outside the app**: the corpus is updated through the data
  package's sync pipeline before building, never downloaded by the app
  itself.
- **Thin shells**: platform code owns presentation and OS integration only;
  dataset knowledge stays in the shared artifacts so new shells do not
  reimplement lookup logic.
- New form-factor families (mobile, watch, …) belong in a sibling
  subdirectory here with the same contract and a row in the table above.
