from __future__ import annotations

import csv
import hashlib
import json
import re
import shutil
from copy import deepcopy
from datetime import datetime
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.text.paragraph import Paragraph


ROOT = Path(__file__).resolve().parents[1]
DOC_ROOT = ROOT / "docs" / "english_grammar"
APPLIED = DOC_ROOT / "applied_manuscripts"
SERVER_DOCX = DOC_ROOT / "server_content" / "docx"
EXPORT = DOC_ROOT / "_p1_export"
MANIFEST = DOC_ROOT / "grammar_app_map_manifest.csv"
CATALOG = APPLIED / "catalog.json"
STAMP = "20261101"

CONTENT_REFRESH = {
    "E-GR-B-QTY",
    "E-GR-D-49C",
    "E-GR-D-50",
    "E-GR-D-51",
    "E-GR-D-52X",
    "E-GR-D-58",
    "E-GR-D-59",
}

H1_TEXTS = {
    "학습 목표",
    "개념정리",
    "용어정리",
    "개념확인",
    "영작 연습",
    "정답 · 해설",
    "정답·해설",
}


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def backup(path: Path) -> Path:
    for code in range(ord("a"), ord("z") + 1):
        candidate = path.with_name(path.name + f".bak_{STAMP}{chr(code)}")
        if not candidate.exists():
            shutil.copy2(path, candidate)
            return candidate
    raise RuntimeError(f"backup suffix exhausted: {path}")


def load_manifest() -> list[dict[str, str]]:
    with MANIFEST.open("r", encoding="utf-8", newline="") as handle:
        rows = list(csv.DictReader(handle))
    if len(rows) != 91:
        raise RuntimeError(f"manifest must contain 91 rows, got {len(rows)}")
    ids = [row["familyId"] for row in rows]
    if len(ids) != len(set(ids)):
        raise RuntimeError("duplicate familyId in manifest")
    return rows


def paragraph_text(paragraph: Paragraph) -> str:
    return paragraph.text.strip()


def style_body(document: Document, row: dict[str, str]) -> None:
    paragraphs = document.paragraphs
    if len(paragraphs) < 2:
        raise RuntimeError(f"document has no cover paragraphs: {row['familyId']}")

    title = f"{row['displayNumber']} {row['title']}"
    paragraphs[0].text = title
    if "TitleCustom" in [style.name for style in document.styles]:
        paragraphs[0].style = "TitleCustom"

    # 앱 맵/ID 행은 표지 부제 바로 뒤에 하나만 둔다.
    map_line = f"앱 맵 {row['displayNumber']} · {row['familyId']}"
    map_paragraphs = [
        p
        for p in document.paragraphs
        if "앱 맵" in p.text or re.fullmatch(r"E-GR-[A-Z0-9-]+", p.text.strip())
    ]
    if map_paragraphs:
        map_paragraphs[0].text = map_line
        for extra in map_paragraphs[1:]:
            extra._element.getparent().remove(extra._element)
    else:
        new_p = OxmlElement("w:p")
        paragraphs[1]._p.addnext(new_p)
        inserted = Paragraph(new_p, paragraphs[1]._parent)
        inserted.text = map_line

    available = {style.name for style in document.styles}
    for index, paragraph in enumerate(document.paragraphs):
        text = paragraph_text(paragraph)
        if index == 0 or not text:
            continue
        if text in H1_TEXTS and "H1Custom" in available:
            paragraph.style = "H1Custom"
        elif (
            re.match(r"^\d+(?:[–-]\d+)?[.]\s*", text)
            or text.startswith("이 단원의 목표")
            or text.startswith("이번 단원의 핵심")
            or text.startswith("이전 단원의 핵심")
            or text.startswith("판단 순서")
            or text.startswith("마지막 한 줄")
            or text.startswith("문법 종합")
            or text.startswith("도입 ·")
            or text.startswith("개념확인 ")
        ) and "H2Custom" in available:
            paragraph.style = "H2Custom"
        elif text.startswith("한 줄 정리") and "OneLineCustom" in available:
            paragraph.style = "OneLineCustom"


def refresh_body_from_export(destination: Path, source: Path, row: dict[str, str]) -> None:
    template = Document(destination)
    current_body = template._element.body
    old_sect_pr = current_body.sectPr

    for child in list(current_body):
        if child is old_sect_pr:
            continue
        current_body.remove(child)

    exported = Document(source)
    for child in exported._element.body:
        if child.tag.endswith("}sectPr"):
            continue
        current_body.insert(len(current_body) - 1, deepcopy(child))

    style_body(template, row)
    sync_footer(template, row)
    template.save(destination)


