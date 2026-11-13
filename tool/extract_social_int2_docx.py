"""Extract the canonical Integrated Social Studies 2 manuscripts for auditing.

The script is intentionally read-only with respect to the Word manuscripts.  It
serialises paragraphs and tables in document order so that the app data can be
compared with the 2026-11-05 source without relying on stale PDFs.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from docx import Document
from docx.table import Table
from docx.text.paragraph import Paragraph


ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "assets" / "social" / "int2"
OUTPUT_DIR = ROOT / "tmp" / "social_int2_extract"


def clean(text: str) -> str:
    text = text.replace("\u00a0", " ").replace("\u200b", "")
    return re.sub(r"[ \t]+", " ", text).strip()


def extract(path: Path) -> dict[str, object]:
    document = Document(path)
    blocks: list[dict[str, object]] = []
    for block in document.iter_inner_content():
        if isinstance(block, Paragraph):
            text = clean(block.text)
            if text:
                blocks.append(
                    {
                        "kind": "paragraph",
                        "style": block.style.name if block.style else "",
                        "text": text,
                    }
                )
        elif isinstance(block, Table):
            rows = [
                [clean(cell.text) for cell in row.cells]
                for row in block.rows
            ]
            blocks.append({"kind": "table", "rows": rows})
    return {"file": path.name, "blocks": blocks}


def main() -> int:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    paths = sorted(
        path
        for path in SOURCE_DIR.glob("INT2-??_*.docx")
        if ".bak_" not in path.name
    )
    if not paths:
        print(f"No canonical manuscripts found in {SOURCE_DIR}", file=sys.stderr)
        return 1

    for path in paths:
        payload = extract(path)
        output = OUTPUT_DIR / f"{path.stem}.json"
        output.write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    print(f"Extracted {len(paths)} documents to {OUTPUT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
