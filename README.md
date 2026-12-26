# Personal Website — Phil Ross

Minimalist personal website powered by plain Markdown files under `content/` and the custom `studio-notes` Hugo theme.

## Sections

- `content/_index.md` — Home
- `content/writing/` — Writing (index + individual Markdown essays)
- `content/research/_index.md` — Research
- `content/papers/_index.md` — Papers
- `content/books/_index.md` — Books
- `content/photos/_index.md` — Photos
- `content/other/_index.md` — Other

Site navigation and footer links (`Publications`, `Github`, `LinkedIn`, `Twitter`, `Bsky`) are configured in `config.yml`.

## Local Preview

```bash
hugo server -D --bind 127.0.0.1 --port 1313 --baseURL http://localhost:1313/
```

Then open `http://localhost:1313/` in your browser (if working on a remote machine, forward port `1313` over SSH with `ssh -N -L 1313:localhost:1313 <user>@<host>`).

## Verify Production Build

```bash
python3 scripts/verify-site.py
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the Git branch and Pull Request workflow.
