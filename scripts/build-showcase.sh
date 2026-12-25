#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${ROOT_DIR}/.showcase"

rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}"

DESIGNS=(
  "01|design-01-celine-editorial|Warm Editorial|Helvetica Neue / Inter|Quiet text-first essayist vibe inspired by celinehh.com with warm paper tones and ochre underlines.|#FAF9F6,#1C1B19,#B45309"
  "02|design-02-swiss-lab|Swiss Exhibition|Helvetica Neue (pure)|Structured asymmetric Swiss monograph grid with sticky numbered left rail and vermilion accents.|#F7F7F4,#111111,#D9381E"
  "03|design-03-lab-notebook|Field & Bench Notebook|IBM Plex Sans + Mono|Tactile lab journal with left-gutter annotations, pine-sage accents, and dot-grid figure mats.|#F5F2EA,#231F1D,#2B5B4E"
  "04|design-04-natural-monograph|Modern Monograph|Newsreader Serif + Sans|Timeless natural-history press proportions with centered masthead and archival figure plates.|#FBFBF7,#1E2420,#3A5A40"
  "05|design-05-gallery-wall|Minimalist Studio & Gallery|Plus Jakarta Sans / Helvetica|Airy gallery wall with generous museum matting around recreated scientific figures and photos.|#FDFDFD,#F3F3F0,#18181B"
  "06|design-06-evening-studio|Evening Studio (Dark)|Helvetica Neue / Inter + Mono|Calm warm-charcoal dark canvas with soft amber highlights where bright figures stand out.|#141413,#EAE5DC,#E2A557"
  "07|design-07-risograph-ink|Risograph Indie Print|Work Sans + Space Mono|Playful, restrained print-studio palette in Prussian indigo and persimmon coral with dotted TOCs.|#F9F5EE,#1B2C4E,#E05A47"
  "08|design-08-side-index|Dual-Pane Archive|Helvetica + Instrument Serif|Calm permanent left sidebar for instant hopping across sections with graceful serif headings.|#FFFFFF,#F6F6F3,#355C7D"
  "09|design-09-plain-craft|Quiet Monospace Notebook|IBM Plex Mono|Warm stone paper and honest plain-Markdown craft softened with dashed rules and rust accents.|#F4F2EC,#252420,#9E4F28"
  "10|design-10-studio-wash|Organic Editorial|Fraunces Serif + DM Sans|Breezy sans-serif body warmed by soft serif titles and subtle sea-glass and terracotta accents.|#FAFBF9,#356D6F,#BE6B4E"
)

echo "Building all 10 minimalist themes into ${OUT_DIR}..."

for entry in "${DESIGNS[@]}"; do
  IFS='|' read -r num theme title fonts desc colors <<< "${entry}"
  echo "  [${num}] ${theme}..."
  hugo \
    --source "${ROOT_DIR}" \
    --theme "${theme}" \
    --baseURL "/${num}/" \
    --destination "${OUT_DIR}/${num}" > /dev/null
done

python3 - "${OUT_DIR}" "${DESIGNS[@]}" <<'PYEOF'
import html
import json
import pathlib
import sys

out_dir = pathlib.Path(sys.argv[1])
raw_entries = sys.argv[2:]

designs = []
for entry in raw_entries:
    num, theme, title, fonts, desc, colors = entry.split("|")
    designs.append({
        "num": num,
        "theme": theme,
        "title": title,
        "fonts": fonts,
        "desc": desc,
        "colors": colors.split(","),
    })

designs_json = json.dumps(designs)

