# Walkthrough: 10 Minimalist Website Designs & Markdown Setup

## Summary of Changes

All work was completed on a new local feature branch **`feat/minimalist-design-explorations`** branched off `main` (`bff0c5f`), with **no changes pushed to GitHub yet** as requested.

### Local Commits Created
1. **`0baa835`** — *Organize Markdown content across six sections and remove starter template files*
2. **`3b9d650`** — *Add 10 minimalist Hugo themes and local showcase previewer*

### 1. Repository, Tooling & Git Workflow
- Cloned `https://github.com/philippzross/philippzross.github.io.git` into the local workspace.
- Installed Hugo (`v0.173.1`) via Homebrew.
- Set repo-local Git identity: `user.name = "philippzross"`, `user.email = "philippzross@gmail.com"`.
- Added [CONTRIBUTING.md](CONTRIBUTING.md) documenting the branch-and-PR protocol and local preview workflow.
- Updated [.gitignore](.gitignore) to ignore `public/`, `resources/`, and `.showcase/`.
- Removed unused PaperMod starter template files (`courses/`, `data/`, `location.md`, `officehours.md`, sample `paper1..3`/`book1`, `hedgehog.jpeg`, `jmp.pdf`, `PaperMod`, `Website.Rproj`, tracked `public/` build output) and removed `bw-selfie.jpg` so no personal photo is referenced or served.

### 2. Pure-Markdown Content & Configuration
All 10 themes share a single Markdown source of truth configured in [config.yml](config.yml):

| Page / Section | File | Content |
|---|---|---|
| **Home** | [content/_index.md](content/_index.md) | Concise bio and site overview (no personal photo) |
| **Research** | [content/research/_index.md](content/research/_index.md) | Migrated Mendoza Lab, Adams Lab, and Llinás Lab research overview |
| **Papers** | [content/papers/_index.md](content/papers/_index.md) | Preprint, Ph.D. thesis, and selected publications + Google Scholar link |
| **Writing** | [content/writing/_index.md](content/writing/_index.md) | Section intro + two sample Markdown posts ([recreating-scientific-figures.md](content/writing/recreating-scientific-figures.md) featuring `D5-original.png` / `D5-modified.png`, and [notes-on-the-creative-side-of-science.md](content/writing/notes-on-the-creative-side-of-science.md)) |
| **Books** | [content/books/_index.md](content/books/_index.md) | Minimalist starter reading shelf |
| **Photos** | [content/photos/_index.md](content/photos/_index.md) | Visual study showcase using `D5-original.png` & `D5-modified.png` |
| **Other** | [content/other/_index.md](content/other/_index.md) | `ShinyPlasmo` app + placeholder for recreated paper figures and side projects |

**Links configured in `config.yml`:** Placeholder URLs for `LinkedIn`, `Twitter`, `Bluesky`, and `GitHub`, plus your real `Google Scholar` link.

### 3. The 10 Minimalist Hugo Themes

Each theme under `themes/` is self-contained (pure HTML templates + handcrafted CSS + Markdown link/image render hooks, zero JS dependencies):

