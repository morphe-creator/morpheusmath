#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""JSON 단원 → Flutter const 데이터. 분야(field)별 g.dart를 만든다."""
from __future__ import annotations

import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
JSON_DIR = ROOT / "generated"
OUT_DIR = ROOT / "app_src" / "lib" / "features" / "staged_reading" / "data" / "generated"
CATALOG = JSON_DIR / "catalog.json"

# 학생에게 보이지 않는 계보 연결. 이름 부분일치보다 정확 매핑을 쓴다.
LINEAGE_BY_NAME = {
    "공자": "PH-EA-01",
    "맹자": "PH-EA-02",
    "순자": "PH-EA-02",
    "노자": "PH-EA-03",
    "장자": "PH-EA-03",
    "불교": "PH-EA-05",
    "붓다": "PH-EA-05",
    "석가모니": "PH-EA-05",
    "왕수인": "PH-EM-06",
    "양명": "PH-EM-06",
    "원효": "PH-EM-03",
    "이황": "PH-EM-07",
    "퇴계": "PH-EM-07",
    "함석헌": "PH-EC-03",
    "소크라테스": "PH-AN-03",
    "아리스토텔레스": "PH-AN-05",
    "에피쿠로스": "PH-AN-06",
    "스토아": "PH-AN-06",
    "헤라클레이토스": "PH-AN-02",
    "파르메니데스": "PH-AN-02",
    "베이컨": "PH-MO-01",
    "로크": "PH-MO-04",
    "칸트": "PH-MO-06",
}

# 연결하지 않는 이름(곧 열릴 예정): 루소, 밀, 듀이, 벤담, 박지원 등


def dart_str(value: object) -> str:
    text = json.dumps("" if value is None else str(value), ensure_ascii=False)
    return text.replace("$", r"\$")


def dart_list_str(items: list[str], indent: int) -> str:
    if not items:
        return "const []"
    pad = " " * indent
    inner = ",\n".join(f"{pad}  {dart_str(x)}" for x in items)
    return "const [\n" + inner + f",\n{pad}]"


def dart_map_str(mapping: dict, indent: int) -> str:
    if not mapping:
        return "const {}"
    pad = " " * indent
    inner = ",\n".join(
        f"{pad}  {dart_str(k)}: {dart_str(v)}" for k, v in mapping.items()
    )
    return "const {\n" + inner + f",\n{pad}}}"


def lineage_id(name: str) -> str | None:
    raw = (name or "").strip()
    if not raw:
        return None
    if raw in LINEAGE_BY_NAME:
        return LINEAGE_BY_NAME[raw]
    # 복합 이름: "공자와 소크라테스"처럼 붙지 않게, 완전 포함만
    for key, uid in LINEAGE_BY_NAME.items():
        if key == raw or raw.startswith(key) or raw.endswith(key):
            # "공자의 배움" 같은 한 줄 제목이 올 수 있음
            if key in raw and len(raw) <= len(key) + 6:
                return uid
    return None


def placement_enum(value: str) -> str:
    return {
        "frontHint": "StagedReadingIntroPlacement.frontHint",
        "afterStory": "StagedReadingIntroPlacement.afterStory",
        "afterQuestions": "StagedReadingIntroPlacement.afterQuestions",
    }.get(value, "StagedReadingIntroPlacement.afterStory")


def emit_philosopher(p: dict, indent: int) -> str:
    pad = " " * indent
    nid = lineage_id(p.get("name_ko") or "")
    lines = [
        f"{pad}StagedReadingPhilosopher(",
        f"{pad}  id: {dart_str(p.get('id') or '')},",
        f"{pad}  nameKo: {dart_str(p.get('name_ko') or '')},",
        f"{pad}  oneLine: {dart_str(p.get('one_line') or '')},",
    ]
    if nid:
        lines.append(f"{pad}  nonfictionUnitId: {dart_str(nid)},")
    lines.append(f"{pad})")
    return "\n".join(lines)


def emit_question(q: dict, indent: int) -> str:
    pad = " " * indent
    choices = q.get("choices") or []
    paras = q.get("passage_paragraphs") or []
    title = q.get("passage_title") or ""
    pref = q.get("passage_ref")
    lines = [
        f"{pad}StagedReadingQuestion(",
        f"{pad}  id: {dart_str(q.get('id') or '')},",
        f"{pad}  no: {int(q.get('no') or 0)},",
        f"{pad}  prompt: {dart_str(q.get('prompt') or '')},",
        f"{pad}  choices: {dart_list_str(choices, indent + 2)},",
        f"{pad}  answerIndex: {int(q.get('answer_index') if q.get('answer_index') is not None else -1)},",
        f"{pad}  explanation: {dart_str(q.get('explanation') or '')},",
    ]
    if pref:
        lines.append(f"{pad}  passageRef: {dart_str(pref)},")
    if title:
        lines.append(f"{pad}  passageTitle: {dart_str(title)},")
    if paras:
        lines.append(f"{pad}  passageParagraphs: {dart_list_str(paras, indent + 2)},")
    if q.get("diagnostic_eligible"):
        lines.append(f"{pad}  diagnosticEligible: true,")
    lines.append(f"{pad})")
    return "\n".join(lines)


