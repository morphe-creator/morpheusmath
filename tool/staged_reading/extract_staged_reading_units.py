#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""생활 철학 원고(docx) → JSON. 읽기 전용으로 원고를 파싱한다."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path("/workspace/phil_stage_review/final")
OUT = Path("/workspace/phil_app/generated")

CIRCLES = "①②③④"
CIRCLE_TO_I = {ch: i for i, ch in enumerate(CIRCLES)}
CIRCLE_LINE = re.compile(r"^\s*([①②③④])\s*(.*)$")
NUM_DOT = re.compile(r"^(\d+)\.\s+(.*)$")
NUM_SEC = re.compile(r"^(\d{2})\s+(.+)$")
ANS_LINE = re.compile(
    r"^(\d+)\s*번\s*[|｜]?\s*정답\s*[:：]?\s*([①②③④1-4])\s*(.*)$"
)
BLANKISH = re.compile(r"^[\s_…ㅡ─–-]*$")
SCORE_LINE = re.compile(r"이름:|점수:")

SECTION_KEYS = (
    "이야기 읽기",
    "이야기 독해",
    "상황 독해",
    "이야기 문제",
    "이야기에서 철학자의 생각",
    "철학자의 생각으로 정리",
    "철학자는 어떤 시대",
    "생각을 넓히는 글",
    "비교·추론",
    "비교/추론",
    "주장·반론",
    "적용 독해",
    "설명 글 문제",
    "설명문 문제",
    "어려운 낱말",
    "오늘 배운 철학",
    "철학적 관점",
    "나의 이야기로",
    "짧은 근거",
    "철학과 연결",
    "철학과 생활",
)

# 긴 이름 우선
PHILOSOPHERS: list[tuple[str, str, str, str | None]] = [
    ("존 스튜어트 밀", "mill", "존 스튜어트 밀", None),
    ("존 듀이", "dewey", "존 듀이", None),
    ("아리스토텔레스", "aristotle", "아리스토텔레스", "PH-AN-05"),
    ("헤라클레이토스", "heraclitus", "헤라클레이토스", "PH-AN-02"),
    ("파르메니데스", "parmenides", "파르메니데스", "PH-AN-02"),
    ("소크라테스", "socrates", "소크라테스", "PH-AN-03"),
    ("에피쿠로스", "epicurus", "에피쿠로스", "PH-AN-06"),
    ("스토아학파", "stoics", "스토아학파", "PH-AN-06"),
    ("스토아", "stoics", "스토아학파", "PH-AN-06"),
    ("왕양명", "wang_yangming", "왕수인", "PH-EM-06"),
    ("왕수인", "wang_yangming", "왕수인", "PH-EM-06"),
    ("박지원", "park_jiwon", "박지원", None),
    ("함석헌", "ham_seokheon", "함석헌", "PH-EC-03"),
    ("주희", "zhu_xi", "주희", "PH-EM-05"),
    ("이황", "yi_hwang", "이황", "PH-EM-07"),
    ("원효", "wonhyo", "원효", "PH-EM-03"),
    ("벤담", "bentham", "벤담", None),
    ("베이컨", "bacon", "베이컨", "PH-MO-01"),
    ("칸트", "kant", "칸트", "PH-MO-06"),
    ("로크", "locke", "로크", "PH-MO-04"),
    ("루소", "rousseau", "루소", None),
    ("공자", "confucius", "공자", "PH-EA-01"),
    ("맹자", "mencius", "맹자", "PH-EA-02"),
    ("순자", "xunzi", "순자", "PH-EA-02"),
    ("장자", "zhuangzi", "장자", "PH-EA-03"),
    ("노자", "laozi", "노자", "PH-EA-03"),
    ("듀이", "dewey", "존 듀이", None),
]

EXPECTED_Q = {1: 5, 2: 5, 3: 6, 4: 6, 5: 8, 6: 8, 7: 8}
EVAL_Q = 10
FIELD = "philosophy"
FIELD_LABEL_KO = "철학"
CORNER_LABEL_KO = "단계별 훈련"