| # | Theme | Vibe | Typography | Palette & Layout |
|---|---|---|---|---|
| **01** | [design-01-celine-editorial](themes/design-01-celine-editorial) | Warm Editorial (`celinehh.com`-inspired) | Helvetica Neue / Inter | Warm paper (`#FAF9F6`), charcoal (`#1C1B19`), ochre underlines; single column + wide breakout figures |
| **02** | [design-02-swiss-lab](themes/design-02-swiss-lab) | Swiss Exhibition | Pure Helvetica Neue | Alabaster (`#F7F7F4`), crisp ink (`#111`), vermilion (`#D9381E`); sticky numbered left rail + asymmetric grid |
| **03** | [design-03-lab-notebook](themes/design-03-lab-notebook) | Field & Bench Notebook | IBM Plex Sans + Mono | Vellum (`#F5F2EA`), espresso (`#231F1D`), pine-sage (`#2B5B4E`); left-gutter annotations + dot-grid figure mats |
| **04** | [design-04-natural-monograph](themes/design-04-natural-monograph) | Modern Monograph | Newsreader Serif + Sans | Linen (`#FBFBF7`), charcoal-olive (`#1E2420`), moss (`#3A5A40`); centered masthead + archival figure plates |
| **05** | [design-05-gallery-wall](themes/design-05-gallery-wall) | Minimalist Studio & Gallery | Plus Jakarta Sans / Helvetica | Gallery white (`#FDFDFD`), museum mat (`#F3F3F0`), graphite (`#18181B`); matted visual studies & 2-col photo wall |
| **06** | [design-06-evening-studio](themes/design-06-evening-studio) | Evening Studio (Dark) | Helvetica Neue / Inter + Mono | Warm charcoal (`#141413`), bone (`#EAE5DC`), amber (`#E2A557`); bright paper-mounted figures on dark canvas |
| **07** | [design-07-risograph-ink](themes/design-07-risograph-ink) | Risograph Indie Print | Work Sans + Space Mono | Unbleached paper (`#F9F5EE`), Prussian indigo (`#1B2C4E`), coral (`#E05A47`); dotted-leader TOC rows |
| **08** | [design-08-side-index](themes/design-08-side-index) | Dual-Pane Archive | Helvetica + Instrument Serif | Pure white + `#F6F6F3` fixed left sidebar, slate-blue (`#355C7D`) links, graceful serif headings |
| **09** | [design-09-plain-craft](themes/design-09-plain-craft) | Quiet Monospace Notebook | IBM Plex Mono | Warm stone (`#F4F2EC`), charcoal (`#252420`), rust (`#9E4F28`); slash-separated nav & dashed dividers |
| **10** | [design-10-studio-wash](themes/design-10-studio-wash) | Organic Editorial | Fraunces Serif + DM Sans | Cloud white (`#FAFBF9`), sea-glass teal (`#356D6F`), clay (`#BE6B4E`); soft pill nav & rounded tinted figure mats |

### 4. Interactive Local Showcase Previewer
- Built [scripts/build-showcase.sh](scripts/build-showcase.sh) to compile all 10 themes into `.showcase/01/`–`.showcase/10/` with a side-by-side comparison gallery (`.showcase/index.html`) that lets you flip all 10 live previews simultaneously across `Home`, `Research`, `Papers`, `Writing`, `Essay + Figures`, `Books`, `Photos`, and `Other`, plus a floating bottom-right switcher bar (with `[` / `]` keyboard shortcuts) injected *only* in `.showcase/` and never in production builds.

---

## Verification & Issues Caught

Ran [scripts/verify-designs.py](scripts/verify-designs.py) after building `.showcase/`:

- **Caught & fixed 3 real issues during testing:**
  1. Removed `languageCode` from `config.yml` (removed in Hugo v0.158+) so builds work cleanly on both local Hugo `v0.173.1` and `.github/workflows/hugo.yml` (`v0.128.0`).
  2. Trimmed leading `/` before passing paths to Hugo's `relURL` in `config.yml` and theme render hooks so subpath previews (`/01/`..`/10/`) and root production builds (`/`) both resolve every internal link and figure image without 404s.
  3. Trimmed trailing newline output in `render-link.html` across all 10 themes so inline Markdown links don't render an extra space before commas or periods.
- **Final automated check result:**
  ```
  ALL CHECKS PASSED: production build, 10 standalone themes, and .showcase/ verified.
  ```
  Confirmed:
  - Production `hugo --minify` builds cleanly with zero showcase markup leaked.
  - All 10 themes build cleanly with zero errors/warnings and render all 9 pages (`Home`, 6 sections, 2 writing posts), all 6 nav sections, and all 5 links.
  - Zero broken internal `href`/`src` attributes across `.showcase/01/`–`.showcase/10/`.
  - Zero occurrences of `bw-selfie`, `hedgehog`, `igelfeld`, or `olive oil` anywhere in generated HTML.

---

## How to Preview All 10 Designs Now

The `.showcase/` directory is already built and ready to serve locally:

```bash
python3 -m http.server -d .showcase 8080
```

Then open **`http://localhost:8080`** in your browser to browse all 10 designs side-by-side or inspect any design full-screen (press `[` and `]` to cycle through designs while staying on the same page).

Once you pick a favorite—or tell me which elements from different designs you'd like to blend—I can refine it, clean up the unused themes, and push the branch to open your Pull Request on GitHub.
