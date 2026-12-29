# 11 — Deployment

## Landing

- GitHub Actions build → static `out/` → GitHub Pages
- `basePath` is `/awesome-pokedex` in production
- Deploys on push to master when landing/data/workflow paths change

## Data artifacts

- Committed generated artifacts are the distribution mechanism
- No package registry publishing initially

## Signing/secrets

- No signing, no secrets, no tokens beyond the default `GITHUB_TOKEN`