def docx_paras(path: Path) -> list[str]:
    from zipfile import ZipFile

    with ZipFile(path) as z:
        xml = z.read("word/document.xml").decode("utf-8")
    out: list[str] = []
    for para in re.findall(r"<w:p\b[^>]*>.*?</w:p>", xml, flags=re.S):
        texts = re.findall(r"<w:t[^>]*>(.*?)</w:t>", para, flags=re.S)
        if not texts:
            continue
        t = "".join(texts)
        t = t.replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")
        t = t.replace("\xa0", " ").strip()
        if t:
            out.append(t)
    return out


def is_answer_head(text: str) -> bool:
    s = text.replace(" ", "")
    return "정답과해설" in s or bool(re.match(r"^\d{0,2}단원정답", s))


def _looks_like_section_title(title: str) -> bool:
    # · 는 '비교·추론'처럼 제목 안에도 쓰이므로 여기서 자르지 않는다.
    head = re.split(r"\s*[—–|｜]\s*", title, maxsplit=1)[0].strip()
    head = re.sub(r"\s*·\s*\d+~?\d*번\s*$", "", head).strip()
    return any(head == k or head.startswith(k) for k in SECTION_KEYS)


def is_numbered_section(text: str) -> bool:
    m = NUM_SEC.match(text)
    if m:
        title = m.group(2)
        if _looks_like_section_title(title):
            return True
    m2 = NUM_DOT.match(text)
    if not m2:
        return False
    return _looks_like_section_title(m2.group(2))


def section_title(text: str) -> str:
    m = NUM_SEC.match(text)
    if m and is_numbered_section(text):
        return re.split(r"[—·|]", m.group(2), maxsplit=1)[0].strip()
    m2 = NUM_DOT.match(text)
    if m2 and is_numbered_section(text):
        return re.split(r"[—·|]", m2.group(2), maxsplit=1)[0].strip()
    return text


def is_front_hint_head(text: str) -> bool:
    return text.startswith("먼저 만나는 철학자")


def is_passage_head(text: str) -> tuple[bool, str]:
    if text.startswith("지문"):
        # 지문 1  |  제목 / 지문 1. 제목 / 지문 1 · 제목
        rest = re.sub(r"^지문\s*\d+\s*[.·|｜]?\s*", "", text).strip()
        rest = rest.lstrip("|").strip()
        return True, rest or text
    if text.startswith("문제 ") and re.match(r"^문제\s*\d+", text):
        return False, ""
    return False, ""


def parse_questions_from(paras: list[str], start: int, end: int) -> tuple[list[dict], list[str]]:
    """[start, end) 구간에서 4지선다 문항을 모은다."""
    warnings: list[str] = []
    questions: list[dict] = []
    i = start
    while i < end:
        t = paras[i]
        if is_numbered_section(t) or is_answer_head(t) or is_front_hint_head(t):
            i += 1
            continue
        if is_passage_head(t)[0] or t.startswith("문제 "):
            i += 1
            continue
        m = NUM_DOT.match(t)
        if not m:
            i += 1
            continue
        no = int(m.group(1))
        prompt = m.group(2).strip()
        j = i + 1
        # 문항 줄이 이어지면 붙인다. 다만 다음이 보기/절이면 멈춤.
        while j < end:
            nxt = paras[j]
            if CIRCLE_LINE.match(nxt) or NUM_DOT.match(nxt) or is_numbered_section(nxt):
                break
            if is_answer_head(nxt) or is_passage_head(nxt)[0] or nxt.startswith("문제 "):
                break
            if nxt.startswith("※"):
                break
            prompt = f"{prompt} {nxt}".strip()
            j += 1
        choices: list[str] = []
        while j < end and len(choices) < 4:
            nxt = paras[j]
            cm = CIRCLE_LINE.match(nxt)
            if cm:
                idx = CIRCLE_TO_I[cm.group(1)]
                # 순서가 ①②③④가 아니면 경고하되 위치대로 채움
                while len(choices) < idx:
                    choices.append("")
                text = cm.group(2).strip()
                j += 1
                while j < end:
                    more = paras[j]
                    if (
                        CIRCLE_LINE.match(more)
                        or NUM_DOT.match(more)
                        or is_numbered_section(more)
                        or is_answer_head(more)
                        or is_passage_head(more)[0]
                    ):
                        break
                    if more.startswith("※") or more.startswith("지문"):
                        break
                    text = f"{text} {more}".strip()
                    j += 1
                if idx < len(choices):
                    choices[idx] = text
                else:
                    choices.append(text)
                continue
            # 보기가 아닌 줄이면 문항 파싱 종료
            break
        if len([c for c in choices if c]) == 4 and len(choices) == 4:
            questions.append(
                {
                    "no": no,
                    "prompt": prompt,
                    "choices": choices,
                    "answer_index": None,
                    "explanation": "",
                }
            )
            i = j
            continue
        if m and not is_numbered_section(t):
            warnings.append(f"문항 {no} 보기 수 {len(choices)}: {prompt[:40]}")
        i += 1
    return questions, warnings


