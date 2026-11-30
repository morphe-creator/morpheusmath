#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""JSON units → lib/features/nonfiction/data/generated/nonfiction_units.g.dart"""
from __future__ import annotations

import json
from pathlib import Path

import os

ROOT = Path("/workspace/nonfiction_app")
DATA = Path(os.environ.get("NF_DATA_OUT", str(ROOT / "data")))
OUT = Path(os.environ.get("NF_DART_OUT", str(ROOT / "impl/lib/features/nonfiction/data/generated/nonfiction_units.g.dart")))
LIST_NAME = os.environ.get("NF_DART_LIST_NAME", "kNonfictionUnits")


def ds(s: object) -> str:
    if s is None:
        return "''"
    t = json.dumps(str(s), ensure_ascii=False)
    return t.replace("$", r"\$")


def slist(items: list[str]) -> str:
    if not items:
        return "const <String>[]"
    inner = ", ".join(ds(x) for x in items)
    return f"const <String>[{inner}]"


def table(obj, indent=2):
    if not obj:
        return "null"
    headers = obj.get("headers") or []
    rows = obj.get("rows") or []
    heading = obj.get("heading") or ""
    note = obj.get("note") or ""
    row_lit = ", ".join("[" + ", ".join(ds(c) for c in row) + "]" for row in rows)
    return (
        "NonfictionTable("
        f"heading: {ds(heading)}, "
        f"headers: {slist(headers)}, "
        f"rows: const <List<String>>[{row_lit}], "
        f"note: {ds(note)})"
    )


def question(q: dict) -> str:
    passage = q.get("passage") or []
    if isinstance(passage, str):
        passage = [passage]
    review = q.get("review_units") or []
    group = q.get("passage_group_id")
    group_lit = "null" if not group else ds(group)
    보기 = q.get("보기") or ""
    return (
        "NonfictionQuestion("
        f"no: {int(q['no'])}, "
        f"prompt: {ds(q.get('prompt') or '')}, "
        f"choices: {slist(q.get('choices') or [])}, "
        + (f"choiceExplanations: {slist(q.get('choice_explanations'))}, "
           if any((x or '').strip() for x in (q.get('choice_explanations') or [])) else "")
        + 
        f"answerIndex: {int(q['answer_index'])}, "
        f"explanation: {ds(q.get('explanation') or '')}, "
        f"wrongExplanation: {ds(q.get('wrong_explanation') or '')}, "
        f"reviewUnits: {slist(review)}, "
        f"passage: {slist(passage)}, "
        f"bogi: {ds(보기)}, "
        f"points: {int(q.get('points') or 2)}, "
        f"passageGroupId: {group_lit})"
    )


def qlist(qs: list) -> str:
    if not qs:
        return "const <NonfictionQuestion>[]"
    return "[\n        " + ",\n        ".join(question(q) for q in qs) + ",\n      ]"


def parts(parts_list: list) -> str:
    if not parts_list:
        return "const <NonfictionPassagePart>[]"
    bits = []
    for part in parts_list:
        bits.append(
            "NonfictionPassagePart("
            f"tag: {ds(part.get('tag') or '')}, "
            f"paragraphs: {slist(part.get('paragraphs') or [])})"
        )
    return "[" + ", ".join(bits) + "]"


def groups(gs: list) -> str:
    if not gs:
        return "const <NonfictionPassageGroup>[]"
    bits = []
    for g in gs:
        nos = ", ".join(str(n) for n in (g.get("question_nos") or []))
        bits.append(
            "NonfictionPassageGroup("
            f"id: {ds(g.get('id') or '')}, "
            f"intro: {ds(g.get('intro') or '')}, "
            f"questionNos: const <int>[{nos}], "
            f"parts: {parts(g.get('parts') or [])})"
        )
    return "[\n        " + ",\n        ".join(bits) + ",\n      ]"


def confused(pairs: list) -> str:
    if not pairs:
        return "const <NonfictionConfusedPair>[]"
    bits = []
    for p in pairs:
        bits.append(
            "NonfictionConfusedPair("
            f"title: {ds(p.get('title') or '')}, "
            f"table: {table({'headers': p.get('headers'), 'rows': p.get('rows'), 'note': p.get('note')})})"
        )
    return "[" + ", ".join(bits) + "]"