switcher_template = """
<!-- Local Showcase Switcher (injected only in .showcase/, never in production builds) -->
<style id="showcase-switcher-style">
  #showcase-switcher {
    position: fixed;
    right: 16px;
    bottom: 16px;
    z-index: 99999;
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 6px 8px;
    border-radius: 999px;
    background: rgba(20, 20, 19, 0.92);
    color: #f5f5f3;
    border: 1px solid rgba(255, 255, 255, 0.16);
    box-shadow: 0 8px 28px rgba(0, 0, 0, 0.24);
    font: 12px/1 "Helvetica Neue", Helvetica, Arial, sans-serif;
    backdrop-filter: blur(8px);
  }
  #showcase-switcher a,
  #showcase-switcher button,
  #showcase-switcher select {
    font: inherit;
    color: #f5f5f3;
    background: transparent;
    border: none;
    cursor: pointer;
    text-decoration: none;
    padding: 4px 7px;
    border-radius: 999px;
  }
  #showcase-switcher a:hover,
  #showcase-switcher button:hover {
    background: rgba(255, 255, 255, 0.14);
  }
  #showcase-switcher select {
    background: rgba(255, 255, 255, 0.1);
    padding: 4px 8px;
    max-width: 190px;
  }
  #showcase-switcher select option {
    color: #111;
    background: #fff;
  }
  #showcase-switcher .sw-sep {
    width: 1px;
    height: 14px;
    background: rgba(255, 255, 255, 0.2);
  }
</style>
<div id="showcase-switcher" aria-label="Design switcher">
  <button type="button" id="sw-prev" title="Previous design ([)">&larr;</button>
  <select id="sw-select" aria-label="Choose design"></select>
  <button type="button" id="sw-next" title="Next design (])">&rarr;</button>
  <span class="sw-sep" aria-hidden="true"></span>
  <a href="/" title="Back to all 10 designs">All 10</a>
</div>
<script>
(function() {
  if (window.self !== window.top) {
    var el = document.getElementById("showcase-switcher");
    if (el) el.style.display = "none";
    return;
  }
  var designs = __DESIGNS_JSON__;
  var match = window.location.pathname.match(/^\/(\d{2})(\/.*)?$/);
  var current = match ? match[1] : "__CURRENT_NUM__";
  var rest = match && match[2] ? match[2] : "/";
  var sel = document.getElementById("sw-select");
  designs.forEach(function(d) {
    var opt = document.createElement("option");
    opt.value = d.num;
    opt.textContent = d.num + " \u2014 " + d.title;
    if (d.num === current) opt.selected = true;
    sel.appendChild(opt);
  });
  function go(num) {
    window.location.href = "/" + num + rest;
  }
  sel.addEventListener("change", function() { go(sel.value); });
  var idx = designs.findIndex(function(d) { return d.num === current; });
  document.getElementById("sw-prev").addEventListener("click", function() {
    go(designs[(idx - 1 + designs.length) % designs.length].num);
  });
  document.getElementById("sw-next").addEventListener("click", function() {
    go(designs[(idx + 1) % designs.length].num);
  });
  document.addEventListener("keydown", function(e) {
    if (e.target && (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA" || e.target.tagName === "SELECT")) return;
    if (e.key === "[") go(designs[(idx - 1 + designs.length) % designs.length].num);
    if (e.key === "]") go(designs[(idx + 1) % designs.length].num);
  });
})();
</script>
"""

for d in designs:
    sub_dir = out_dir / d["num"]
    snippet = switcher_template.replace("__DESIGNS_JSON__", designs_json).replace("__CURRENT_NUM__", d["num"])
    for html_file in sub_dir.rglob("*.html"):
        text = html_file.read_text(encoding="utf-8")
        if "</body>" in text and "showcase-switcher" not in text:
            text = text.replace("</body>", snippet + "\n</body>", 1)
            html_file.write_text(text, encoding="utf-8")

cards_html = []
for d in designs:
    swatches = "".join(
        f'<span class="swatch" style="background:{html.escape(c)}" title="{html.escape(c)}"></span>'
        for c in d["colors"]
    )
    cards_html.append(f"""
    <article class="card" data-num="{d['num']}">
      <div class="card-head">
        <div>
          <div class="card-kicker">Design {d['num']} · <code>{html.escape(d['theme'])}</code></div>
          <h2><a href="/{d['num']}/" target="_blank" rel="noopener">{html.escape(d['title'])}</a></h2>
        </div>
        <div class="swatches">{swatches}</div>
      </div>
      <p class="card-desc">{html.escape(d['desc'])}</p>
      <div class="card-meta">Type: {html.escape(d['fonts'])}</div>
      <div class="preview-box">
        <iframe class="preview-frame" data-base="/{d['num']}" src="/{d['num']}/" title="Preview of {html.escape(d['title'])}" loading="lazy"></iframe>
      </div>
      <div class="card-actions">
        <a class="open-btn" href="/{d['num']}/">Open full design →</a>
        <div class="quick-links">
          <a href="/{d['num']}/research/">Research</a>
          <a href="/{d['num']}/papers/">Papers</a>
          <a href="/{d['num']}/writing/">Writing</a>
          <a href="/{d['num']}/books/">Books</a>
          <a href="/{d['num']}/photos/">Photos</a>
          <a href="/{d['num']}/other/">Other</a>
        </div>
      </div>
    </article>
    """)