def parse_answers(paras: list[str]) -> dict[int, dict]:
    out: dict[int, dict] = {}
    i = 0
    while i < len(paras):
        t = paras[i]
        m = ANS_LINE.match(t)
        if not m:
            i += 1
            continue
        no = int(m.group(1))
        mark = m.group(2)
        if mark in "1234":
            idx = int(mark) - 1
        else:
            idx = CIRCLE_TO_I[mark]
        rest = (m.group(3) or "").strip()
        expl_parts: list[str] = []
        if rest and not rest.startswith("왜 "):
            # '③  강아지' 같은 짧은 답 문구는 해설 보강용
            expl_parts.append(rest)
        j = i + 1
        while j < len(paras):
            nxt = paras[j]
            if ANS_LINE.match(nxt) or is_answer_head(nxt):
                break
            if nxt.startswith("지문 ") and "정답" not in nxt:
                # 다음 지문 제목
                if re.match(r"^지문\s*\d+", nxt) and "정답" not in nxt:
                    break
            expl_parts.append(nxt)
            j += 1
        expl = " ".join(expl_parts).strip()
        expl = re.sub(r"^왜\s*(?:정답일까요|그럴까요)\?\s*", "", expl)
        expl = re.sub(r"^해설\s*\|\s*", "", expl)
        out[no] = {"answer_index": idx, "explanation": expl}
        i = j
    return out


def split_answer_start(paras: list[str]) -> int:
    for i, t in enumerate(paras):
        if is_answer_head(t):
            return i
    return len(paras)


def apply_answers(questions: list[dict], answers: dict[int, dict], warnings: list[str], label: str) -> None:
    for q in questions:
        info = answers.get(q["no"])
        if not info:
            warnings.append(f"{label} {q['no']}번 정답 없음")
            continue
        q["answer_index"] = info["answer_index"]
        q["explanation"] = info["explanation"]


