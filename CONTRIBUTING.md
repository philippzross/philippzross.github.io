# Repository Workflow

## Git Branch & Pull Request Protocol

Pushes to `main` automatically deploy to `https://www.philippzross.com` via GitHub Actions (`.github/workflows/hugo.yml`). To keep `main` clean and safe:

1. **Always start new work from an up-to-date `main`:**
   ```bash
   git checkout main
   git pull origin main
   git checkout -b feat/<short-description>
   ```
2. **Never push directly to `main`.** Commit changes on your feature branch.
3. **Push and open a Pull Request** targeting `main` when ready for review, then manually merge the PR on GitHub.

## Local Preview

- Preview the currently selected theme in `config.yml`:
  ```bash
  hugo server -D
  ```
- Build and preview all 10 minimalist design explorations together:
  ```bash
  ./scripts/build-showcase.sh
  python3 -m http.server -d .showcase 8080
  ```
  Then open `http://localhost:8080` in your browser.
