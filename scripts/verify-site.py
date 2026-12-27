#!/usr/bin/env python3
"""Verify the production Hugo build for the studio-notes site."""

import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

REQUIRED_PAGES = [
    "index.html",
    "writing/index.html",
    "writing/writing-to-think/index.html",
    "research/index.html",
    "research/methane/index.html",
    "research/cytokines/index.html",
    "research/thesis/index.html",
    "research/new-genes/index.html",
    "research/plasmodium/index.html",
    "reads/index.html",
    "questions/index.html",
    "photos/index.html",
    "other/index.html",
]

EXPECTED_NAV_ORDER = ["Writing", "Research", "Reads", "Questions", "Photos", "Other"]

EXPECTED_RESEARCH_ORDER = [
    "/research/methane/",
    "/research/cytokines/",
    "/research/thesis/",
    "/research/new-genes/",
    "/research/plasmodium/",
]

EXPECTED_FOOTER_LINKS = [
    ("Publications", "https://scholar.google.com/citations?user=cairIiQAAAAJ&hl=en"),
    ("Github", "https://github.com/philippzross"),
    ("LinkedIn", "https://www.linkedin.com/in/philippross/"),
    ("Twitter", "https://x.com/philippzross"),
    ("Bsky", "https://bsky.app/profile/philippzross.com"),
]

FORBIDDEN_TOKENS = ["bw-selfie", "hedgehog", "igelfeld", "olive oil", "/placeholder", "showcase-switcher"]


def main() -> int:
    errors: list[str] = []
    tmp_dir = pathlib.Path(tempfile.mkdtemp(prefix="hugo-verify-"))
    try:
        prod_out = tmp_dir / "public"
        res = subprocess.run(
            [
                "hugo",
                "--source",
                str(ROOT),
                "--minify",
                "--baseURL",
                "/",
                "--destination",
                str(prod_out),
            ],
            capture_output=True,
            text=True,
        )
        if res.returncode != 0:
            errors.append(f"Hugo build failed:\n{res.stdout}\n{res.stderr}")
            return _report(errors)

        # 1. Check required pages and forbidden tokens
        for rel in REQUIRED_PAGES:
            page = prod_out / rel
            if not page.is_file():
                errors.append(f"Missing required page: {rel}")
                continue
            text = page.read_text(encoding="utf-8")
            lower = text.lower()
            for token in FORBIDDEN_TOKENS:
                if token in lower:
                    errors.append(f"Forbidden token '{token}' found in {rel}")

        # 2. Check nav order, RECENT margin label, and colophon footer links on homepage
        home_html = (prod_out / "index.html").read_text(encoding="utf-8")

        nav_match = re.search(
            r'<nav class=nb-nav[^>]*>(.*?)</nav>|<nav class="nb-nav"[^>]*>(.*?)</nav>',
            home_html,
            flags=re.S,
        )
        if not nav_match:
            errors.append("Could not find .nb-nav element in index.html")
        else:
            nav_inner = nav_match.group(1) or nav_match.group(2)
            nav_labels = re.findall(r">([^<]+)</a>", nav_inner)
            if nav_labels != EXPECTED_NAV_ORDER:
                errors.append(f"Nav order mismatch: expected {EXPECTED_NAV_ORDER}, got {nav_labels}")

        if "RECENT" not in home_html:
            errors.append("Expected 'RECENT' margin label missing from index.html")
        if "LAB NOTEBOOK" in home_html or "top-dots" in home_html:
            errors.append("Legacy Design 03 header elements found in index.html")

        if "colophon-ornament" not in home_html or "✦" not in home_html:
            errors.append("Expected colophon ornament '✦' missing from footer")

        footer_match = re.search(
            r'<nav class=colophon-links[^>]*>(.*?)</nav>|<nav class="colophon-links"[^>]*>(.*?)</nav>',
            home_html,
            flags=re.S,
        )
        if not footer_match:
            errors.append("Could not find .colophon-links element in index.html")
        else:
            footer_inner = footer_match.group(1) or footer_match.group(2)
            found_links = []
            for m in re.finditer(r"<a\s+([^>]+)>([^<]+)</a>", footer_inner):
                attrs, label = m.group(1), m.group(2)
                href_m = re.search(r'href=(?:"([^"]+)"|([^\s>]+))', attrs)
                href = (href_m.group(1) or href_m.group(2)) if href_m else ""
                found_links.append((label, href.replace("&amp;", "&")))
            if found_links != EXPECTED_FOOTER_LINKS:
                errors.append(
                    f"Footer links mismatch:\n  expected: {EXPECTED_FOOTER_LINKS}\n  got:      {found_links}"
                )

        # 3. Check Research section ordering and absence of duplicate headings
        research_html = (prod_out / "research/index.html").read_text(encoding="utf-8")
        if "<h3" in research_html:
            errors.append("Unexpected duplicate <h3> headings found in research/index.html")
        research_hrefs = re.findall(r'href=(?:"(/research/[^"]+)"|(/research/[^\s>]+))', research_html)
        research_list = [a or b for a, b in research_hrefs if (a or b) != "/research/"]
        if research_list != EXPECTED_RESEARCH_ORDER:
            errors.append(
                f"Research order mismatch:\n  expected: {EXPECTED_RESEARCH_ORDER}\n  got:      {research_list}"
            )

        # 4. Verify all internal href/src resolve to existing built files
        for html_file in prod_out.rglob("*.html"):
            content = html_file.read_text(encoding="utf-8")
            for m in re.finditer(r'(?:href|src)=(?:"(/[^"]*)"|(/[^\s>]+))', content):
                target = m.group(1) or m.group(2)
                if target == "/":
                    continue
                candidate = prod_out / target.lstrip("/")
                if candidate.is_dir():
                    candidate = candidate / "index.html"
                if not candidate.is_file():
                    errors.append(f"Broken internal link '{target}' in {html_file.relative_to(prod_out)}")

    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)

    return _report(errors)


def _report(errors: list[str]) -> int:
    if errors:
        print("VERIFICATION FAILED:")
        for err in errors:
            print("  -", err)
        return 1
    print("ALL CHECKS PASSED: production build, nav order, research order, footer links, and internal links verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