def extract_philosophers(texts: list[str]) -> list[dict]:
    found: list[dict] = []
    seen: set[str] = set()
    blob_lines = texts
    for line in blob_lines:
        # bullet "• 이름: 설명"
        for m in re.finditer(r"•\s*([^:：]{1,30})\s*[:：]\s*(.+)$", line):
            raw_name = m.group(1).strip()
            one = m.group(2).strip()
            rec = match_philosopher(raw_name)
            if rec and rec["id"] not in seen:
                rec = dict(rec)
                rec["one_line"] = one
                found.append(rec)
                seen.add(rec["id"])
        # "공자의 생각 | 설명" or "공자의 생각설명"
        for key, pid, name, unit in PHILOSOPHERS:
            if pid in seen:
                continue
            # 템플릿의 "공자: 설명", "공자 | 설명" 형식도 대사로 보존한다.
            named = re.search(
                r"(?:^|\s)" + re.escape(key) + r"\s*[:：|｜]\s*(.+)$",
                line,
            )
            if named:
                found.append(
                    {
                        "id": pid,
                        "name_ko": name,
                        "one_line": named.group(1).strip(),
                        "nonfiction_unit_id": unit,
                    }
                )
                seen.add(pid)
                continue
            pat = re.compile(re.escape(key) + r"의\s*(생각|가르침)\s*(?:[|｜—–-]\s*)?(.*)$")
            m = pat.search(line)
            if m:
                one = (m.group(2) or "").strip()
                found.append(
                    {
                        "id": pid,
                        "name_ko": name,
                        "one_line": one,
                        "nonfiction_unit_id": unit,
                    }
                )
                seen.add(pid)
                continue
            if "불교의 가르침" in line and "buddhism" not in seen:
                one = re.sub(r"^.*불교의 가르침\s*(?:[|｜—–-]\s*)?", "", line).strip()
                buddha_unit = "PH-EA-06" if any(x in line for x in ("무상", "연기")) else "PH-EA-05"
                found.append(
                    {
                        "id": "buddhism",
                        "name_ko": "불교",
                        "one_line": one,
                        "nonfiction_unit_id": buddha_unit,
                    }
                )
                seen.add("buddhism")
    # fallback: 일부 대사를 찾았더라도 함께 언급된 다른 철학자를 빠뜨리지 않는다.
    blob = "\n".join(blob_lines)
    for key, pid, name, unit in PHILOSOPHERS:
        if pid in seen:
            continue
        if key in blob:
            found.append(
                {
                    "id": pid,
                    "name_ko": name,
                    "one_line": "",
                    "nonfiction_unit_id": unit,
                }
            )
            seen.add(pid)
    if "불교" in blob and "buddhism" not in seen:
        unit = "PH-EA-06" if any(x in blob for x in ("무상", "연기")) else "PH-EA-05"
        found.append(
            {
                "id": "buddhism",
                "name_ko": "불교",
                "one_line": "",
                "nonfiction_unit_id": unit,
            }
        )
    return found


def match_philosopher(raw: str) -> dict | None:
    raw = re.sub(r"[\(（].*?[\)）]", "", raw).strip()
    for key, pid, name, unit in PHILOSOPHERS:
        if key in raw:
            return {
                "id": pid,
                "name_ko": name,
                "one_line": "",
                "nonfiction_unit_id": unit,
            }
    if "불교" in raw:
        return {
            "id": "buddhism",
            "name_ko": "불교",
            "one_line": "",
            "nonfiction_unit_id": "PH-EA-05",
        }
    return None


def section_kind(title: str) -> str:
    if "먼저 만나는" in title:
        return "front_hint"
    if "이야기에서 철학" in title:
        return "after_story_phil"
    if "철학자의 생각으로 정리" in title:
        return "after_q_phil"
    if "철학자는 어떤 시대" in title:
        return "era"
    if "이야기 읽기" in title:
        return "story"
    if any(k in title for k in ("이야기 문제", "이야기 독해", "상황 독해")):
        return "story_q"
    if "생각을 넓히는" in title:
        return "explain"
    if any(k in title for k in ("설명 글 문제", "설명문 문제", "비교·추론", "주장·반론", "적용 독해")):
        return "explain_q"
    if "낱말" in title:
        return "glossary"
    if any(k in title for k in ("오늘 배운 철학", "철학적 관점", "철학과 연결", "철학과 생활")):
        return "connect"
    if "나의 이야기로" in title:
        return "writing_story"
    if "짧은 근거" in title:
        return "writing_evidence"
    return "other"


def collect_sections(paras: list[str], end: int) -> list[tuple[str, int, int, str]]:
    """(kind, start, end, raw_title) 목록."""
    marks: list[tuple[int, str]] = []
    for i, t in enumerate(paras[:end]):
        if is_front_hint_head(t):
            marks.append((i, t))
        elif is_numbered_section(t):
            marks.append((i, t))
    sections: list[tuple[str, int, int, str]] = []
    for i, (idx, title) in enumerate(marks):
        nxt = marks[i + 1][0] if i + 1 < len(marks) else end
        kind = section_kind(title)
        # 본문은 제목 다음 줄부터
        sections.append((kind, idx + 1, nxt, title))
    return sections


def paras_slice(paras: list[str], a: int, b: int) -> list[str]:
    return [t for t in paras[a:b] if not SCORE_LINE.search(t)]


