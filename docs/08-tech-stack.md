# 08 — Tech stack

| Layer | Choice |
| --- | --- |
| Landing | Next.js 16 + React 19, static export, Tailwind CSS 4 + DaisyUI 5 |
| Workspace | pnpm 12 + Node 26, Turborepo |
| Data | CSV/JSON flat files, Node validation/export scripts |
| Tests | vitest + coverage thresholds |
| CI | GitHub Actions; Pages deploy via Actions |
| Lint/format | eslint + prettier, husky + lint-staged, commitlint |

## Rationale

Same stack as the sibling awesome-* repos — components, CI and conventions
are shared, so maintenance scales across the fleet.