index_html = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Phil Ross — 10 Minimalist Website Designs</title>
  <style>
    :root {{
      --bg: #F4F4F1;
      --card: #FFFFFF;
      --ink: #171716;
      --muted: #656560;
      --rule: #E3E3DD;
    }}
    *, *::before, *::after {{ box-sizing: border-box; }}
    body {{
      margin: 0;
      background: var(--bg);
      color: var(--ink);
      font-family: "Helvetica Neue", Helvetica, Arial, sans-serif;
      -webkit-font-smoothing: antialiased;
    }}
    .wrap {{
      max-width: 1320px;
      margin: 0 auto;
      padding: 2.5rem 1.75rem 5rem;
    }}
    header {{
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: flex-end;
      gap: 1.5rem;
      padding-bottom: 1.5rem;
      margin-bottom: 2rem;
      border-bottom: 1px solid var(--rule);
    }}
    h1 {{
      margin: 0 0 0.45rem;
      font-size: 1.65rem;
      font-weight: 600;
      letter-spacing: -0.025em;
    }}
    .sub {{
      margin: 0;
      color: var(--muted);
      font-size: 0.94rem;
      max-width: 60ch;
      line-height: 1.5;
    }}
    .page-picker {{
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 0.35rem;
    }}
    .picker-label {{
      font-size: 0.78rem;
      color: var(--muted);
      margin-right: 0.4rem;
      text-transform: uppercase;
      letter-spacing: 0.06em;
    }}
    .page-picker button {{
      border: 1px solid var(--rule);
      background: var(--card);
      color: var(--ink);
      font: 0.82rem/1 "Helvetica Neue", Helvetica, Arial, sans-serif;
      padding: 0.45rem 0.75rem;
      border-radius: 999px;
      cursor: pointer;
    }}
    .page-picker button.is-active {{
      background: var(--ink);
      color: #fff;
      border-color: var(--ink);
    }}
    .grid {{
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 1.75rem;
    }}
    .card {{
      background: var(--card);
      border: 1px solid var(--rule);
      border-radius: 10px;
      padding: 1.25rem;
      display: flex;
      flex-direction: column;
      gap: 0.7rem;
    }}
    .card-head {{
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 1rem;
    }}
    .card-kicker {{
      font-size: 0.75rem;
      color: var(--muted);
      margin-bottom: 0.2rem;
    }}
    .card-kicker code {{
      font-size: 0.74rem;
      background: #F1F1EC;
      padding: 0.1rem 0.35rem;
      border-radius: 4px;
    }}
    .card h2 {{
      margin: 0;
      font-size: 1.12rem;
      font-weight: 600;
      letter-spacing: -0.015em;
    }}
    .card h2 a {{
      color: var(--ink);
      text-decoration: none;
    }}
    .card h2 a:hover {{
      text-decoration: underline;
    }}
    .swatches {{
      display: flex;
      gap: 5px;
      padding-top: 2px;
    }}
    .swatch {{
      width: 16px;
      height: 16px;
      border-radius: 50%;
      border: 1px solid rgba(0, 0, 0, 0.14);
      display: inline-block;
    }}
    .card-desc {{
      margin: 0;
      font-size: 0.88rem;
      color: var(--muted);
      line-height: 1.48;
    }}
    .card-meta {{
      font-size: 0.78rem;
      color: var(--ink);
      opacity: 0.8;
    }}
    .preview-box {{
      position: relative;
      width: 100%;
      aspect-ratio: 16 / 10;
      overflow: hidden;
      border: 1px solid var(--rule);
      border-radius: 6px;
      background: #fafafa;
    }}
    .preview-frame {{
      width: 200%;
      height: 200%;
      border: 0;
      transform: scale(0.5);
      transform-origin: 0 0;
      pointer-events: auto;
    }}
    .card-actions {{
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: center;
      gap: 0.65rem;
      padding-top: 0.25rem;
    }}
    .open-btn {{
      font-size: 0.84rem;
      font-weight: 600;
      color: var(--ink);
      text-decoration: none;
    }}
    .open-btn:hover {{
      text-decoration: underline;
    }}
    .quick-links {{
      display: flex;
      flex-wrap: wrap;
      gap: 0.35rem 0.65rem;
      font-size: 0.76rem;
    }}
    .quick-links a {{
      color: var(--muted);
      text-decoration: none;
    }}
    .quick-links a:hover {{
      color: var(--ink);
      text-decoration: underline;
    }}
    @media (max-width: 960px) {{
      .grid {{ grid-template-columns: 1fr; }}
    }}
  </style>
</head>
<body>
  <div class="wrap">
    <header>
      <div>
        <h1>10 Minimalist Website Designs — Phil Ross</h1>
        <p class="sub">All 10 themes render the exact same Markdown files in <code>content/</code> with all six sections and five links. Use the buttons to preview any page across all 10 designs simultaneously, or open any design full-screen (press <code>[</code> / <code>]</code> to cycle).</p>
      </div>
      <div class="page-picker" role="group" aria-label="Preview page across all designs">
        <span class="picker-label">Preview page:</span>
        <button type="button" class="is-active" data-path="/">Home</button>
        <button type="button" data-path="/research/">Research</button>
        <button type="button" data-path="/papers/">Papers</button>
        <button type="button" data-path="/writing/">Writing</button>
        <button type="button" data-path="/writing/recreating-scientific-figures/">Essay + Figures</button>
        <button type="button" data-path="/books/">Books</button>
        <button type="button" data-path="/photos/">Photos</button>
        <button type="button" data-path="/other/">Other</button>
      </div>
    </header>

    <section class="grid">
      {''.join(cards_html)}
    </section>
  </div>

  <script>
    (function() {{
      var buttons = document.querySelectorAll(".page-picker button");
      var frames = document.querySelectorAll(".preview-frame");
      buttons.forEach(function(btn) {{
        btn.addEventListener("click", function() {{
          buttons.forEach(function(b) {{ b.classList.remove("is-active"); }});
          btn.classList.add("is-active");
          var path = btn.getAttribute("data-path");
          frames.forEach(function(frame) {{
            frame.src = frame.getAttribute("data-base") + path;
          }});
        }});
      }});
    }})();
  </script>
</body>
</html>
"""

(out_dir / "index.html").write_text(index_html, encoding="utf-8")
print(f"Showcase generated at {out_dir / 'index.html'}")
PYEOF