def parse_glossary(lines: list[str]) -> dict[str, str]:
    body = [t for t in lines if t not in ("낱말", "쉬운 뜻과 예문", "뜻과 쉬운 설명", "쉬운 뜻과 예시", "뜻", "예시")]
    out: dict[str, str] = {}
    i = 0
    while i < len(body):
        word = body[i].strip()
        if i + 1 < len(body) and len(word) <= 20 and not word.endswith("다."):
            meaning = body[i + 1].strip()
            if word and meaning:
                out[word] = meaning
                i += 2
                continue
        i += 1
    return out


def parse_writings(sections: list[tuple[str, int, int, str]], paras: list[str], unit_id: str) -> list[dict]:
    writings: list[dict] = []
    n = 0
    for kind, a, b, title in sections:
        if kind not in ("writing_story", "writing_evidence"):
            continue
        lines = paras_slice(paras, a, b)
        prompt_parts: list[str] = []
        starter = "내 생각:"
        hint = ""
        for t in lines:
            if t.startswith("※"):
                hint = t.lstrip("※").strip()
                continue
            if re.match(r"^(내 생각|나의 생각|나의 판단|근거 문장|이유)\s*:", t):
                label = t.split(":", 1)[0].strip()
                if not writings or starter == "내 생각:":
                    starter = label + ":"
                continue
            if BLANKISH.match(t.replace("_", "").replace(" ", "")):
                continue
            if set(t) <= set("_… ＿"):
                continue
            prompt_parts.append(t)
        prompt = " ".join(prompt_parts).strip()
        if not prompt:
            continue
        n += 1
        writings.append(
            {
                "id": f"{unit_id}-W{n}",
                "prompt": prompt,
                "starter": starter,
                "sample_answer": "",
                "self_check_hint": hint or "정답은 없어요. 자신의 생각과 이유를 적어 보세요.",
            }
        )
    return writings


def infer_passage_ref(no: int, story_nos: set[int], explain_nos: set[int]) -> str | None:
    if no in story_nos:
        return "story"
    if no in explain_nos:
        return "explain"
    return None


def placement_for(stage: int) -> str:
    if stage <= 3:
        return "frontHint"
    if stage <= 5:
        return "afterStory"
    return "afterQuestions"


