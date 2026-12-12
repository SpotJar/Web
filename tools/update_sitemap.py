#!/usr/bin/env python3
"""Set <lastmod> in sitemap.xml to the real last-change date of each page.

The date is the last git commit that touched the page's HTML file. A file with
uncommitted changes gets today's date. Run from the repository root:

    python3 tools/update_sitemap.py
"""
import datetime
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = "https://spotjar.app/"
SITEMAP = ROOT / "sitemap.xml"


def page_file(url: str) -> Path:
    path = url.removeprefix(SITE).strip("/")
    return ROOT / path / "index.html" if path else ROOT / "index.html"


def last_modified(file: Path) -> str:
    rel = file.relative_to(ROOT).as_posix()
    dirty = subprocess.run(["git", "status", "--porcelain", "--", rel], cwd=ROOT,
                           capture_output=True, text=True).stdout.strip()
    if dirty:
        return datetime.date.today().isoformat()
    out = subprocess.run(["git", "log", "-1", "--format=%cs", "--", rel], cwd=ROOT,
                         capture_output=True, text=True).stdout.strip()
    return out or datetime.date.today().isoformat()


text = SITEMAP.read_text(encoding="utf-8")
text = re.sub(r"\n\s*<lastmod>[^<]*</lastmod>", "", text)


def add(match: re.Match) -> str:
    return f"{match.group(0)}\n    <lastmod>{last_modified(page_file(match.group(1)))}</lastmod>"


text = re.sub(r"<loc>([^<]+)</loc>", add, text)
SITEMAP.write_text(text, encoding="utf-8")
