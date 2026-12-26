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

## Local Preview & Verification

- Preview locally:
  ```bash
  hugo server -D --bind 127.0.0.1 --port 1313 --baseURL http://localhost:1313/
  ```
- Verify the production build and internal links:
  ```bash
  python3 scripts/verify-site.py
  ```
