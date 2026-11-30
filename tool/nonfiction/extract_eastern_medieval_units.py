#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""동양 중세철학 본편 10개와 보충 3개를 앱용 JSON으로 변환한다."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

from docx import Document

import extract_philosophy_units as base


ROOT = Path(
    os.environ.get(
        "NF_EASTERN_MEDIEVAL_WORD_ROOT",
        "docs/nonfiction/철학계보/동양철학/02_중세",
    )
)
OUT = Path(
    os.environ.get(
        "NF_EASTERN_MEDIEVAL_DATA_OUT",
        "tool/nonfiction/generated/eastern_medieval",
    )
)


def _number(path: Path) -> int:
    match = re.search(r"-(\d+)_", path.name)
    if not match:
        raise ValueError(f"단원 번호를 찾을 수 없습니다: {path.name}")
    return int(match.group(1))


def _extra_sections(path: Path) -> list[dict]:
    """정규 8단계 밖의 학습 마무리·실천 과제를 보존한다."""
    result: list[dict] = []
    heading = ""
    paragraphs: list[str] = []

    def flush() -> None:
        if heading and paragraphs:
            result.append(
                {
                    "heading": heading,
                    "paragraphs": list(paragraphs),
                    "table": None,
                }
            )

    for kind, style, text, rows in base.iter_blocks(Document(path)):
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
    unit = base.parse_unit(path, "02_중세", force_kind="philosopher")
    unit["id"] = f"PH-EM-{number:02d}"
    unit["number"] = number
    unit["tradition"] = "eastern"
    unit["kind"] = "summary" if summary else "philosopher"
    unit["concept_sections"] = _extra_sections(path)
    unit["counts"]["expected_check"] = 10 if summary else 5
    unit["counts"]["expected_passage"] = 4
    unit["warnings"] = [
        warning
        for warning in unit["warnings"]
        if not (
            warning.startswith("확인 count 5 expected 6")
            or warning.startswith("확인 count 5 expected 8")
            or warning.startswith("확인 count 10 expected 6")
            or warning.startswith("비문학 count 4 expected 5")
        )
    ]
    return unit


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    units_dir = OUT / "units"
    units_dir.mkdir(parents=True, exist_ok=True)

    base.ERA_META["02_중세"] = {
        "era": "medieval",
        "era_ko": "동양 중세",
        "prefix": "PH-EM",
    }

    main_dir = ROOT / "기존_중세편_개정v2"
    supplement_dir = ROOT / "추가보충_v3"
    main_paths = sorted(main_dir.glob("동양중세-*.docx"), key=_number)
    supplement_paths = sorted(supplement_dir.glob("보충-*.docx"), key=_number)

    units: list[dict] = []
    for path in main_paths:
        number = _number(path)
        units.append(_parse(path, number, summary=number == 10))
    for path in supplement_paths:
        supplement_number = _number(path)
        units.append(_parse(path, 10 + supplement_number))

    for unit in units:
        (units_dir / f"{unit['id']}.json").write_text(
            json.dumps(unit, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    catalog = {
        "subject": "비문학 훈련소 · 철학 계보 · 동양철학 · 중세",
        "eras": [
            {
                "id": "medieval",
                "id_ko": "중세",
                "prefix": "PH-EM",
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
            "passage_questions": sum(len(unit["passage_questions"]) for unit in units),
            "questions": sum(
                len(unit["check_questions"]) + len(unit["passage_questions"])
                for unit in units
            ),
        },
        "notes": {
            "core_units": "PH-EM-01~10은 기존 중세편 번호를 유지한다.",
            "supplements": "PH-EM-11~13은 남명 조식·하곡 정제두·다산 정약용 보충 단원이다.",
            "activity": "성취기준 비교·성찰·실천 통합활동은 원자료로 보존하고 정규 문항 카탈로그에서는 제외한다.",
        },
    }
    (OUT / "catalog.json").write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    report = ["# 동양 중세철학 추출 보고", ""]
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
        for warning in structural:
            report.append(f"  - {warning}")
    report.extend(
        [
            "",
            f"총 {catalog['totals']['units']}단원, {catalog['totals']['questions']}문항",
        ]
    )
    (OUT / "EXTRACT_REPORT.md").write_text(
        "\n".join(report) + "\n",
        encoding="utf-8",
    )
    print("\n".join(report))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
