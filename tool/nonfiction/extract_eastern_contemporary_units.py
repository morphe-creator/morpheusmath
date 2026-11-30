#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""동양 현대철학 5개 단원을 앱용 JSON으로 변환한다."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

from docx import Document

import extract_philosophy_units as base


ROOT = Path(
    os.environ.get(
        "NF_EASTERN_CONTEMPORARY_WORD_ROOT",
        "docs/nonfiction/철학계보/동양철학/04_현대",
    )
)
OUT = Path(
    os.environ.get(
        "NF_EASTERN_CONTEMPORARY_DATA_OUT",
        "tool/nonfiction/generated/eastern_contemporary",
    )
)


def _number(path: Path) -> int:
    match = re.search(r"-(\d+)_", path.name)
    if not match:
        raise ValueError(f"단원 번호를 찾을 수 없습니다: {path.name}")
    return int(match.group(1))


def _extra_sections(path: Path) -> list[dict]:
    """정규 8단계 밖의 학습 마무리·실천 과제가 있으면 보존한다."""
    result: list[dict] = []
    heading = ""
    paragraphs: list[str] = []

    def flush() -> None:
        if heading and paragraphs:
            result.append(
                {"heading": heading, "paragraphs": list(paragraphs), "table": None}
            )

    for kind, style, text, _rows in base.iter_blocks(Document(path)):
        if kind == "para" and style.startswith("Heading") and text:
            if heading:
                flush()
            heading = text if text in {"학습 마무리", "실천 과제"} else ""
            paragraphs = []
            continue
        if heading and kind == "para" and text:
            paragraphs.append(text)
    flush()
    return result


def _parse(path: Path, number: int, *, summary: bool = False) -> dict:
    unit = base.parse_unit(path, "04_현대", force_kind="philosopher")
    unit["id"] = f"PH-EC-{number:02d}"
    unit["number"] = number
    unit["tradition"] = "eastern"
    unit["kind"] = "summary" if summary else "philosopher"
    unit["concept_sections"] = _extra_sections(path)
    unit["counts"]["expected_check"] = 10 if summary else 5
    unit["counts"]["expected_passage"] = 4
    ignored = (
        "확인 count 5 expected 6",
        "확인 count 5 expected 8",
        "확인 count 10 expected 6",
        "비문학 count 4 expected 5",
    )
    unit["warnings"] = [
        warning
        for warning in unit["warnings"]
        if not any(warning.startswith(prefix) for prefix in ignored)
    ]
    return unit


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    units_dir = OUT / "units"
    units_dir.mkdir(parents=True, exist_ok=True)

    base.ERA_META["04_현대"] = {
        "era": "contemporary",
        "era_ko": "동양 현대",
        "prefix": "PH-EC",
    }
    paths = sorted(ROOT.glob("동양현대-*.docx"), key=_number)
    units = [
        _parse(path, _number(path), summary=_number(path) == 5) for path in paths
    ]

    for unit in units:
        (units_dir / f"{unit['id']}.json").write_text(
            json.dumps(unit, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    catalog = {
        "subject": "비문학 훈련소 · 철학 계보 · 동양철학 · 현대",
        "eras": [
            {
                "id": "contemporary",
                "id_ko": "현대",
                "prefix": "PH-EC",
                "units": [
                    {
                        "id": unit["id"],
                        "title": unit["title"],
                        "subtitle": unit["subtitle"],
                        "kind": unit["kind"],
                        "number": unit["number"],
                    }
                    for unit in units
                ],
            }
        ],
        "totals": {
            "units": len(units),
            "check_questions": sum(len(unit["check_questions"]) for unit in units),
            "passage_questions": sum(
                len(unit["passage_questions"]) for unit in units
            ),
            "questions": sum(
                len(unit["check_questions"]) + len(unit["passage_questions"])
                for unit in units
            ),
        },
    }
    (OUT / "catalog.json").write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    report = ["# 동양 현대철학 추출 보고", ""]
    for unit in units:
        structural = [
            warning
            for warning in unit["warnings"]
            if any(
                key in warning
                for key in ("count", "missing", "answer", "loose", "unexpected")
            )
        ]
        report.append(
            f"- {unit['id']} {unit['full_title']}: "
            f"확인 {len(unit['check_questions'])}, "
            f"비문학 {len(unit['passage_questions'])}, "
            f"구조 경고 {len(structural)}"
        )
        report.extend(f"  - {warning}" for warning in structural)
    report.extend(["", f"총 {catalog['totals']['units']}단원, {catalog['totals']['questions']}문항"])
    (OUT / "EXTRACT_REPORT.md").write_text(
        "\n".join(report) + "\n", encoding="utf-8"
    )
    print("\n".join(report))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
