"""Build append-only Integrated Social Studies 2 additions from canonical DOCX.

The generated Dart file contains only content that follows the currently wired
question-bank/exam ranges plus concept sections, glossary terms, and concept OX
items absent from the app source.  Existing app questions are never rewritten.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable


ROOT = Path(__file__).resolve().parents[1]
EXTRACT_DIR = ROOT / "tmp" / "social_int2_extract"
DATA_DIR = ROOT / "lib" / "features" / "social" / "data"
OUTPUT = DATA_DIR / "social_integrated_p2_additions.dart"

CIRCLED = "①②③④⑤"


@dataclass
class Question:
    number: int
    group: str
    prompt: str
    choices: list[str]
    answer: int
    explanation: str
    source: str = ""
    qtype: str = "선택형"


@dataclass
class Case:
    number: int
    title: str
    source: str
    questions: list[Question]


def load_blocks(unit: int, kind: str) -> list[dict]:
    path = EXTRACT_DIR / f"INT2-{unit:02}_{kind}.json"
    return json.loads(path.read_text(encoding="utf-8"))["blocks"]


def block_text(block: dict) -> str:
    if block["kind"] == "paragraph":
        return block["text"].strip()
    rows = block.get("rows", [])
    lines: list[str] = []
    for row in rows:
        cells = [cell.strip() for cell in row if cell.strip()]
        if cells:
            lines.append(" | ".join(cells))
    return "\n".join(lines)


def paragraph_texts(blocks: Iterable[dict]) -> list[str]:
    return [
        block["text"].strip()
        for block in blocks
        if block["kind"] == "paragraph" and block["text"].strip()
    ]


def answer_number(token: str) -> int:
    token = token.strip()
    if token in CIRCLED:
        return CIRCLED.index(token)
    return int(token) - 1


def strip_choice(text: str) -> str:
    return re.sub(rf"^[{CIRCLED}]\s*", "", text).strip()


def clean_group(text: str) -> str:
    text = re.sub(r"^[ⅠⅡⅢⅣⅤIVX]+\.\s*", "", text).strip()
    return text.replace("형", "").strip()


def parse_exam(unit: int) -> list[Question]:
    blocks = load_blocks(unit, "실전문제")
    answer_start = next(
        i
        for i, block in enumerate(blocks)
        if block["kind"] == "paragraph"
        and re.match(r"^1\.\s*정답\s*[①②③④⑤1-5]", block["text"])
    )

    answer_map: dict[int, tuple[int, str]] = {}
    current_number: int | None = None
    current_answer = 0
    explanation_parts: list[str] = []

    def flush_answer() -> None:
        nonlocal current_number, explanation_parts
        if current_number is not None:
            answer_map[current_number] = (
                current_answer,
                "\n".join(explanation_parts).strip(),
            )
        current_number = None
        explanation_parts = []

    for text in paragraph_texts(blocks[answer_start:]):
        match = re.match(r"^(\d+)\.\s*정답\s*([①②③④⑤1-5])", text)
        if match:
            flush_answer()
            current_number = int(match.group(1))
            current_answer = answer_number(match.group(2))
        elif current_number is not None:
            explanation_parts.append(text)
    flush_answer()

    questions: list[Question] = []
    group = "실전문제"
    pending: list[str] = []
    i = 0
    while i < answer_start:
        block = blocks[i]
        text = block_text(block)
        if not text:
            i += 1
            continue
        if block["kind"] == "paragraph" and re.match(r"^[ⅠⅡⅢⅣⅤ]+\.", text):
            group = clean_group(text)
            pending.clear()
            i += 1
            continue
        match = (
            re.match(r"^(\d+)\.\s+(.+)", text, re.S)
            if block["kind"] == "paragraph"
            else None
        )
        if not match:
            if not re.match(r"^(모페스쿨|.+· 실전문제|내신 기본)", text):
                pending.append(text)
            i += 1
            continue

        number = int(match.group(1))
        prompt = match.group(2).strip()
        choices: list[str] = []
        j = i + 1
        while j < answer_start and len(choices) < 5:
            next_block = blocks[j]
            next_text = block_text(next_block)
            if next_block["kind"] == "paragraph" and re.match(
                rf"^[{CIRCLED}]", next_text
            ):
                choices.append(strip_choice(next_text))
                j += 1
                continue
            break
        if len(choices) != 5:
            pending.append(text)
            i += 1
            continue

        source_parts = [
            part
            for part in pending
            if not re.match(r"^자료\s*\d+\s*[·:]", part)
            and "실제 평가 유형" not in part
        ]
        answer, explanation = answer_map[number]
        questions.append(
            Question(
                number=number,
                group=group,
                source="\n\n".join(source_parts).strip(),
                prompt=prompt,
                choices=choices,
                answer=answer,
                explanation=explanation,
            )
        )
        pending.clear()
        i = j
    return questions


def parse_bank(unit: int) -> tuple[list[Case], list[Question]]:
    blocks = load_blocks(unit, "문제은행")
    answer_index = next(
        i
        for i, block in enumerate(blocks)
        if block["kind"] == "paragraph"
        and re.match(
            r"^(정답과|문제은행 정답|정답·해설)", block["text"].strip()
        )
    )
    representative_index = next(
        (
            i
            for i, block in enumerate(blocks[:answer_index])
            if block["kind"] == "paragraph"
            and re.match(r"^대표\s*(연결|5지선다)", block["text"].strip())
        ),
        answer_index,
    )

    answer_reason: dict[tuple[int, int], tuple[bool, str]] = {}
    answer_keys: dict[tuple[int, int], bool] = {}
    for block in blocks[answer_index:]:
        text = block_text(block)
        for match in re.finditer(
            r"사례\s*(\d+)(?::|\s*\|)\s*([OX](?:\s*[,/]\s*[OX]){5})",
            text,
        ):
            values = re.findall(r"[OX]", match.group(2))
            for item_number, value in enumerate(values, 1):
                answer_keys[(int(match.group(1)), item_number)] = value == "O"
    active_case: int | None = None
    for text in paragraph_texts(blocks[answer_index:]):
        case_heading = re.match(
            r"^(?:사례|자료)\s*(\d+)(?:\.|\s+핵심:)", text
        )
        if case_heading:
            active_case = int(case_heading.group(1))
        match = re.match(r"^사례\s*(\d+)-(\d+)\s+([OX])\s*[—-]\s*(.+)", text, re.S)
        if match:
            answer_reason[(int(match.group(1)), int(match.group(2)))] = (
                match.group(3) == "O",
                match.group(4).strip(),
            )
            continue
        local = re.match(
            r"^(\d+)\.\s*([OX])\s*(?:[·—-]\s*)?(.+)", text, re.S
        )
        if active_case is not None and local:
            answer_reason[(active_case, int(local.group(1)))] = (
                local.group(2) == "O",
                local.group(3).strip(),
            )

    cases: list[Case] = []

    def case_heading(text: str) -> re.Match[str] | None:
        label = r"(?:사례|자료)" if unit == 3 else r"사례"
        return re.search(
            rf"(?:^|\n|\|\s*){label}\s*(\d+)\.\s*(.+)$", text
        )

    i = 0
    while i < representative_index:
        block = blocks[i]
        text = block_text(block)
        match = case_heading(text)
        if not match:
            i += 1
            continue
        case_number = int(match.group(1))
        title = match.group(2).strip()
        source = ""
        questions: list[Question] = []
        j = i + 1
        while j < representative_index:
            next_block = blocks[j]
            next_text = block_text(next_block)
            if case_heading(next_text):
                break
            if next_block["kind"] == "table" and not source:
                rows = next_block.get("rows", [])
                if rows:
                    source = next(
                        (
                            cell.strip()
                            for row in rows
                            for cell in row
                            if cell.strip()
                            and cell.strip() != "자료"
                            and not re.match(r"^자료\s*\d+$", cell.strip())
                            and not re.match(r"^사례\s*\d+\.", cell.strip())
                        ),
                        "",
                    )
            statement = (
                re.match(r"^(\d+)\.\s*(.+?)\s*\(\s*O\s*/\s*X\s*\)\s*$", next_text)
                if next_block["kind"] == "paragraph"
                else None
            )
            if statement:
                item_number = int(statement.group(1))
                truth, reason = answer_reason.get(
                    (case_number, item_number),
                    (
                        answer_keys.get((case_number, item_number), False),
                        "자료의 사실과 해당 개념의 정의를 비교하면 판단할 수 있어.",
                    ),
                )
                questions.append(
                    Question(
                        number=item_number,
                        group=f"사례 {case_number}. {title}",
                        source=source,
                        prompt=statement.group(2).strip(),
                        choices=["O", "X"],
                        answer=0 if truth else 1,
                        explanation=reason,
                        qtype="자료 OX",
                    )
                )
                if len(questions) == 6:
                    j += 1
                    break
            j += 1
        if len(questions) != 6:
            raise ValueError(f"INT2-{unit:02} 사례 {case_number}: {len(questions)}문항")
        cases.append(Case(case_number, title, source, questions))
        i = j

    answer_line = next(
        (
            text
            for text in paragraph_texts(blocks[answer_index:])
            if text.startswith("대표 객관식 정답:")
        ),
        "",
    )
    rep_answers = [
        answer_number(value)
        for value in re.findall(r"[①②③④⑤1-5]", answer_line.split(":", 1)[-1])
    ]
    rep_explanations: dict[int, str] = {}
    for text in paragraph_texts(blocks[answer_index:]):
        match = re.match(r"^(\d+)번:\s*(.+)", text, re.S)
        if match:
            rep_explanations[int(match.group(1))] = match.group(2).strip()

    representative: list[Question] = []
    i = representative_index + 1
    while i < answer_index:
        block = blocks[i]
        text = block_text(block)
        match = (
            re.match(r"^(\d+)\.\s+(.+)", text, re.S)
            if block["kind"] == "paragraph"
            else None
        )
        if not match:
            i += 1
            continue
        number = int(match.group(1))
        choices: list[str] = []
        j = i + 1
        while j < answer_index and len(choices) < 5:
            next_block = blocks[j]
            next_text = block_text(next_block)
            if next_block["kind"] == "paragraph" and re.match(
                rf"^[{CIRCLED}]", next_text
            ):
                choices.append(strip_choice(next_text))
                j += 1
                continue
            break
        if len(choices) == 5 and number <= len(rep_answers):
            representative.append(
                Question(
                    number=number,
                    group="대표 연결",
                    prompt=match.group(2).strip(),
                    choices=choices,
                    answer=rep_answers[number - 1],
                    explanation=rep_explanations.get(
                        number, "정답과 각 선지의 개념을 Word 원고 기준으로 확인한다."
                    ),
                )
            )
            i = j
        else:
            i += 1
    return cases, representative


def parse_concept_sections(unit: int) -> tuple[list[tuple[str, str, str]], list[tuple[str, str]]]:
    blocks = load_blocks(unit, "개념")
    glossary: list[tuple[str, str]] = []
    for block in blocks:
        if block["kind"] != "table":
            continue
        rows = block.get("rows", [])
        if rows and len(rows[0]) >= 2 and rows[0][0].strip() == "용어":
            glossary.extend(
                (row[0].strip(), row[1].strip())
                for row in rows[1:]
                if len(row) >= 2 and row[0].strip() and row[1].strip()
            )
            break

    starts: list[int] = []
    for i, block in enumerate(blocks):
        if block["kind"] != "paragraph":
            continue
        text = block["text"].strip()
        if re.match(r"^(INTRO\.|PART\s+\d+\.|보충 PART\s+[^.]+\.)", text):
            starts.append(i)

    sections: list[tuple[str, str, str]] = []
    stop_pattern = re.compile(r"^(종합 O/X|추가 확인 O/X|보충 확인 O/X|대표 연결 객관식)")
    for index, start in enumerate(starts):
        title = blocks[start]["text"].strip()
        end = starts[index + 1] if index + 1 < len(starts) else len(blocks)
        content_blocks = []
        for block in blocks[start + 1 : end]:
            text = block_text(block)
            if stop_pattern.match(text):
                break
            if text and not text.startswith("틀린 부분 고쳐 쓰기"):
                content_blocks.append(block)
        body_parts: list[str] = []
        point_parts: list[str] = []
        for block in content_blocks:
            if block["kind"] == "paragraph":
                body_parts.append(block["text"].strip())
            else:
                rows = block.get("rows", [])
                for row_index, row in enumerate(rows):
                    cells = [cell.strip() for cell in row if cell.strip()]
                    if not cells:
                        continue
                    line = " · ".join(cells)
                    body_parts.append(line)
                    if row_index > 0 or len(rows) <= 2:
                        point_parts.append(line)
        body = "\n\n".join(dict.fromkeys(body_parts)).strip()
        points = "\n".join(dict.fromkeys(point_parts)).strip()
        if not points:
            points = "\n".join(body_parts[:3]).strip()
        sections.append((title, points, body))
    return sections, glossary


def parse_concept_ox(unit: int) -> list[Question]:
    blocks = load_blocks(unit, "개념")
    texts = paragraph_texts(blocks)
    reason_maps: dict[str, dict[int, tuple[bool, str]]] = {}
    answer_maps: dict[str, list[bool]] = {}
    for text in texts:
        label = (
            "추가"
            if "추가 확인" in text
            else "보충"
            if "보충" in text and ("O/X" in text or "OX" in text or "정답" in text)
            else "종합"
            if "종합" in text and ("O/X" in text or "OX" in text)
            else ""
        )
        for answer_match in re.finditer(
            r"(추가 확인|보충(?: 확인)?|종합)\s*(?:O/X|OX)(?:\s*정답)?\s*:\s*((?:[OX]\s*[,·]\s*)*[OX])",
            text,
        ):
            answer_label = (
                "추가"
                if answer_match.group(1).startswith("추가")
                else "보충"
                if answer_match.group(1).startswith("보충")
                else "종합"
            )
            answer_maps[answer_label] = [
                value == "O" for value in re.findall(r"[OX]", answer_match.group(2))
            ]
        single_reason = re.match(
            r"^(추가 확인|보충(?: 확인)?|종합)\s*(?:O/X|OX)\s*(\d+)\.\s*([OX])\s*[·—-]\s*(.+)",
            text,
            re.S,
        )
        if single_reason:
            reason_label = (
                "추가"
                if single_reason.group(1).startswith("추가")
                else "보충"
                if single_reason.group(1).startswith("보충")
                else "종합"
            )
            reason_maps.setdefault(reason_label, {})[int(single_reason.group(2))] = (
                single_reason.group(3) == "O",
                single_reason.group(4).strip(),
            )
        if "O/X 이유:" not in text:
            continue
        entries: dict[int, tuple[bool, str]] = {}
        tail = text.split("O/X 이유:", 1)[1].strip()
        for match in re.finditer(
            r"(\d+)번\s+([OX])\s*[—-]\s*(.*?)(?=\s+\d+번\s+[OX]\s*[—-]|$)",
            tail,
            re.S,
        ):
            entries[int(match.group(1))] = (
                match.group(2) == "O",
                match.group(3).strip(),
            )
        if entries:
            reason_maps.setdefault(
                label or f"기타{len(reason_maps)}", {}
            ).update(entries)

    groups: list[tuple[str, list[tuple[int, str]]]] = []
    current: list[tuple[int, str]] = []
    current_label = ""
    in_ox = False
    for text in texts:
        if re.match(r"^(종합 O/X|추가 확인 O/X|보충 확인 O/X)", text):
            if current:
                groups.append((current_label, current))
            current = []
            current_label = (
                "추가"
                if text.startswith("추가")
                else "보충"
                if text.startswith("보충")
                else "종합"
            )
            in_ox = True
            continue
        if in_ox and text.startswith("대표 연결 객관식"):
            if current:
                groups.append((current_label, current))
            current = []
            in_ox = False
            continue
        if not in_ox:
            continue
        match = re.match(
            r"^(?:추가\s*)?(\d+)\.\s*(.+?)\s*\(\s*O\s*/\s*X\s*\)\s*$", text
        )
        if match:
            current.append((int(match.group(1)), match.group(2).strip()))
    if current:
        groups.append((current_label, current))

    questions: list[Question] = []
    for label, group in groups:
        reasons = reason_maps.get(label, {})
        answers = answer_maps.get(label, [])
        for number, prompt in group:
            truth, reason = reasons.get(
                number,
                (
                    answers[number - 1] if number <= len(answers) else False,
                    "자료의 사실과 해당 개념의 정의를 비교하면 판단할 수 있어.",
                ),
            )
            questions.append(
                Question(
                    number=number,
                    group="개념 확인",
                    prompt=prompt,
                    choices=["O", "X"],
                    answer=0 if truth else 1,
                    explanation=reason,
                    qtype="개념 OX",
                )
            )
    return questions


def dart_string(value: str) -> str:
    value = value.replace("\\", "\\\\").replace("$", r"\$")
    value = value.replace("'''", "\\'\\'\\'")
    return "'''" + value + "'''"


def question_dart(question: Question, qid: str) -> str:
    lines = ["  SocialQuestion(", f"    id: {dart_string(qid)},", f"    group: {dart_string(question.group)},"]
    if question.source:
        lines.append(f"    source: {dart_string(question.source)},")
    if question.qtype != "선택형":
        lines.append(f"    type: {dart_string(question.qtype)},")
    lines.extend(
        [
            f"    prompt: {dart_string(question.prompt)},",
            "    choices: const [",
            *[f"      {dart_string(choice)}," for choice in question.choices],
            "    ],",
            f"    answerIndex: {question.answer},",
            f"    explanation: {dart_string(question.explanation)},",
            "  ),",
        ]
    )
    return "\n".join(lines)


def list_dart(name: str, type_name: str, items: list[str]) -> str:
    if not items:
        return f"const List<{type_name}> {name} = <{type_name}>[];\n"
    return (
        f"final List<{type_name}> {name} = <{type_name}>[\n"
        + "\n".join(items)
        + "\n];\n"
    )


def current_file(unit: int) -> Path:
    return DATA_DIR / ("social_integrated_unit1.dart" if unit == 1 else f"social_integrated_unit{unit:02}.dart")


# First Word item not already represented by the current app data.
EXAM_START = {
    1: 17,
    2: 19,
    3: 21,
    4: 19,
    5: 19,
    6: 19,
    7: 19,
    8: 19,
    9: 19,
    10: 19,
    11: 19,
    12: 19,
    13: 19,
    14: 19,
    15: 19,
    16: 19,
}

CASE_START = {
    1: 13,
    2: 13,
    3: 11,
    4: 13,
    5: 13,
    6: 13,
    7: 13,
    8: 13,
    9: 13,
    10: 13,
    11: 13,
    12: 13,
    13: 13,
    14: 13,
    15: 13,
    16: 13,
}

REP_START = {
    1: 999,
    2: 999,
    3: 999,
    4: 999,
    5: 999,
    6: 999,
    7: 999,
    8: 11,
    9: 11,
    10: 11,
    11: 11,
    12: 11,
    13: 11,
    14: 11,
    15: 11,
    16: 11,
}

# These Word headings are wording revisions of concept pages already present in
# the app.  Append-only sync must not create duplicate pages for them.
SECTION_SKIP_TITLES = {
    2: {'''PART 2. 자유와 평등을 “권리”로 선언하다'''},
    4: {'''PART 3. 평등권 — “똑같이”보다 “부당한 차별이 없는가”'''},
    5: {'''PART 3. 과잉금지원칙 — ‘필요 이상으로 제한했는가?’'''},
    7: {'''PART 3. 정의를 보는 두 관점 — 자유주의와 공동체주의'''},
    8: {
        '''PART 4. 합리적 선택은 ‘가장 싼 것’이 아니다''',
        '''PART 7. 가격표 밖의 비용과 편익 — 외부효과''',
        '''보충 PART A. 윤리적 소비 — 가격표 너머까지 고려하는 소비''',
    },
    9: {
        '''PART 1. 소득·지출·저축을 먼저 구분한다''',
        '''PART 3. 이자는 ‘돈을 빌려 쓰는 대가’ 또는 ‘맡긴 돈의 보상’이다''',
        '''PART 4. 물가가 오르면 같은 돈의 실제 구매력은 줄 수 있다''',
        '''PART 5. 수익이 높을수록 위험도 함께 볼 필요가 있다''',
        '''PART 6. 분산 투자는 위험을 ‘없애는 것’이 아니라 ‘나누는 것’이다''',
    },
    11: {'*'},
    13: {'*'},
    14: {'*'},
}


def build() -> str:
    chunks = [
        "// GENERATED from assets/social/int2 canonical Word manuscripts.",
        "// Append-only P1/P2 synchronization; do not edit existing unit IDs here.",
        "import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';",
        "",
    ]
    report: list[str] = []
    for unit in range(1, 17):
        source_text = current_file(unit).read_text(encoding="utf-8")
        prefix = f"socialInt2P2Unit{unit:02}"

        sections, glossary = parse_concept_sections(unit)
        section_items: list[str] = []
        skipped_titles = SECTION_SKIP_TITLES.get(unit, set())
        for title, points, body in sections:
            if title in source_text or '*' in skipped_titles or title in skipped_titles:
                continue
            section_items.append(
                "  SocialConceptSection(\n"
                f"    title: {dart_string(title)},\n"
                f"    points: {dart_string(points)},\n"
                f"    body: {dart_string(body)},\n"
                "  ),"
            )
        glossary_items: list[str] = []
        for term, explanation in glossary:
            if re.search(rf"term:\s*(?:'''|')?{re.escape(term)}", source_text):
                continue
            glossary_items.append(
                "  SocialGlossaryItem(\n"
                f"    term: {dart_string(term)},\n"
                f"    explanation: {dart_string(explanation)},\n"
                "  ),"
            )

        concept_questions = parse_concept_ox(unit)
        concept_items: list[str] = []
        existing_ox_numbers = [int(value) for value in re.findall(rf"INT2-{unit:02}-C-OX-(\d+)", source_text)]
        next_ox = max(existing_ox_numbers, default=0) + 1
        for question in concept_questions:
            if question.prompt in source_text:
                continue
            qid = f"INT2-{unit:02}-C-OX-{next_ox:02}"
            concept_items.append(question_dart(question, qid))
            next_ox += 1

        cases, representative = parse_bank(unit)
        practice_items: list[str] = []
        bank_number = (CASE_START[unit] - 1) * 6 + 1
        for case in cases:
            if case.number < CASE_START[unit]:
                continue
            for question in case.questions:
                qid = f"INT2-{unit:02}-B-{bank_number:03}"
                practice_items.append(question_dart(question, qid))
                bank_number += 1
        rep_number = REP_START[unit]
        for question in representative:
            if question.number < REP_START[unit]:
                continue
            qid = f"INT2-{unit:02}-R-{rep_number:03}"
            practice_items.append(question_dart(question, qid))
            rep_number += 1

        exams = parse_exam(unit)
        exam_items: list[str] = []
        for question in exams:
            if question.number < EXAM_START[unit]:
                continue
            if unit == 1:
                qid = f"INT2-01-P-{question.number:03}"
            elif unit == 3:
                qid = f"INT2-03-E-MC-{question.number - 12:02}"
            else:
                qid = f"INT2-{unit:02}-E-{question.number:02}"
            exam_items.append(question_dart(question, qid))

        chunks.extend(
            [
                list_dart(f"{prefix}Sections", "SocialConceptSection", section_items),
                list_dart(f"{prefix}Glossary", "SocialGlossaryItem", glossary_items),
                list_dart(f"{prefix}ConceptQuestions", "SocialQuestion", concept_items),
                list_dart(f"{prefix}PracticeQuestions", "SocialQuestion", practice_items),
                list_dart(f"{prefix}ExamQuestions", "SocialQuestion", exam_items),
            ]
        )
        report.append(
            f"{unit:02}: sections={len(section_items)}, glossary={len(glossary_items)}, "
            f"concept={len(concept_items)}, practice={len(practice_items)}, exam={len(exam_items)}"
        )
    print("\n".join(report))
    return "\n".join(chunks).rstrip() + "\n"


if __name__ == "__main__":
    OUTPUT.write_text(build(), encoding="utf-8", newline="\n")
    print(f"Wrote {OUTPUT}")