def parse_unit(path: Path, stage: int, number: int) -> tuple[dict, list[str]]:
    warnings: list[str] = []
    paras = docx_paras(path)
    unit_id = f"SR-{FIELD}-S{stage}-{number:02d}"
    title = path.stem.split("_", 2)[-1] if "_" in path.stem else path.stem
    # 문서 안의 제목(보통 두 번째 줄)을 우선
    for t in paras[:5]:
        if "모페스쿨" in t or "단계" in t and "단원" in t:
            continue
        if "권장" in t or "독해" in t or "문항" in t or "목표" in t:
            continue
        if 2 <= len(t) <= 60:
            title = t
            break

    ans_at = split_answer_start(paras)
    answers = parse_answers(paras[ans_at:])
    sections = collect_sections(paras, ans_at)

    story: list[str] = []
    explain: list[str] = []
    front_hint: list[str] = []
    after_story: list[str] = []
    after_q: list[str] = []
    era: list[str] = []
    connect: list[str] = []
    glossary: dict[str, str] = {}
    story_q_range: list[tuple[int, int]] = []
    explain_q_range: list[tuple[int, int]] = []

    for kind, a, b, raw in sections:
        body = paras_slice(paras, a, b)
        if kind == "front_hint":
            front_hint.extend(body)
        elif kind == "after_story_phil":
            after_story.extend(body)
        elif kind == "after_q_phil":
            after_q.extend(body)
        elif kind == "era":
            era.extend(body)
        elif kind == "story":
            story.extend(body)
        elif kind == "explain":
            explain.extend(body)
        elif kind == "glossary":
            glossary = parse_glossary(body)
        elif kind == "connect":
            connect.extend(body)
        elif kind == "story_q":
            story_q_range.append((a - 1, b))  # 제목 줄부터 (문항이 제목 다음)
        elif kind == "explain_q":
            explain_q_range.append((a - 1, b))

    questions: list[dict] = []
    story_nos: set[int] = set()
    explain_nos: set[int] = set()
    for a, b in story_q_range:
        qs, w = parse_questions_from(paras, a, b)
        warnings.extend(f"{unit_id} {x}" for x in w)
        for q in qs:
            story_nos.add(q["no"])
        questions.extend(qs)
    for a, b in explain_q_range:
        qs, w = parse_questions_from(paras, a, b)
        warnings.extend(f"{unit_id} {x}" for x in w)
        for q in qs:
            explain_nos.add(q["no"])
        questions.extend(qs)

    # 절을 못 나눈 경우 전체에서 문항 수집
    if not questions:
        qs, w = parse_questions_from(paras, 0, ans_at)
        warnings.extend(f"{unit_id} fallback {x}" for x in w)
        questions = qs

    # 번호순 정렬, 중복 제거
    uniq: dict[int, dict] = {}
    for q in questions:
        uniq[q["no"]] = q
    questions = [uniq[k] for k in sorted(uniq)]

    apply_answers(questions, answers, warnings, unit_id)

    expected = EXPECTED_Q[stage]
    if len(questions) != expected:
        warnings.append(f"{unit_id} 문항 수 {len(questions)} (기대 {expected})")
    for q in questions:
        if q["answer_index"] is None or q["answer_index"] < 0 or q["answer_index"] > 3:
            warnings.append(f"{unit_id} {q['no']}번 정답 인덱스 오류: {q['answer_index']}")
        if len(q["choices"]) != 4 or any(not c.strip() for c in q["choices"]):
            warnings.append(f"{unit_id} {q['no']}번 보기 오류")

    phil_texts = front_hint + after_story + after_q + connect + era
    philosophers = extract_philosophers(phil_texts)
    writings = parse_writings(sections, paras, unit_id)

    items = []
    for q in questions:
        items.append(
            {
                "id": f"{unit_id}-Q{q['no']}",
                "no": q["no"],
                "prompt": q["prompt"],
                "passage_ref": infer_passage_ref(q["no"], story_nos, explain_nos),
                "choices": q["choices"],
                "answer_index": q["answer_index"],
                "explanation": q["explanation"],
                "diagnostic_eligible": False,
                "passage_title": "",
                "passage_paragraphs": [],
            }
        )

    unit = {
        "id": unit_id,
        "field": FIELD,
        "field_label_ko": FIELD_LABEL_KO,
        "stage": stage,
        "number": number,
        "kind": "unit",
        "title": title,
        "story_paragraphs": story,
        "explain_paragraphs": explain,
        "questions": items,
        "intro_placement": placement_for(stage),
        "philosophers": philosophers,
        "front_hint": front_hint,
        "after_story_philosophers": after_story,
        "after_question_philosophers": after_q + era,
        "connect": connect,
        "writings": writings,
        "glossary": glossary,
        "source_file": str(path.name),
    }
    return unit, warnings