def emit_writing(w: dict, indent: int) -> str:
    pad = " " * indent
    return "\n".join(
        [
            f"{pad}StagedReadingWriting(",
            f"{pad}  id: {dart_str(w.get('id') or '')},",
            f"{pad}  prompt: {dart_str(w.get('prompt') or '')},",
            f"{pad}  starter: {dart_str(w.get('starter') or '내 생각:')},",
            f"{pad}  sampleAnswer: {dart_str(w.get('sample_answer') or '')},",
            f"{pad}  selfCheckHint: {dart_str(w.get('self_check_hint') or '')},",
            f"{pad})",
        ]
    )


def emit_unit(unit: dict, indent: int = 2) -> str:
    pad = " " * indent
    empty_map: dict = {}
    kind = "StagedReadingUnitKind.exam" if unit.get("kind") == "exam" else "StagedReadingUnitKind.unit"
    philosophers = unit.get("philosophers") or []
    questions = unit.get("questions") or []
    writings = unit.get("writings") or []
    phil_block = "const []"
    if philosophers:
        body = ",\n".join(emit_philosopher(p, indent + 4) for p in philosophers)
        phil_block = "const [\n" + body + f",\n{pad}  ]"
    q_block = "const []"
    if questions:
        body = ",\n".join(emit_question(q, indent + 4) for q in questions)
        q_block = "const [\n" + body + f",\n{pad}  ]"
    w_block = "const []"
    if writings:
        body = ",\n".join(emit_writing(w, indent + 4) for w in writings)
        w_block = "const [\n" + body + f",\n{pad}  ]"
    return "\n".join(
        [
            f"{pad}StagedReadingUnit(",
            f"{pad}  id: {dart_str(unit.get('id') or '')},",
            f"{pad}  field: {dart_str(unit.get('field') or '')},",
            f"{pad}  fieldLabelKo: {dart_str(unit.get('field_label_ko') or '')},",
            f"{pad}  stage: {int(unit.get('stage') or 0)},",
            f"{pad}  number: {int(unit.get('number') or 0)},",
            f"{pad}  kind: {kind},",
            f"{pad}  title: {dart_str(unit.get('title') or '')},",
            f"{pad}  storyParagraphs: {dart_list_str(unit.get('story_paragraphs') or [], indent + 2)},",
            f"{pad}  explainParagraphs: {dart_list_str(unit.get('explain_paragraphs') or [], indent + 2)},",
            f"{pad}  questions: {q_block},",
            f"{pad}  introPlacement: {placement_enum(unit.get('intro_placement') or '')},",
            f"{pad}  philosophers: {phil_block},",
            f"{pad}  frontHint: {dart_list_str(unit.get('front_hint') or [], indent + 2)},",
            f"{pad}  afterStoryPhilosophers: {dart_list_str(unit.get('after_story_philosophers') or [], indent + 2)},",
            f"{pad}  afterQuestionPhilosophers: {dart_list_str(unit.get('after_question_philosophers') or [], indent + 2)},",
            f"{pad}  connect: {dart_list_str(unit.get('connect') or [], indent + 2)},",
            f"{pad}  writings: {w_block},",
            f"{pad}  glossary: {dart_map_str(unit.get('glossary') or empty_map, indent + 2)},",
            f"{pad})",
        ]
    )


HEADER = """// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: lines_longer_than_80_chars

import '../staged_reading_models.dart';
"""


def load_units() -> list[dict]:
    units = []
    for path in sorted((JSON_DIR).glob("stage*/SR-*.json")):
        units.append(json.loads(path.read_text(encoding="utf-8")))
    units.sort(key=lambda u: (u.get("field",""), int(u.get("stage") or 0), 1 if u.get("kind") == "exam" else 0, int(u.get("number") or 0)))
    return units


