"""Check a slide manuscript against ../format.md (Python 3.9+, standard library only).

usage: check_manuscript.py MANUSCRIPT [--root DIR]

Prints one line per finding, `path:line: error|open: detail`, then `N error(s), M open item(s)`.
error: breaks the format or points at a missing file; fix it now (exit 1 while any remain).
open:  [TODO: ...], 未確定 and 作図依頼 items; legitimate while drafting, reported to the user (exit 0).
Manuscript paths resolve against --root, by default the folder that holds docs/ (else the manuscript's).
"""

import argparse
import re
import sys
from pathlib import Path

REQUIRED = ("claim", "sources", "layout", "out")
KEYS = (*REQUIRED, "labels", "frames", "crop")
FIGURE = re.compile(r"^図表[：:]\s*(.*)$")
FIGURE_BODY = re.compile(r"^`([^`]+)`\s+—\s+\S")
REQUEST = re.compile(r"^作図依頼[：:]\s*$")
ITEM = re.compile(r"^- ([a-z]+):\s*(.*)$")
TODO = re.compile(r"\[TODO:[^\]]*\]")
# Bare markers outside `code` spans; 未定義 (undefined) is a word, not the marker 未定.
OTHER_MARKER = re.compile(r"(?<![A-Za-z])(TODO|TBD)(?![A-Za-z])|未定(?!義)")
PATH = re.compile(r"`([^`]+)`")


def check(md: Path, root: Path) -> list[tuple[int, str, str]]:
    lines = md.read_text(encoding="utf-8").splitlines()
    found: list[tuple[int, str, str]] = []
    i = 0
    if lines[:1] == ["---"]:  # front matter
        i = next((j for j in range(1, len(lines)) if lines[j] == "---"), len(lines)) + 1
    fence = comment = False
    figures = 0  # 図表 / 作図依頼 lines on the current slide
    while i < len(lines):
        line, n = lines[i], i + 1
        i += 1
        if line.lstrip().startswith(("```", "~~~")):
            fence = not fence
            continue
        if fence:
            continue
        for marker in TODO.findall(line):
            found.append((n, "open", marker))
        if OTHER_MARKER.search(PATH.sub("", TODO.sub("", line))):
            found.append(
                (n, "error", "use [TODO: ...], 未確定： or 見積 (format.md, Markers)")
            )
        if "未確定" in line:
            found.append(
                (n, "open", "未確定: check that no other slide asserts the answer")
            )
        if comment or "<!--" in line:
            comment = "-->" not in line.split("<!--")[-1]
            continue
        if line == "---":
            figures = 0
        if FIGURE.match(line) or REQUEST.match(line):
            figures += 1
            if figures == 2:
                found.append(
                    (
                        n,
                        "error",
                        "more than one figure line on this slide (format.md: at most one)",
                    )
                )
        if line.startswith("# "):
            nxt = next((s for s in lines[i:] if s.strip()), "")
            if not nxt.startswith("## "):
                found.append(
                    (
                        n,
                        "error",
                        "title without its language-2 line (## ...) right after",
                    )
                )
        if m := FIGURE.match(line):
            body = FIGURE_BODY.match(m[1])
            if not body:
                found.append((n, "error", "図表 needs `path` — what to watch"))
            elif not (root / body[1]).exists():
                found.append((n, "error", f"figure not found: {body[1]}"))
        if REQUEST.match(line):
            fields = {}
            while i < len(lines) and lines[i].startswith("- "):
                if item := ITEM.match(lines[i]):
                    fields[item[1]] = item[2]
                else:
                    found.append(
                        (i + 1, "error", "作図依頼 line is not `- key: value`")
                    )
                i += 1
            if missing := [k for k in REQUIRED if k not in fields]:
                found.append(
                    (n, "error", f"作図依頼 missing key(s): {', '.join(missing)}")
                )
            if unknown := [k for k in fields if k not in KEYS]:
                found.append(
                    (n, "error", f"作図依頼 unknown key(s): {', '.join(unknown)}")
                )
            notes = [
                f"source not found: {p}"
                for p in PATH.findall(fields.get("sources", ""))
                if not (root / p).exists()
            ]
            out = PATH.findall(fields.get("out", ""))
            if out and (root / out[0]).exists():
                notes.append(
                    "out exists: if it is done, replace the block with a 図表 line"
                )
            detail = f"作図依頼 -> {out[0] if out else '?'}: {fields.get('claim', '?')}"
            found.append((n, "open", detail + "".join(f" ({x})" for x in notes)))
    return found


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("manuscript", type=Path)
    ap.add_argument("--root", type=Path)
    args = ap.parse_args()
    md: Path = args.manuscript
    if not md.is_file():
        print(f"check_manuscript: no such file: {md}", file=sys.stderr)
        return 2
    root = args.root or (
        md.resolve().parent.parent if md.resolve().parent.name == "docs" else md.parent
    )
    found = check(md, root)
    for n, kind, detail in sorted(found):
        print(f"{md}:{n}: {kind}: {detail}")
    errors = sum(kind == "error" for _, kind, _ in found)
    print(f"{errors} error(s), {len(found) - errors} open item(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