def parse_exam(problem: Path, answer: Path, stage: int, set_id: str) -> tuple[dict, list[str]]:
    warnings: list[str] = []
    unit_id = f"SR-{FIELD}-S{stage}-E{set_id}"
    paras = docx_paras(problem)
    ans_paras = docx_paras(answer)
    answers = parse_answers(ans_paras)

    # 지문 구간
    marks: list[tuple[int, str]] = []
    for i, t in enumerate(paras):
        ok, title = is_passage_head(t)
        if ok:
            marks.append((i, title or t))
            continue
        m = NUM_SEC.match(t)
        if m and not any(k in m.group(2) for k in SECTION_KEYS + ("통합",)):
            # '01  고장 난 운동장 시계'
            title = m.group(2).strip()
            if not title.startswith("문제") and "평가" not in title:
                marks.append((i, title))

    passages: list[dict] = []
    # 지문 끝은 다음 지문 또는 첫 문항 또는 '문제 1~5'
    q_starts = [i for i, t in enumerate(paras) if NUM_DOT.match(t) and not is_numbered_section(t)]
    first_q = q_starts[0] if q_starts else len(paras)
    for i, (idx, title) in enumerate(marks):
        if i + 1 < len(marks):
            end = marks[i + 1][0]
        else:
            end = len(paras)
        # 지문 본문은 제목 다음부터, 문항이 시작되면 자름
        body_end = end
        for j in range(idx + 1, end):
            if NUM_DOT.match(paras[j]) and not is_numbered_section(paras[j]):
                body_end = j
                break
            if paras[j].startswith("문제 ") and re.match(r"^문제\s*\d+", paras[j]):
                body_end = j
                break
        body = paras_slice(paras, idx + 1, body_end)
        passages.append({"title": title, "paragraphs": body, "start": idx, "body_end": body_end})

    qs, w = parse_questions_from(paras, 0, len(paras))
    warnings.extend(f"{unit_id} {x}" for x in w)
    uniq: dict[int, dict] = {}
    for q in qs:
        uniq[q["no"]] = q
    questions = [uniq[k] for k in sorted(uniq)]
    apply_answers(questions, answers, warnings, unit_id)

    if len(questions) != EVAL_Q:
        warnings.append(f"{unit_id} 문항 수 {len(questions)} (기대 {EVAL_Q})")

    def passage_for(no: int) -> dict:
        # 문항 번호가 지문 뒤에 나오면 그 지문, 없으면 1~5 / 6~10
        for p in reversed(passages):
            # 이 지문 다음에 나온 문항들
            after = p["body_end"]
            nxt = len(paras)
            for p2 in passages:
                if p2["start"] > p["start"]:
                    nxt = p2["start"]
                    break
            # 대략 번호로
            pass
        if no <= 5 and passages:
            return passages[0]
        if no >= 6 and len(passages) >= 2:
            return passages[1]
        return passages[0] if passages else {"title": "", "paragraphs": []}

    # 더 정확히: 각 지문의 body_end 이후부터 다음 지문 전까지의 문항 번호
    assigned: dict[int, dict] = {}
    for pi, p in enumerate(passages):
        start = p["body_end"]
        end = passages[pi + 1]["start"] if pi + 1 < len(passages) else len(paras)
        for q in questions:
            # 문항 텍스트 위치 재검색
            pass
    # 위치 기반
    qpos: dict[int, int] = {}
    for i, t in enumerate(paras):
        m = NUM_DOT.match(t)
        if m and not is_numbered_section(t):
            no = int(m.group(1))
            if no not in qpos:
                qpos[no] = i
    for q in questions:
        pos = qpos.get(q["no"], 10**9)
        chosen = None
        for p in passages:
            # 이 지문의 본문 끝 이후, 다음 지문 전
            start = p["body_end"]
            nxts = [x["start"] for x in passages if x["start"] > p["start"]]
            end = nxts[0] if nxts else len(paras)
            if start <= pos < end:
                chosen = p
                break
        if chosen is None:
            chosen = passage_for(q["no"])
        assigned[q["no"]] = chosen

    items = []
    for q in questions:
        p = assigned.get(q["no"], {"title": "", "paragraphs": []})
        if q["answer_index"] is None:
            warnings.append(f"{unit_id} {q['no']}번 정답 없음")
        items.append(
            {
                "id": f"{unit_id}-Q{q['no']}",
                "no": q["no"],
                "prompt": q["prompt"],
                "passage_ref": None,
                "choices": q["choices"],
                "answer_index": q["answer_index"],
                "explanation": q["explanation"],
                "diagnostic_eligible": True,
                "passage_title": p.get("title") or "",
                "passage_paragraphs": p.get("paragraphs") or [],
            }
        )

    title = f"{stage}단계 통합평가 {set_id}"
    for t in paras[:4]:
        if "통합" in t and "평가" in t:
            title = t.replace("모페스쿨", "").replace("|", " ").strip()
            break

    unit = {
        "id": unit_id,
        "field": FIELD,
        "field_label_ko": FIELD_LABEL_KO,
        "stage": stage,
        "number": 101 if set_id == "A" else 102,
        "kind": "exam",
        "title": title,
        "story_paragraphs": [],
        "explain_paragraphs": [],
        "questions": items,
        "intro_placement": placement_for(stage),
        "philosophers": [],
        "front_hint": [],
        "after_story_philosophers": [],
        "after_question_philosophers": [],
        "connect": [],
        "writings": [],
        "glossary": {},
        "source_file": problem.name,
        "answer_file": answer.name,
        "passages": [{"title": p["title"], "paragraphs": p["paragraphs"]} for p in passages],
    }
    return unit, warnings


