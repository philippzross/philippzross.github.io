# AGENTS.md – personal website

**Guide for coding agents working in this repository. Read this before touching any files.**

### Golden rules

1. Never commit to master. Always git checkout -b <feature-branch> before editing and land via PR.
2. Don't silently work around any problems you find-note them. If you find a bug here, open a GitHub issue in this repo and link it from the PR.

### Git Branch & Pull Request Protocol

Pushes to `main` automatically deploy to `https://www.philippzross.com` via GitHub Actions (`.github/workflows/hugo.yml`). To keep `main` clean and safe:

1. **Always start new work from an up-to-date `main`:**
   ```bash
   git checkout main
   git pull origin main
   git checkout -b <feature-branch>
   ```
2. **Never push directly to `main`.** Commit changes on your feature branch.
3. **Push and open a Pull Request** targeting `main` when ready for review, then I will manually merge the PR on GitHub.

### Local Preview & Verification

- Preview locally:
  ```bash
  hugo server -D --bind 127.0.0.1 --port 1313 --baseURL http://localhost:1313/
  ```
- Verify the production build and internal links:
  ```bash
  python3 scripts/verify-site.py
  ```
