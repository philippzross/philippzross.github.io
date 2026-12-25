#!/usr/bin/env python3
"""Verify all 10 Hugo minimalist themes and the local showcase build."""

import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
THEMES = [
    "design-01-celine-editorial",
    "design-02-swiss-lab",
    "design-03-lab-notebook",
    "design-04-natural-monograph",
    "design-05-gallery-wall",
    "design-06-evening-studio",
    "design-07-risograph-ink",
    "design-08-side-index",
    "design-09-plain-craft",
    "design-10-studio-wash",
]

REQUIRED_PAGES = [
    "index.html",
    "research/index.html",
    "papers/index.html",
    "writing/index.html",
    "writing/recreating-scientific-figures/index.html",
    "writing/notes-on-the-creative-side-of-science/index.html",
    "books/index.html",
    "photos/index.html",
    "other/index.html",
]

REQUIRED_SECTIONS = ["Research", "Papers", "Writing", "Books", "Photos", "Other"]
REQUIRED_LINKS = ["LinkedIn", "Twitter", "Bluesky", "GitHub", "Google Scholar"]
FORBIDDEN_TOKENS = ["bw-selfie", "hedgehog", "igelfeld", "olive oil"]

errors = []


def check_html_dir(label: str, build_dir: pathlib.Path, expect_switcher: bool) -> None:
    for rel in REQUIRED_PAGES:
        page = build_dir / rel
        if not page.is_file():
            errors.append(f"[{label}] Missing required page: {rel}")
            continue
        html_text = page.read_text(encoding="utf-8")

        for token in FORBIDDEN_TOKENS:
            if token in html_text.lower():
                errors.append(f"[{label}] Forbidden token '{token}' found in {rel}")

        if expect_switcher and "showcase-switcher" not in html_text:
            errors.append(f"[{label}] Expected showcase switcher missing in {rel}")
        if not expect_switcher and "showcase-switcher" in html_text:
            errors.append(f"[{label}] Unexpected showcase switcher leaked into production build {rel}")

    home_html = (build_dir / "index.html").read_text(encoding="utf-8")
    for sec in REQUIRED_SECTIONS:
        if sec not in home_html:
            errors.append(f"[{label}] Missing section label '{sec}' on homepage")
    for link in REQUIRED_LINKS:
        if link not in home_html:
            errors.append(f"[{label}] Missing external link '{link}' on homepage")


def main() -> int:
    tmp_dir = pathlib.Path(tempfile.mkdtemp(prefix="hugo-verify-"))
    try:
        # 1. Production default build (exact match for .github/workflows/hugo.yml)
        prod_out = tmp_dir / "prod"
        res = subprocess.run(
            ["hugo", "--source", str(ROOT), "--minify", "--destination", str(prod_out)],
            capture_output=True,
            text=True,
        )
        if res.returncode != 0:
            errors.append(f"[prod] Hugo build failed:\n{res.stdout}\n{res.stderr}")
        else:
            check_html_dir("prod", prod_out, expect_switcher=False)

        # 2. Each of the 10 themes built independently at root
        for theme in THEMES:
            out = tmp_dir / theme
            res = subprocess.run(
                [
                    "hugo",
                    "--source",
                    str(ROOT),
                    "--theme",
                    theme,
                    "--minify",
                    "--destination",
                    str(out),
                ],
                capture_output=True,
                text=True,
            )
            if res.returncode != 0:
                errors.append(f"[{theme}] Hugo build failed:\n{res.stdout}\n{res.stderr}")
                continue
            check_html_dir(theme, out, expect_switcher=False)

        # 3. Verify .showcase/ outputs and check all internal local links & images resolve
        showcase_dir = ROOT / ".showcase"
        if not (showcase_dir / "index.html").is_file():
            errors.append("[showcase] Missing .showcase/index.html")
        else:
            for idx in range(1, 11):
                num = f"{idx:02d}"
                sub = showcase_dir / num
                check_html_dir(f"showcase/{num}", sub, expect_switcher=True)
                for html_file in sub.rglob("*.html"):
                    content = html_file.read_text(encoding="utf-8")
                    # Strip injected script before regex-scanning href/src attributes
                    body_only = re.sub(r"<script>.*?</script>", "", content, flags=re.S)
                    for attr, target in re.findall(r'(href|src)="(/[^"]*)"', body_only):
                        if target == "/":
                            continue
                        rel_target = target.lstrip("/")
                        candidate = showcase_dir / rel_target
                        if candidate.is_dir():
                            candidate = candidate / "index.html"
                        if not candidate.is_file():
                            errors.append(
                                f"[showcase/{num}] Broken {attr}='{target}' in {html_file.relative_to(showcase_dir)}"
                            )

    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)

    if errors:
        print("VERIFICATION FAILED:")
        for err in errors:
            print("  -", err)
        return 1

    print(f"ALL CHECKS PASSED: production build, {len(THEMES)} standalone themes, and .showcase/ verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