def stage_dir(stage: int) -> Path:
    return ROOT / f"{stage}단계"


def list_unit_files(stage: int) -> list[Path]:
    d = stage_dir(stage)
    files = [p for p in d.glob("*.docx") if "통합평가" not in p.name]
    files.sort()
    return files


def exam_files(stage: int, set_id: str) -> tuple[Path, Path]:
    d = stage_dir(stage)
    prefix = "초급" if stage <= 6 else "중등"
    # 중등7단계_통합평가_A_문제지.docx
    stem = f"{prefix}{stage}단계_통합평가_{set_id}_"
    problem = d / f"{stem}문제지.docx"
    answer = d / f"{stem}정답해설.docx"
    return problem, answer


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    all_units: list[dict] = []
    warnings: list[str] = []
    catalog = {"field": FIELD, "field_label_ko": FIELD_LABEL_KO, "corner_label_ko": CORNER_LABEL_KO, "stages": [], "unit_count": 0, "exam_count": 0, "question_count": 0}

    for stage in range(1, 8):
        stage_units: list[dict] = []
        files = list_unit_files(stage)
        if len(files) != 12:
            warnings.append(f"{stage}단계 단원 파일 {len(files)}개 (기대 12)")
        for i, path in enumerate(files, start=1):
            unit, w = parse_unit(path, stage, i)
            warnings.extend(w)
            stage_units.append(unit)
            all_units.append(unit)
        for set_id in ("A", "B"):
            problem, answer = exam_files(stage, set_id)
            if not problem.exists() or not answer.exists():
                warnings.append(f"{stage}단계 평가 {set_id} 파일 없음: {problem} / {answer}")
                continue
            unit, w = parse_exam(problem, answer, stage, set_id)
            warnings.extend(w)
            stage_units.append(unit)
            all_units.append(unit)
        qn = sum(len(u["questions"]) for u in stage_units)
        catalog["stages"].append(
            {
                "stage": stage,
                "units": [u["id"] for u in stage_units if u["kind"] == "unit"],
                "exams": [u["id"] for u in stage_units if u["kind"] == "exam"],
                "questions": qn,
            }
        )
        (OUT / f"stage{stage}").mkdir(exist_ok=True)
        for u in stage_units:
            (OUT / f"stage{stage}" / f"{u['id']}.json").write_text(
                json.dumps(u, ensure_ascii=False, indent=2), encoding="utf-8"
            )

    catalog["unit_count"] = sum(1 for u in all_units if u["kind"] == "unit")
    catalog["exam_count"] = sum(1 for u in all_units if u["kind"] == "exam")
    catalog["question_count"] = sum(len(u["questions"]) for u in all_units)
    catalog["warnings"] = warnings
    (OUT / "catalog.json").write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    (OUT / "warnings.txt").write_text("\n".join(warnings) + ("\n" if warnings else ""), encoding="utf-8")

    expected_units = 84
    expected_exams = 14
    expected_q = 12 * sum(EXPECTED_Q.values()) + 14 * EVAL_Q
    print(f"units={catalog['unit_count']} exams={catalog['exam_count']} questions={catalog['question_count']}")
    print(f"expected units={expected_units} exams={expected_exams} questions={expected_q}")
    print(f"warnings={len(warnings)}")
    for w in warnings[:80]:
        print(" !", w)
    if len(warnings) > 80:
        print(f" ... {len(warnings) - 80} more")
    ok = (
        catalog["unit_count"] == expected_units
        and catalog["exam_count"] == expected_exams
        and catalog["question_count"] == expected_q
        and not any("정답 없음" in w or "문항 수" in w or "정답 인덱스" in w or "보기 오류" in w for w in warnings)
    )
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