def write_stage_file(field: str, stage: int, units: list[dict]) -> Path:
    fn = f"staged_reading_{field}_stage{stage}.g.dart"
    path = OUT_DIR / fn
    ident = "".join(part.capitalize() for part in field.split("_")) + f"Stage{stage}"
    parts = [HEADER, f"const List<StagedReadingUnit> kStagedReading{ident}Units = ["]
    for unit in units:
        parts.append(emit_unit(unit, 2) + ",")
    parts.append("];\n")
    path.write_text("\n".join(parts), encoding="utf-8")
    return path


def write_catalog(groups: dict[tuple[str, int], list[dict]], all_units: list[dict]) -> Path:
    path = OUT_DIR.parent / "staged_reading_catalog.dart"
    imports = []
    list_names = []
    for field, stage in sorted(groups):
        ident = "".join(part.capitalize() for part in field.split("_")) + f"Stage{stage}"
        imports.append(
            f"import 'generated/staged_reading_{field}_stage{stage}.g.dart';"
        )
        list_names.append(f"kStagedReading{ident}Units")
    body = """
import 'staged_reading_models.dart';
{imports}

/// 단계별 훈련 전체 목록. 분야·단계로 걸러 쓴다.
class StagedReadingCatalog {{
  StagedReadingCatalog._();

  static const List<StagedReadingField> fields = StagedReadingField.all;

  static const List<StagedReadingUnit> allUnits = [
    {spread}
  ];

  static List<StagedReadingUnit> unitsFor({{
    required String field,
    int? stage,
    bool includeExams = true,
  }}) {{
    return allUnits.where((unit) {{
      if (unit.field != field) return false;
      if (stage != null && unit.stage != stage) return false;
      if (!includeExams && unit.isExam) return false;
      return true;
    }}).toList(growable: false);
  }}

  static List<StagedReadingUnit> regularUnits(String field, int stage) {{
    return unitsFor(field: field, stage: stage, includeExams: false);
  }}

  static List<StagedReadingUnit> exams(String field, int stage) {{
    return unitsFor(field: field, stage: stage)
        .where((unit) => unit.isExam)
        .toList(growable: false);
  }}

  static StagedReadingUnit? byId(String id) {{
    for (final unit in allUnits) {{
      if (unit.id == id) return unit;
    }}
    return null;
  }}

  static List<int> stagesFor(String field) {{
    final stages = <int>{{}};
    for (final unit in allUnits) {{
      if (unit.field == field) stages.add(unit.stage);
    }}
    final list = stages.toList()..sort();
    return list;
  }}

  /// 입학시험 초등·중등 국어 비문학에 쓸 통합평가 문항.
  static List<StagedReadingQuestion> diagnosticQuestions({{
    required String field,
    required Set<int> stages,
  }}) {{
    final out = <StagedReadingQuestion>[];
    for (final unit in allUnits) {{
      if (unit.field != field || !unit.isExam) continue;
      if (!stages.contains(unit.stage)) continue;
      for (final question in unit.questions) {{
        if (question.diagnosticEligible &&
            question.answerIndex >= 0 &&
            question.choices.length >= 2) {{
          out.add(question);
        }}
      }}
    }}
    return out;
  }}

  static int get questionCount =>
      allUnits.fold<int>(0, (sum, unit) => sum + unit.questions.length);

  static int get unitCount =>
      allUnits.where((unit) => !unit.isExam).length;

  static int get examCount =>
      allUnits.where((unit) => unit.isExam).length;
}}
""".format(
        imports="\n".join(imports),
        spread=",\n    ".join(f"...{name}" for name in list_names),
    )
    path.write_text(
        "// 단계별 훈련 카탈로그. 생성 파일을 모은다.\n" + body,
        encoding="utf-8",
    )
    return path


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    units = load_units()
    groups: dict[tuple[str, int], list[dict]] = defaultdict(list)
    bad = 0
    for unit in units:
        qs = unit.get("questions") or []
        for q in qs:
            ai = q.get("answer_index")
            ch = q.get("choices") or []
            if not isinstance(ai, int) or ai < 0 or ai >= len(ch) or len(ch) != 4:
                print("BAD", unit.get("id"), q.get("id"), ai, len(ch), file=sys.stderr)
                bad += 1
        groups[(unit["field"], int(unit["stage"]))].append(unit)
    if bad:
        print(f"abort: {bad} bad questions", file=sys.stderr)
        return 1
    for (field, stage), group in sorted(groups.items()):
        path = write_stage_file(field, stage, group)
        print("wrote", path, "units", len(group))
    catalog_path = write_catalog(groups, units)
    print("wrote", catalog_path)
    print(
        "summary",
        "units",
        sum(1 for u in units if u.get("kind") != "exam"),
        "exams",
        sum(1 for u in units if u.get("kind") == "exam"),
        "questions",
        sum(len(u.get("questions") or []) for u in units),
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
