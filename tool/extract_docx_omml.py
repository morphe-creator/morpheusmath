#!/usr/bin/env python3
"""Read DOCX paragraphs/tables while preserving common OMML math as text.

This is a read-only inspection helper. It never extracts or modifies the DOCX.
"""

from __future__ import annotations

import argparse
import re
import sys
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET


NS = {
    "w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main",
    "m": "http://schemas.openxmlformats.org/officeDocument/2006/math",
}
W = f"{{{NS['w']}}}"
M = f"{{{NS['m']}}}"


def _clean(text: str) -> str:
    text = text.replace("\u00a0", " ")
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r" *\n *", "\n", text)
    return text.strip()


def _children_text(node: ET.Element) -> str:
    return "".join(_node_text(child) for child in node)


def _first(node: ET.Element, tag: str) -> ET.Element | None:
    return node.find(tag, NS)


def _node_text(node: ET.Element) -> str:
    tag = node.tag

    if tag in {W + "t", M + "t"}:
        return node.text or ""
    if tag == W + "tab":
        return "\t"
    if tag in {W + "br", W + "cr"}:
        return "\n"

    if tag == M + "f":
        num = _first(node, "m:num")
        den = _first(node, "m:den")
        return f"({_children_text(num) if num is not None else ''})/({_children_text(den) if den is not None else ''})"
    if tag == M + "sSup":
        base = _first(node, "m:e")
        sup = _first(node, "m:sup")
        return f"{_children_text(base) if base is not None else ''}^({_children_text(sup) if sup is not None else ''})"
    if tag == M + "sSub":
        base = _first(node, "m:e")
        sub = _first(node, "m:sub")
        return f"{_children_text(base) if base is not None else ''}_({_children_text(sub) if sub is not None else ''})"
    if tag == M + "sSubSup":
        base = _first(node, "m:e")
        sub = _first(node, "m:sub")
        sup = _first(node, "m:sup")
        return (
            f"{_children_text(base) if base is not None else ''}"
            f"_({_children_text(sub) if sub is not None else ''})"
            f"^({_children_text(sup) if sup is not None else ''})"
        )
    if tag == M + "rad":
        degree = _first(node, "m:deg")
        expr = _first(node, "m:e")
        degree_text = _clean(_children_text(degree)) if degree is not None else ""
        prefix = "√" if not degree_text else f"{degree_text}√"
        return f"{prefix}({_children_text(expr) if expr is not None else ''})"
    if tag == M + "d":
        expr = _first(node, "m:e")
        return f"({_children_text(expr) if expr is not None else ''})"
    if tag == M + "nary":
        char = node.find(".//m:chr", NS)
        symbol = char.get(M + "val") if char is not None else "∑"
        sub = _first(node, "m:sub")
        sup = _first(node, "m:sup")
        expr = _first(node, "m:e")
        return (
            f"{symbol}_({_children_text(sub) if sub is not None else ''})"
            f"^({_children_text(sup) if sup is not None else ''})"
            f"({_children_text(expr) if expr is not None else ''})"
        )
    if tag == M + "func":
        name = _first(node, "m:fName")
        expr = _first(node, "m:e")
        return f"{_children_text(name) if name is not None else ''}({_children_text(expr) if expr is not None else ''})"
    if tag == M + "eqArr":
        rows = [_clean(_children_text(child)) for child in node if child.tag == M + "e"]
        return " { " + " ; ".join(row for row in rows if row) + " } "

    return _children_text(node)


def _paragraph_text(paragraph: ET.Element) -> str:
    return _clean(_children_text(paragraph))


def _table_text(table: ET.Element, index: int) -> list[str]:
    lines = [f"[TABLE {index}]"]
    for row_index, row in enumerate(table.findall("w:tr", NS), start=1):
        cells: list[str] = []
        for cell in row.findall("w:tc", NS):
            parts = [
                _paragraph_text(p)
                for p in cell.findall(".//w:p", NS)
                if _paragraph_text(p)
            ]
            cells.append(" / ".join(parts))
        lines.append(f"R{row_index}: " + " || ".join(cells))
    return lines


def extract(docx_path: Path) -> list[str]:
    with zipfile.ZipFile(docx_path) as archive:
        root = ET.fromstring(archive.read("word/document.xml"))

    body = root.find("w:body", NS)
    if body is None:
        return []

    lines: list[str] = []
    paragraph_index = 0
    table_index = 0
    for child in body:
        if child.tag == W + "p":
            text = _paragraph_text(child)
            if text:
                paragraph_index += 1
                lines.append(f"P{paragraph_index}: {text}")
        elif child.tag == W + "tbl":
            table_index += 1
            lines.extend(_table_text(child, table_index))
    return lines


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("docx", type=Path)
    args = parser.parse_args()

    if not args.docx.is_file():
        print(f"DOCX not found: {args.docx}", file=sys.stderr)
        return 2

    for line in extract(args.docx):
        print(line)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