def glossary(items: list) -> str:
    if not items:
        return "const <NonfictionGlossaryItem>[]"
    bits = []
    for g in items:
        who = g.get("who")
        who_lit = "null" if not who else ds(who)
        bits.append(
            "NonfictionGlossaryItem("
            f"term: {ds(g.get('term') or '')}, "
            f"explanation: {ds(g.get('explanation') or '')}, "
            f"who: {who_lit})"
        )
    return "[" + ", ".join(bits) + "]"


def lineage(obj) -> str:
    if not obj:
        return "null"
    return (
        "NonfictionLineage("
        f"stem: {ds(obj.get('stem') or '')}, "
        f"previous: {ds(obj.get('previous') or '')}, "
        f"next: {ds(obj.get('next') or '')})"
    )


def concept_sections(items: list) -> str:
    if not items:
        return "const <NonfictionConceptSection>[]"
    bits = []
    for item in items:
        bits.append(
            "NonfictionConceptSection("
            f"heading: {ds(item.get('heading') or '')}, "
            f"paragraphs: {slist(item.get('paragraphs') or [])}, "
            f"table: {table(item.get('table'))})"
        )
    return "[" + ", ".join(bits) + "]"


def tradition_enum(value: str) -> str:
    return {
        "western": "NonfictionTradition.western",
        "eastern": "NonfictionTradition.eastern",
    }[value]


def kind_enum(k: str) -> str:
    return {
        "philosopher": "NonfictionUnitKind.philosopher",
        "summary": "NonfictionUnitKind.summary",
        "overview": "NonfictionUnitKind.overview",
    }[k]


def era_enum(e: str) -> str:
    return {
        "ancient": "NonfictionEra.ancient",
        "medieval": "NonfictionEra.medieval",
        "modern": "NonfictionEra.modern",
        "contemporary": "NonfictionEra.contemporary",
        "overview": "NonfictionEra.overview",
    }[e]


def unit_lit(u: dict) -> str:
    return f"""  NonfictionUnit(
    id: {ds(u['id'])},
    tradition: {tradition_enum(u.get('tradition') or 'western')},
    era: {era_enum(u['era'])},
    number: {int(u['number'])},
    kind: {kind_enum(u['kind'])},
    title: {ds(u['title'])},
    subtitle: {ds(u['subtitle'])},
    fullTitle: {ds(u['full_title'])},
    lineage: {lineage(u.get('lineage'))},
    start: {ds(u.get('start') or '')},
    oneLine: {ds(u.get('one_line') or '')},
    overviewMeta: {ds(u.get('overview_meta') or '')},
    explain: {slist(u.get('explain') or [])},
    examples: {slist(u.get('examples') or [])},
    compare: {table(u.get('compare'))},
    glossary: {glossary(u.get('glossary') or [])},
    checkQuestions: {qlist(u.get('check_questions') or [])},
    sharedPassage: {slist(u.get('passage') or [])},
    passageQuestions: {qlist(u.get('passage_questions') or [])},
    passageGroups: {groups(u.get('passage_groups') or [])},
    flow: {table(u.get('flow'))},
    differenceTable: {table(u.get('difference_table'))},
    confusedIntro: {ds(u.get('confused_intro') or '')},
    confusedPairs: {confused(u.get('confused_pairs') or [])},
    conceptSections: {concept_sections(u.get('concept_sections') or [])},
  )"""


def main() -> None:
    catalog = json.loads((DATA / "catalog.json").read_text(encoding="utf-8"))
    units = []
    for era in catalog["eras"]:
        for item in era["units"]:
            path = DATA / "units" / f"{item['id']}.json"
            units.append(json.loads(path.read_text(encoding="utf-8")))
    body = ",\n".join(unit_lit(u) for u in units)
    text = f"""// GENERATED from /workspace/nonfiction_app/data — do not edit by hand.
// ignore_for_file: lines_longer_than_80_chars, unnecessary_const, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

const List<NonfictionUnit> {LIST_NAME} = [
{body},
];
"""
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding="utf-8")
    print(f"Wrote {OUT} ({OUT.stat().st_size} bytes, {len(units)} units)")


if __name__ == "__main__":
    main()
