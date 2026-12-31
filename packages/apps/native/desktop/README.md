# `native/desktop` — desktop applications

Native desktop shells for the Pokédex corpus. One subdirectory per platform,
each self-contained with its own build tooling.

## Platforms

| path | notes |
| --- | --- |
| [`macos/`](./macos/README.md) | Pokebar, AppKit + SwiftPM; macOS 13+ (Touch Bar output requires Touch Bar hardware) |

## Shared contract

- Desktop apps bundle the dataset at build time — no runtime network access:
  metadata from `packages/landing/src/data/pocket-monsters.json`, sprites from
  `packages/assets/images/front/`.
- The corpus must be refreshed **before** building (`make sprites` in the app
  directory delegates to the data package); stale corpora produce stale apps
  rather than runtime failures.
- New platform shells belong in their own subdirectory here, follow the same
  bundle-at-build contract, and add a row to the table above.
