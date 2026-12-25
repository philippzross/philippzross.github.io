# Personal Website — Phil Ross

Minimalist personal website powered by plain Markdown files under `content/` and Hugo static templates.

## Sections

- `content/_index.md` — Home
- `content/research/_index.md` — Research
- `content/papers/_index.md` — Papers
- `content/writing/` — Writing (index + individual Markdown essays)
- `content/books/_index.md` — Books
- `content/photos/_index.md` — Photos
- `content/other/_index.md` — Other

Site navigation and external links (`LinkedIn`, `Twitter`, `Bluesky`, `GitHub`, `Google Scholar`) are configured in `config.yml`.

## Preview All 10 Minimalist Designs Locally

```bash
./scripts/build-showcase.sh
python3 -m http.server -d .showcase 8080
```

Then open `http://localhost:8080` to compare all 10 themes side-by-side or explore any design full-screen (press `[` and `]` to cycle designs while staying on the same page).

## Preview a Single Theme

```bash
hugo server --theme design-01-celine-editorial
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the Git branch and Pull Request workflow.
