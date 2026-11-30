#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""동양 고대철학 Word 원고 7개를 앱용 JSON으로 변환한다."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

from docx import Document

import extract_philosophy_units as base


ROOT = Path(
    os.environ.get(
        "NF_EASTERN_WORD_ROOT",
        "docs/nonfiction/철학계보/동양철학/01_고대",
    )
)
OUT = Path(
    os.environ.get(
        "NF_EASTERN_DATA_OUT",
        "tool/nonfiction/generated/eastern",
    )
)

ANSWER_LINE = re.compile(
    r"^(\d+)\.\s*정답\s*([①②③④⑤1-5])\s*(?:[—–-]\s*)?(.*)$"
)


def _group_h1(blocks: list[tuple]) -> tuple[str, dict[str, list[tuple]]]:
    title = ""
    sections: dict[str, list[tuple]] = {}
    current = ""
    for block in blocks:
        kind, style, text, rows = block
        if kind == "para" and style == "Title" and text:
            title = text
            continue
        if kind == "para" and style == "Heading 1" and text:
            current = text
            sections[current] = []
            continue
        if current:
            sections[current].append(block)
    return title, sections


def _find_section(sections: dict[str, list[tuple]], mark: str) -> tuple[str, list[tuple]]:
    for heading, blocks in sections.items():
        if heading.startswith(mark):
            return heading, blocks
    return "", []


def _paragraphs(blocks: list[tuple]) -> list[str]:
    return [
        text
        for kind, style, text, rows in blocks
        if kind == "para" and text and not style.startswith("Heading")
    ]


def _first_table(blocks: list[tuple]) -> list[list[str]] | None:
    for kind, style, text, rows in blocks:
        if kind == "table":
            return rows
    return None


def _table(heading: str, rows: list[list[str]] | None, note: str = "") -> dict | None:
    if not rows:
        return None
    return {
        "heading": heading,
        "headers": rows[0],
        "rows": rows[1:],
        "note": note,
    }


def _concept_sections(sections: dict[str, list[tuple]]) -> list[dict]:
    result: list[dict] = []
    for mark in ("③", "④", "⑤"):
        heading, blocks = _find_section(sections, mark)
        if not heading:
            continue
        paragraphs = _paragraphs(blocks)
        result.append(
            {
                "heading": heading,
                "paragraphs": paragraphs,
                "table": _table(heading, _first_table(blocks)),
            }
        )

    heading, blocks = _find_section(sections, "⑥")
    if heading:
        current_heading = heading
        current: list[tuple] = []

        def flush() -> None:
            if not current_heading:
                return
            paragraphs = _paragraphs(current)
            table_rows = _first_table(current)
            if not paragraphs and not table_rows:
                return
            result.append(
                {
                    "heading": current_heading,
                    "paragraphs": paragraphs,
                    "table": _table(current_heading, table_rows),
                }
            )

        for block in blocks:
            kind, style, text, rows = block
            if kind == "para" and style == "Heading 2" and text:
                flush()
                current_heading = text
                current = []
            else:
                current.append(block)
        flush()
    return result


def _answer_groups(blocks: list[tuple]) -> dict[str, dict[int, dict]]:
    groups: dict[str, dict[int, dict]] = {
        "check": {},
        "compare": {},
        "passage": {},
    }
    bucket = "check"
    current: dict | None = None
    for kind, style, text, rows in blocks:
        if kind != "para" or not text:
            continue
        if style == "Heading 2":
            current = None
            if "통합 비교" in text:
                bucket = "compare"
            elif "비문학" in text:
                bucket = "passage"
            elif "확인" in text:
                bucket = "check"
            continue
        match = ANSWER_LINE.match(text)
        if not match:
            # 정답 줄 아래의 선지별 해설(①  맞아요. … / ②  틀려요. …)을 보존한다.
            choice = base.CHOICE.match(text)
            if choice and current is not None:
                per = current.setdefault("choice_expl", {})
                idx = base.CIRCLE_TO_INDEX[choice.group(1)]
                per[idx] = (per.get(idx, "") + " " + choice.group(2).strip()).strip()
            continue
        raw = match.group(2)
        index = base.CIRCLE_TO_INDEX.get(raw)
        if index is None:
            index = int(raw) - 1
        current = {
            "answer_label": base.CIRCLE[index],
            "answer_index": index,
            "explanation": match.group(3).strip(),
        }
        groups[bucket][int(match.group(1))] = current
    return groups