def sync_footer(document: Document, row: dict[str, str]) -> None:
    footer_text = f"앱 맵 {row['displayNumber']} · {row['familyId']}"
    for section in document.sections:
        footer = section.footer
        target = None
        for paragraph in footer.paragraphs:
            if "앱 맵" in paragraph.text or "E-GR-" in paragraph.text:
                target = paragraph
                break
        if target is None:
            target = footer.paragraphs[0] if footer.paragraphs else footer.add_paragraph()
        target.text = footer_text


def sync_existing_doc(path: Path, row: dict[str, str]) -> bool:
    document = Document(path)
    desired_title = f"{row['displayNumber']} {row['title']}"
    title_ok = bool(document.paragraphs) and document.paragraphs[0].text.strip() == desired_title
    footer_ok = all(
        any(
            f"앱 맵 {row['displayNumber']}" in paragraph.text
            and row["familyId"] in paragraph.text
            for paragraph in section.footer.paragraphs
        )
        for section in document.sections
    )
    if title_ok and footer_ok:
        return False
    style_body(document, row)
    sync_footer(document, row)
    document.save(path)
    return True


def sync_catalog(rows: list[dict[str, str]]) -> None:
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    old = {entry["familyId"]: entry for entry in data.get("copied", [])}
    copied = []
    for row in rows:
        family = row["familyId"]
        entry = dict(old.get(family, {}))
        entry.update(
            {
                "familyId": family,
                "assetFile": f"{family}.docx",
                "displayNumber": row["displayNumber"],
                "title": row["title"],
                "unitIndex": int(row["unitIndex"]),
            }
        )
        source = entry.get("source", "")
        if source:
            source = re.sub(
                r"앱맵[^_/\\]+",
                f"앱맵{row['displayNumber']}",
                source,
                count=1,
            )
        else:
            source = f"앱 맵 기준표/{row['displayNumber']}_{row['title']}"
        entry["source"] = source
        copied.append(entry)
    data["copied"] = copied
    data["missing"] = []
    data["syncedFrom"] = "grammar_app_map_manifest.csv"
    data["syncedAtKst"] = datetime.now().astimezone().isoformat(timespec="seconds")
    CATALOG.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def main() -> None:
    rows = load_manifest()
    report = []

    catalog_backup = backup(CATALOG)
    report.append(
        {
            "path": str(CATALOG.relative_to(ROOT)),
            "beforeSha256": sha256(catalog_backup),
            "backup": str(catalog_backup.relative_to(ROOT)),
        }
    )

    for row in rows:
        family = row["familyId"]
        applied = APPLIED / f"{family}.docx"
        server = SERVER_DOCX / f"{family}.docx"
        if not applied.exists() or not server.exists():
            raise FileNotFoundError(f"missing manuscript pair: {family}")

        needs_refresh = family in CONTENT_REFRESH
        if needs_refresh or sync_existing_doc_preview(applied, row):
            before = sha256(applied)
            backup_path = backup(applied)
            if needs_refresh:
                source = EXPORT / f"{family}.docx"
                if not source.exists():
                    raise FileNotFoundError(source)
                refresh_body_from_export(applied, source, row)
            else:
                sync_existing_doc(applied, row)
            report.append(
                {
                    "path": str(applied.relative_to(ROOT)),
                    "beforeSha256": before,
                    "afterSha256": sha256(applied),
                    "backup": str(backup_path.relative_to(ROOT)),
                }
            )

        if sha256(server) != sha256(applied):
            before = sha256(server)
            backup_path = backup(server)
            shutil.copy2(applied, server)
            report.append(
                {
                    "path": str(server.relative_to(ROOT)),
                    "beforeSha256": before,
                    "afterSha256": sha256(server),
                    "backup": str(backup_path.relative_to(ROOT)),
                }
            )

    sync_catalog(rows)
    report_path = DOC_ROOT / "p1_docx_sync_report.json"
    report_path.write_text(
        json.dumps(report, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    print(f"synced docx files: {len(report) - 1}")
    print(f"catalog entries: {len(rows)}")
    print(f"report: {report_path}")


def sync_existing_doc_preview(path: Path, row: dict[str, str]) -> bool:
    document = Document(path)
    desired_title = f"{row['displayNumber']} {row['title']}"
    title_ok = bool(document.paragraphs) and document.paragraphs[0].text.strip() == desired_title
    footer_ok = all(
        any(
            f"앱 맵 {row['displayNumber']}" in paragraph.text
            and row["familyId"] in paragraph.text
            for paragraph in section.footer.paragraphs
        )
        for section in document.sections
    )
    return not (title_ok and footer_ok)


if __name__ == "__main__":
    main()