def parse_summary(path: Path) -> dict:
    blocks = list(base.iter_blocks(Document(path)))
    title, sections = _group_h1(blocks)
    warnings: list[str] = []

    _, check_blocks = _find_section(sections, "⑧")
    _, compare_blocks = _find_section(sections, "⑨")
    _, passage_blocks = _find_section(sections, "⑩")
    _, answer_blocks = _find_section(sections, "⑪")

    check, check_passage, check_warnings = base.parse_questions(check_blocks)
    compare, compare_passage, compare_warnings = base.parse_questions(compare_blocks)
    passage, shared_passage, passage_warnings = base.parse_questions(
        passage_blocks,
        leading_text_is_passage=True,
    )
    warnings.extend(check_warnings + compare_warnings + passage_warnings)
    if check_passage or compare_passage:
        warnings.append("확인·통합 비교 영역에 예상하지 않은 공통 지문이 있음")

    answers = _answer_groups(answer_blocks)
    base.attach_answers(check, answers["check"], "확인", warnings)
    base.attach_answers(compare, answers["compare"], "통합 비교", warnings)
    base.attach_answers(passage, answers["passage"], "비문학", warnings)
    for question in compare:
        question["no"] += 5
    check.extend(compare)

    if len(check) != 10:
        warnings.append(f"확인·통합 비교 count {len(check)} expected 10")
    if len(passage) != 4:
        warnings.append(f"비문학 count {len(passage)} expected 4")

    glossary_heading, glossary_blocks = _find_section(sections, "⑦")
    glossary_rows = _first_table(glossary_blocks) or []
    glossary = base.glossary_from_table(glossary_rows)
    start_heading, start_blocks = _find_section(sections, "①")
    one_heading, one_blocks = _find_section(sections, "②")

    short_title, subtitle = title, ""
    if ":" in title:
        short_title, subtitle = (part.strip() for part in title.split(":", 1))

    return {
        "id": "PH-EA-07",
        "tradition": "eastern",
        "era": "ancient",
        "era_ko": "동양 고대",
        "number": 7,
        "kind": "summary",
        "source_file": path.name,
        "source_path": str(path),
        "title": short_title,
        "subtitle": subtitle,
        "full_title": title,
        "lineage": None,
        "start": "\n".join(_paragraphs(start_blocks)),
        "one_line": "\n".join(_paragraphs(one_blocks)),
        "overview_meta": "",
        "explain": [],
        "examples": [],
        "compare": None,
        "glossary": glossary,
        "check_questions": check,
        "passage": shared_passage,
        "passage_questions": passage,
        "passage_groups": [],
        "flow": None,
        "difference_table": None,
        "confused_intro": "",
        "confused_pairs": [],
        "concept_sections": _concept_sections(sections),
        "warnings": warnings,
        "counts": {
            "check": len(check),
            "passage_questions": len(passage),
            "glossary": len(glossary),
            "expected_check": 10,
            "expected_passage": 4,
        },
    }


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    units_dir = OUT / "units"
    units_dir.mkdir(parents=True, exist_ok=True)

    base.ERA_META["01_고대"] = {
        "era": "ancient",
        "era_ko": "동양 고대",
        "prefix": "PH-EA",
    }
    units: list[dict] = []
    for path in sorted(ROOT.glob("동양고대-*_검수개정v2.docx")):
        number_match = re.search(r"-(\d+)_", path.name)
        if not number_match:
            continue
        number = int(number_match.group(1))
        unit = parse_summary(path) if number == 7 else base.parse_unit(path, "01_고대")
        unit["tradition"] = "eastern"
        unit.setdefault("concept_sections", [])
        units.append(unit)
        (units_dir / f"{unit['id']}.json").write_text(
            json.dumps(unit, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    catalog = {
        "subject": "비문학 훈련소 · 철학 계보 · 동양철학",
        "eras": [
            {
                "id": "ancient",
                "id_ko": "고대",
                "prefix": "PH-EA",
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
    }
    (OUT / "catalog.json").write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    report = ["# 동양 고대철학 추출 보고", ""]
    for unit in units:
        report.append(
            f"- {unit['id']} {unit['full_title']}: "
            f"확인 {len(unit['check_questions'])}, "
            f"비문학 {len(unit['passage_questions'])}, "
            f"경고 {len(unit['warnings'])}"
        )
        for warning in unit["warnings"]:
            report.append(f"  - {warning}")
    report.extend(
        [
            "",
            f"총 {catalog['totals']['units']}단원, {catalog['totals']['questions']}문항",
        ]
    )
    (OUT / "EXTRACT_REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    print("\n".join(report))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
