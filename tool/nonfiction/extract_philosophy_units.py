#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extract 서양철학 계보 Word units into structured JSON for the app.

Read-only with respect to the manuscripts. Mirrors the social-studies
audit extractor: the screen will later read Dart (or generated Dart from
this JSON). Word/PDF stay optional downloadable manuscripts.

Source: /workspace/docs_staging/nonfiction/철학계보/서양철학/01_고대~04_현대
Output: /workspace/nonfiction_app/data/
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

from docx import Document
from docx.table import Table
from docx.text.paragraph import Paragraph

import os

# 환경변수로 원고·출력 위치를 바꿀 수 있다(PC Word에서 다시 만들 때).
ROOT = Path(os.environ.get("NF_WORD_ROOT", "/workspace/docs_staging/nonfiction/철학계보/서양철학"))
OUT = Path(os.environ.get("NF_DATA_OUT", "/workspace/nonfiction_app/data"))

ERA_META = {
    "01_고대": {"era": "ancient", "era_ko": "고대", "prefix": "PH-AN"},
    "02_중세": {"era": "medieval", "era_ko": "중세", "prefix": "PH-ME"},
    "03_근대": {"era": "modern", "era_ko": "근대", "prefix": "PH-MO"},
    "04_현대": {"era": "contemporary", "era_ko": "현대", "prefix": "PH-CO"},
    "05_총괄": {"era": "overview", "era_ko": "총괄", "prefix": "PH-OV"},
}

# 사용자/원고 정답표 (확인 / 비문학). 총괄-2·3은 전 문항이 지문형이라 passage에만 둔다.
OVERVIEW_EXPECTED = {
    "PH-OV-01": {"check": "③①⑤②④①③②⑤④", "passage": "④②①⑤③②⑤①"},
    "PH-OV-02": {"check": "", "passage": "③⑤①④②④①②⑤③"},
    "PH-OV-03": {"check": "", "passage": "②④①⑤③④①③⑤②"},
}

CIRCLE = "①②③④⑤"
CIRCLE_TO_INDEX = {ch: i for i, ch in enumerate(CIRCLE)}
Q_START = re.compile(r"^(?:문제|비교|실전)\s*(\d+)\s*\.\s*(.*)$")
Q_HEADING = re.compile(r"^(?:문제|비교|실전)\s*(\d+)\s*[.]?\s*(.*)$")
Q_START_NUM = re.compile(r"^(\d+)\.\s+(.*)$")
CHOICE = re.compile(r"^([①②③④⑤])\s+(.*)$")
ANSWER_H = re.compile(r"^문제\s*(\d+)\s+정답:\s*([①②③④⑤1-5])\s*$")
ANSWER_FLEX = re.compile(
    r"^(?:(확인|실전)\s+|문제\s*)?(\d+)\.?\s*"
    r"(?:정답[:\s]*)?([①②③④⑤1-5])\s*(?:[|—–-]\s*)?(.*)$"
)
ANSWER_OV = re.compile(r"^(\d+)번\s+정답\s+([①②③④⑤1-5])\s*(.*)$")
PASSAGE_RANGE = re.compile(r"^\[(\d+)~(\d+)\]")
BOGI_MARK = re.compile(r"^〈\s*보\s*기\s*〉$")
LINEAGE = re.compile(
    r"줄기:\s*(.*?)\s*·\s*앞(?: 사람)?:\s*(.*?)\s*·\s*(?:다음(?: 사람)?:\s*)?(.*)$"
)
TERM_SPLIT = re.compile(r"^(.*?)\s{2,}(.*)$")


# ── 보기별 해설과 번호 자리표 ──────────────────────────────
# 해설 속 ①~⑤는 화면에서 섞인 번호로 바뀌어야 하므로 자리표로 바꾼다.
#   ④는 → {④|는},  ①③은 → {①③|은},  ①의 → {①}의
PARTICLES = ("으로", "은", "는", "이", "가", "을", "를", "과", "와", "로")
CIRCLE_RUN = re.compile(r"[①②③④⑤]+")
PARTICLE_END = re.compile(r"^(?:[\s.,·:;!?)\]」』’”~]|$)")
WRONG_SEG = re.compile(r"(?:^|(?<=\s))([①②③④⑤])\s+")


def to_placeholders(text: str) -> str:
    if not text:
        return text
    out: list[str] = []
    pos = 0
    for m in CIRCLE_RUN.finditer(text):
        if m.start() < pos:
            continue
        out.append(text[pos:m.start()])
        rest = text[m.end():]
        particle = ""
        for cand in PARTICLES:
            if rest.startswith(cand) and PARTICLE_END.match(rest[len(cand):]):
                particle = cand
                break
        out.append("{" + m.group() + ("|" + particle if particle else "") + "}")
        pos = m.end() + len(particle)
    out.append(text[pos:])
    return "".join(out)


def split_wrong_explanation(text: str) -> dict[int, str]:
    """'① … ② …' 형태의 오답 풀이를 보기 번호별로 나눈다."""
    parts: dict[int, str] = {}
    marks = list(WRONG_SEG.finditer(text or ""))
    for i, m in enumerate(marks):
        end = marks[i + 1].start() if i + 1 < len(marks) else len(text)
        idx = CIRCLE_TO_INDEX[m.group(1)]
        body = text[m.end():end].strip()
        if idx in parts:
            parts[idx] = (parts[idx] + " " + body).strip()
        else:
            parts[idx] = body
    return parts


def finish_choice_explanations(q: dict, label: str, warnings: list[str], overview: bool) -> None:
    """보기별 해설을 5칸 목록으로 만들고 자리표·경고를 붙인다."""
    n = len(q.get("choices") or [])
    ans = q.get("answer_index")
    raw: dict[int, str] = dict(q.pop("_choice_expl", {}) or {})
    if overview:
        for idx, body in split_wrong_explanation(q.get("wrong_explanation") or "").items():
            raw.setdefault(idx, body)
        if ans is not None and ans not in raw and q.get("explanation"):
            raw[ans] = q["explanation"]
    for idx in list(raw):
        if idx >= n:
            warnings.append(f"{label} Q{q['no']} 없는 보기 {CIRCLE[idx]}의 해설")
            raw.pop(idx)
    wrong_idx = [i for i in range(n) if i != ans]
    have = [i for i in wrong_idx if raw.get(i, "").strip()]
    if have and len(have) != len(wrong_idx):
        missing = "".join(CIRCLE[i] for i in wrong_idx if i not in have)
        warnings.append(f"{label} Q{q['no']} 보기별 해설 일부만 있음(빠짐: {missing})")
    q["choice_explanations"] = [to_placeholders(raw.get(i, "")) for i in range(n)] if raw else []
    for key in ("explanation", "wrong_explanation"):
        q[key] = to_placeholders(q.get(key) or "")
    texts = [q.get("explanation") or "", q.get("wrong_explanation") or ""] + q["choice_explanations"]
    for t in texts:
        for m in re.finditer(r"\{([①②③④⑤]+)", t):
            for ch in m.group(1):
                if CIRCLE_TO_INDEX[ch] >= n:
                    warnings.append(f"{label} Q{q['no']} 해설이 없는 보기 {ch}를 가리킴")
    if re.search(r"[①②③④⑤]", q.get("보기") or ""):
        warnings.append(f"{label} Q{q['no']} 〈보기〉 안에 ①~⑤가 있음")
    if re.search(r"[①②③④⑤]", q.get("prompt") or ""):
        warnings.append(f"{label} Q{q['no']} 발문 안에 ①~⑤가 있음")


def clean(text: str) -> str:
    text = text.replace("\u00a0", " ").replace("\u200b", "")
    # Keep double spaces (개념어 항목 구분) and newlines (지문 문단).
    text = re.sub(r"[ \t]*\n[ \t]*", "\n", text)
    text = re.sub(r"[ \t]+", lambda m: "  " if len(m.group()) >= 2 else " ", text)
    return text.strip()


def table_rows(table: Table) -> list[list[str]]:
    return [[clean(cell.text) for cell in row.cells] for row in table.rows]


def para_text(block: Paragraph) -> tuple[str, str]:
    style = block.style.name if block.style else ""
    if style == "Bigtitle":
        style = "Title"
    elif style == "SectionH":
        style = "Heading 1"
    return style, clean(block.text)


def iter_blocks(doc: Document):
    for block in doc.iter_inner_content():
        if isinstance(block, Paragraph):
            style, text = para_text(block)
            yield ("para", style, text, None)
        elif isinstance(block, Table):
            yield ("table", "", "", table_rows(block))


def section_key(heading: str) -> str:
    t = heading
    if t.startswith("①"):
        return "start"
    if t.startswith("②") and "핵심" in t:
        return "one_line"
    if t.startswith("②") and "흐름" in t:
        return "flow"
    if t.startswith("③") and "설명" in t:
        return "explain"
    if t.startswith("③") and "차이" in t:
        return "difference"
    if t.startswith("④") and "예시" in t:
        return "examples"
    if t.startswith("④") and "헷갈리" in t:
        return "confused"
    if t.startswith("⑤") and "다른가" in t:
        return "compare"
    if t.startswith("⑤") and "개념어" in t:
        return "glossary"
    if t.startswith("⑤"):
        return "compare"
    if t.startswith("⑥") and "개념어" in t:
        return "glossary"
    if t.startswith("⑥") and "확인" in t:
        return "check"
    if t.startswith("⑦") and "확인" in t:
        return "check"
    if "비문학 실전" in t:
        return "passage"
    if "정답과 해설" in t:
        return "answers"
    if t.startswith("①"):
        return "start"
    return "other"


def parse_lineage(text: str) -> dict[str, str] | None:
    m = LINEAGE.search(text)
    if not m:
        return None
    return {
        "stem": m.group(1).strip(),
        "previous": m.group(2).strip(),
        "next": m.group(3).strip(),
    }


def parse_glossary_lines(texts: list[str]) -> list[dict[str, str]]:
    items = []
    for line in texts:
        m = TERM_SPLIT.match(line)
        if m:
            items.append({"term": m.group(1).strip(), "explanation": m.group(2).strip()})
        elif line:
            items.append({"term": line, "explanation": "", "warning": "unsplit"})
    return items


def glossary_from_table(rows: list[list[str]]) -> list[dict[str, str]]:
    if not rows:
        return []
    header = rows[0]
    items = []
    for row in rows[1:]:
        if len(row) >= 3 and header and "누구" in "".join(header):
            items.append(
                {
                    "term": row[0],
                    "who": row[1],
                    "explanation": row[2],
                }
            )
        elif len(row) >= 2:
            items.append({"term": row[0], "explanation": " / ".join(c for c in row[1:] if c)})
    return items


def parse_questions(
    blocks: list[tuple],
    *,
    leading_text_is_passage: bool = False,
) -> tuple[list[dict], list[str], list[str]]:
    """Return (questions, shared_passage_paras, warnings)."""
    questions: list[dict] = []
    shared_passage: list[str] = []
    warnings: list[str] = []
    pending_passage: list[str] | None = None
    pending_보기: str | None = None
    want_passage = False
    want_보기 = False
    current: dict | None = None

    def flush():
        nonlocal current, pending_passage, pending_보기
        if current is None:
            return
        if pending_passage:
            current["passage"] = pending_passage
            pending_passage = None
        if pending_보기:
            current["보기"] = pending_보기
            pending_보기 = None
        questions.append(current)
        current = None

    for kind, style, text, rows in blocks:
        if kind == "para" and style.startswith("Heading"):
            m_h = Q_HEADING.match(text)
            if m_h:
                flush()
                current = {
                    "no": int(m_h.group(1)),
                    "prompt": m_h.group(2).strip(),
                    "choices": [],
                }
                want_보기 = False
            continue
        if kind == "para" and not text:
            continue
        if kind == "para":
            if text.startswith("【지문】") or text.startswith("[지문]"):
                inline = re.sub(r"^(?:【지문】|\[지문\])\s*", "", text).strip()
                if inline:
                    if current is None and not questions:
                        shared_passage.append(inline)
                    else:
                        pending_passage = (pending_passage or []) + [inline]
                else:
                    want_passage = True
                continue
            if text in {"【지문】", "[지문]"}:
                want_passage = True
                continue
            if text in {"〈보기〉", "<보기>", "〈보기〉"} or text == "〈보기〉":
                want_보기 = True
                continue
            m_q = Q_START.match(text)
            if not m_q:
                m_q = Q_START_NUM.match(text)
            if m_q:
                flush()
                current = {
                    "no": int(m_q.group(1)),
                    "prompt": m_q.group(2).strip(),
                    "choices": [],
                }
                want_보기 = False
                # passage after 문제 N and 【지문】 is attached at flush
                continue
            m_c = CHOICE.match(text)
            if m_c and current is not None:
                current["choices"].append(m_c.group(2).strip())
                continue
            if want_보기:
                if current is not None:
                    current["보기"] = text
                else:
                    pending_보기 = text
                want_보기 = False
                continue
            if want_passage:
                if current is None and not questions:
                    shared_passage.append(text)
                else:
                    pending_passage = (pending_passage or []) + [text]
                want_passage = False
                continue
            # muted intros
            if current is None and (
                text.startswith("각 문제의 정답")
                or text.startswith("다음 글을 읽고")
                or text.startswith("다음 지문을 읽고")
                or text.startswith("두 사람 이상을 함께 묻는")
                or text.startswith("정답과 해설")
            ):
                continue
            if current is None and not questions and leading_text_is_passage:
                shared_passage.append(text)
                continue
            if current is not None and not current["choices"]:
                current["prompt"] = (
                    (current["prompt"] + " " + text).strip()
                    if current["prompt"]
                    else text
                )
                continue
            warnings.append(f"loose paragraph in questions: {text[:40]}")
        elif kind == "table":
            cells = [
                cell
                for row in (rows or [])
                for cell in row
                if cell.strip()
            ]
            if cells and cells[0] in {"【보기】", "〈보기〉", "<보기>"}:
                bogi_text = "\n".join(cells[1:]).strip()
                if current is not None:
                    current["보기"] = bogi_text
                else:
                    pending_보기 = bogi_text
                want_보기 = False
                continue
            table_is_passage = bool(cells and cells[0] in {"【지문】", "[지문]"})
            if table_is_passage:
                cells = cells[1:]
            if table_is_passage or want_passage or (not questions and current is None):
                # 1x1 passage box, or attach if marked
                cell_text = "\n".join(
                    cells
                )
                paras = [p.strip() for p in re.split(r"\n+", cell_text) if p.strip()]
                if not paras and cell_text:
                    paras = [cell_text]
                if current is None and not questions:
                    shared_passage.extend(paras)
                else:
                    pending_passage = (pending_passage or []) + paras
                want_passage = False
            else:
                warnings.append("unexpected table inside question section")
    flush()
    return questions, shared_passage, warnings


def parse_answers(blocks: list[tuple]) -> dict[str, dict[int, dict]]:
    """{'check': {no: {answer, explanation}}, 'passage': {...}}"""
    bucket = "check"
    out: dict[str, dict[int, dict]] = {"check": {}, "passage": {}}
    current_no = None
    last_generic_no = 0
    for kind, style, text, rows in blocks:
        if kind != "para" or not text:
            continue
        if style.startswith("Heading") and "비문학" in text:
            bucket = "passage"
            current_no = None
            continue
        if style.startswith("Heading") and "확인" in text:
            bucket = "check"
            current_no = None
            continue
        m_flex = ANSWER_FLEX.match(text)
        if m_flex:
            label = m_flex.group(1)
            no = int(m_flex.group(2))
            stored_no = no
            raw = m_flex.group(3)
            if label == "확인":
                bucket = "check"
            elif label == "실전":
                bucket = "passage"
            elif label is None and no > 5 and out["check"]:
                bucket = "passage"
                stored_no = no - 5
            elif no <= last_generic_no and out["check"]:
                bucket = "passage"
            if label is None:
                last_generic_no = no
            idx = CIRCLE_TO_INDEX.get(raw)
            if idx is None and raw.isdigit():
                idx = int(raw) - 1
            out[bucket][stored_no] = {
                "answer_label": CIRCLE[idx] if idx is not None else raw,
                "answer_index": idx,
                "explanation": m_flex.group(4).strip(),
            }
            current_no = stored_no
            continue
        m = ANSWER_H.match(text)
        if m:
            no = int(m.group(1))
            raw = m.group(2)
            idx = CIRCLE_TO_INDEX.get(raw)
            if idx is None and raw.isdigit():
                idx = int(raw) - 1
            out[bucket][no] = {"answer_label": CIRCLE[idx] if idx is not None else raw, "answer_index": idx, "explanation": ""}
            current_no = no
            continue
        m_c = CHOICE.match(text)
        if m_c and current_no is not None and current_no in out[bucket]:
            entry = out[bucket][current_no]
            idx = CIRCLE_TO_INDEX[m_c.group(1)]
            per = entry.setdefault("choice_expl", {})
            per[idx] = (per.get(idx, "") + " " + m_c.group(2).strip()).strip()
            continue
        if current_no is not None and current_no in out[bucket]:
            prev = out[bucket][current_no]["explanation"]
            out[bucket][current_no]["explanation"] = (prev + " " + text).strip() if prev else text
    return out


def attach_answers(questions: list[dict], answers: dict[int, dict], label: str, warnings: list[str]) -> None:
    for q in questions:
        ans = answers.get(q["no"])
        if not ans:
            warnings.append(f"{label} Q{q['no']} missing answer")
            q["answer_index"] = None
            q["answer_label"] = None
            q["explanation"] = ""
            continue
        q["answer_index"] = ans["answer_index"]
        q["answer_label"] = ans["answer_label"]
        q["explanation"] = ans["explanation"]
        q["_choice_expl"] = dict(ans.get("choice_expl") or {})
        finish_choice_explanations(q, label, warnings, overview=False)
        if ans["answer_index"] is None or not (0 <= ans["answer_index"] < len(q.get("choices") or [])):
            warnings.append(f"{label} Q{q['no']} answer index out of range")
        if not q["explanation"]:
            warnings.append(f"{label} Q{q['no']} empty explanation")


def option_issues(questions: list[dict], label: str, lo: int, hi: int, spread: int) -> list[str]:
    errors = []
    for q in questions:
        choices = q.get("choices") or []
        if len(choices) != 5:
            errors.append(f"{label} Q{q['no']} has {len(choices)} choices (need 5)")
            continue
        lens = [len(c) for c in choices]
        if min(lens) < lo or max(lens) > hi:
            errors.append(f"{label} Q{q['no']} length range {lens} (allowed {lo}-{hi})")
        if max(lens) - min(lens) > spread:
            errors.append(f"{label} Q{q['no']} spread {max(lens)-min(lens)} {lens}")
        ans = q.get("answer_index")
        if ans is not None and 0 <= ans < 5:
            mx = max(lens)
            if lens[ans] == mx and lens.count(mx) == 1:
                errors.append(f"{label} Q{q['no']} correct option uniquely longest {lens} ans={ans+1}")
    return errors



def cell_paragraphs(rows: list[list[str]]) -> list[str]:
    if not rows or not rows[0]:
        return []
    return [p.strip() for p in re.split(r"\n+", rows[0][0]) if p.strip()]


def split_ga_na(paras: list[str]) -> list[dict]:
    parts: list[dict] = []
    tag = ""
    buf: list[str] = []

    def flush():
        if tag or buf:
            parts.append({"tag": tag, "paragraphs": list(buf)})

    for para in paras:
        compact = re.sub(r"\s+", "", para)
        if compact in {"(가)", "(나)"} or para.strip() in {"(가)", "(나)"}:
            flush()
            tag = para.strip() if para.strip() in {"(가)", "(나)"} else compact
            # normalize tag
            if "가" in tag and "나" not in tag:
                tag = "(가)"
            elif "나" in tag:
                tag = "(나)"
            buf = []
            continue
        buf.append(para)
    flush()
    if not parts:
        parts = [{"tag": "", "paragraphs": paras}]
    return parts


def labels_of(questions: list[dict]) -> str:
    return "".join(q.get("answer_label") or "?" for q in questions)


def parse_overview_questions(blocks: list[tuple]) -> tuple[list[dict], list[dict], list[str]]:
    """Return (questions, passage_groups, warnings)."""
    questions: list[dict] = []
    groups: list[dict] = []
    warnings: list[str] = []
    current: dict | None = None
    pending_보기: str | None = None
    want_보기 = False
    보기_buf: list[str] = []
    group_intro = ""
    group_range: tuple[int, int] | None = None
    group_parts: list[dict] | None = None
    group_seq = 0

    def flush_q():
        nonlocal current, pending_보기, 보기_buf, want_보기
        if current is None:
            return
        if 보기_buf:
            current["보기"] = "\n".join(보기_buf)
            보기_buf = []
        elif pending_보기:
            current["보기"] = pending_보기
            pending_보기 = None
        want_보기 = False
        questions.append(current)
        current = None

    def close_group():
        nonlocal group_intro, group_range, group_parts, group_seq
        if not group_parts:
            group_intro = ""
            group_range = None
            group_parts = None
            return
        group_seq += 1
        start, end = group_range or (0, 0)
        groups.append(
            {
                "id": f"g{group_seq}",
                "intro": group_intro,
                "question_nos": list(range(start, end + 1)) if start else [],
                "parts": group_parts or [],
            }
        )
        group_intro = ""
        group_range = None
        group_parts = None

    for kind, style, text, rows in blocks:
        if kind == "para" and style.startswith("Heading"):
            continue
        if kind == "para" and not text:
            continue
        if kind == "para":
            m_range = PASSAGE_RANGE.match(text)
            if m_range:
                flush_q()
                close_group()
                group_range = (int(m_range.group(1)), int(m_range.group(2)))
                group_intro = text
                continue
            if BOGI_MARK.match(text) or text.startswith("〈보"):
                want_보기 = True
                보기_buf = []
                continue
            m_q = Q_START_NUM.match(text)
            if m_q:
                flush_q()
                prompt = m_q.group(2).strip()
                points = 3 if "[3점]" in prompt else 2
                prompt = re.sub(r"\s*\[3점\]\s*", " ", prompt).strip()
                current = {
                    "no": int(m_q.group(1)),
                    "prompt": prompt,
                    "choices": [],
                    "points": points,
                }
                want_보기 = False
                continue
            m_c = CHOICE.match(text)
            if m_c and current is not None and not want_보기:
                current["choices"].append(m_c.group(2).strip())
                continue
            if want_보기:
                if current is not None and current["choices"]:
                    # 보기가 보기 선택지보다 앞에 와야 하는데, 이미 선택지가 있으면 본문
                    current["choices"].append(text) if False else None
                보기_buf.append(text)
                # keep collecting until a choice or new question starts; choices after 보기 belong to question
                # If this line is a choice, it's not 보기 body.
                if m_c and current is not None:
                    보기_buf.pop()
                    want_보기 = False
                    if 보기_buf:
                        current["보기"] = "\n".join(보기_buf)
                        보기_buf = []
                    current["choices"].append(m_c.group(2).strip())
                continue
            if current is not None and not current["choices"]:
                current["prompt"] = (current["prompt"] + " " + text).strip()
                continue
            warnings.append(f"loose overview paragraph: {text[:40]}")
        elif kind == "table":
            paras = cell_paragraphs(rows)
            if group_range is not None and group_parts is None:
                group_parts = split_ga_na(paras)
            elif current is not None:
                current.setdefault("passage", [])
                current["passage"].extend(paras)
            else:
                warnings.append("unexpected table in overview questions")
    flush_q()
    close_group()
    # attach group ids to questions
    by_no = {q["no"]: q for q in questions}
    for g in groups:
        for no in g["question_nos"]:
            if no in by_no:
                by_no[no]["passage_group_id"] = g["id"]
    return questions, groups, warnings


def parse_overview_answers(blocks: list[tuple]) -> dict[int, dict]:
    out: dict[int, dict] = {}
    current = None
    for kind, style, text, rows in blocks:
        if kind != "para" or not text:
            continue
        m = ANSWER_OV.match(text)
        if m:
            no = int(m.group(1))
            raw = m.group(2)
            idx = CIRCLE_TO_INDEX.get(raw)
            if idx is None and raw.isdigit():
                idx = int(raw) - 1
            title = m.group(3).strip()
            out[no] = {
                "answer_label": CIRCLE[idx] if idx is not None else raw,
                "answer_index": idx,
                "explanation": "",
                "wrong_explanation": "",
                "review_units": [],
                "answer_title": title,
            }
            current = no
            continue
        if current is None or current not in out:
            continue
        m_c = CHOICE.match(text)
        if m_c:
            per = out[current].setdefault("choice_expl", {})
            idx = CIRCLE_TO_INDEX[m_c.group(1)]
            per[idx] = (per.get(idx, "") + " " + m_c.group(2).strip()).strip()
            continue
        if text.startswith("정답 근거"):
            body = text[len("정답 근거"):].strip()
            out[current]["explanation"] = body
        elif text.startswith("오답 풀이"):
            body = text[len("오답 풀이"):].strip()
            out[current]["wrong_explanation"] = body
        elif text.startswith("다시 볼 단원"):
            body = text[len("다시 볼 단원"):].strip()
            out[current]["review_units"] = [x.strip() for x in re.split(r"[,，·/]| 그리고 ", body) if x.strip()]
            # Prefer comma/顿号 split; also "、"
            parts = re.split(r"\s*,\s*", body)
            out[current]["review_units"] = [p.strip() for p in parts if p.strip()]
        else:
            # continuation
            if out[current]["wrong_explanation"]:
                out[current]["wrong_explanation"] += " " + text
            elif out[current]["explanation"]:
                out[current]["explanation"] += " " + text
    return out


def parse_overview_unit(path: Path, doc, blocks, title: str, meta: dict) -> dict:
    warnings: list[str] = []
    m_num = re.search(r"-(\d+)_", path.name)
    number = int(m_num.group(1)) if m_num else 0
    unit_id = f"{meta['prefix']}-{number:02d}"
    subtitle = ""
    short_title = title
    if ":" in title:
        left, right = title.split(":", 1)
        short_title = left.strip()
        subtitle = right.strip()

    preamble: list[str] = []
    q_blocks: list = []
    a_blocks: list = []
    current = "preamble"
    for b in blocks:
        kind, style, text, rows = b
        if kind == "para" and style == "Title":
            continue
        if kind == "para" and style.startswith("Heading") and style.endswith("1") and text:
            if text.startswith("정답"):
                current = "answers"
            else:
                current = "questions"
            continue
        if current == "preamble":
            starts_q = False
            if kind == "para" and text:
                starts_q = bool(PASSAGE_RANGE.match(text) or Q_START_NUM.match(text))
            if kind == "table":
                starts_q = True
            if starts_q:
                current = "questions"
                q_blocks.append(b)
            elif kind == "para" and text:
                preamble.append(text)
        elif current == "questions":
            q_blocks.append(b)
        else:
            a_blocks.append(b)

    questions, groups, w = parse_overview_questions(q_blocks)
    warnings.extend(w)
    answers = parse_overview_answers(a_blocks)
    for q in questions:
        ans = answers.get(q["no"])
        if not ans:
            warnings.append(f"총괄 Q{q['no']} missing answer")
            q["answer_index"] = None
            q["answer_label"] = None
            q["explanation"] = ""
            q["wrong_explanation"] = ""
            q["review_units"] = []
            continue
        q["answer_index"] = ans["answer_index"]
        q["answer_label"] = ans["answer_label"]
        q["explanation"] = ans["explanation"]
        q["wrong_explanation"] = ans.get("wrong_explanation", "")
        q["review_units"] = ans.get("review_units", [])
        q["answer_title"] = ans.get("answer_title", "")
        q["_choice_expl"] = dict(ans.get("choice_expl") or {})
        finish_choice_explanations(q, "총괄", warnings, overview=True)
        if not q["explanation"]:
            warnings.append(f"총괄 Q{q['no']} empty explanation")
        if len(q.get("choices") or []) != 5:
            warnings.append(f"총괄 Q{q['no']} has {len(q.get('choices') or [])} choices")

    # Split 총괄-1: 1-10 check (no group), 11-18 passage. Others: all passage.
    if unit_id == "PH-OV-01":
        check_qs = [q for q in questions if q["no"] <= 10]
        passage_qs = [q for q in questions if q["no"] > 10]
    else:
        check_qs = []
        passage_qs = questions

    expected = OVERVIEW_EXPECTED.get(unit_id, {})
    got_check = labels_of(check_qs)
    got_pass = labels_of(passage_qs)
    if expected.get("check", "") != got_check:
        warnings.append(f"정답표 확인 불일치 got={got_check} expected={expected.get('check')}")
    if expected.get("passage", "") != got_pass:
        warnings.append(f"정답표 비문학 불일치 got={got_pass} expected={expected.get('passage')}")

    expected_n = { "PH-OV-01": 18, "PH-OV-02": 10, "PH-OV-03": 10 }.get(unit_id, len(questions))
    if len(questions) != expected_n:
        warnings.append(f"문항 수 {len(questions)} expected {expected_n}")

    start = ""
    meta_range = ""
    for line in preamble:
        if line.startswith("범위:"):
            meta_range = line
        elif not start:
            start = line
        else:
            start = start + "\n" + line

    return {
        "id": unit_id,
        "era": meta["era"],
        "era_ko": meta["era_ko"],
        "number": number,
        "kind": "overview",
        "source_file": path.name,
        "source_path": str(path),
        "title": short_title,
        "subtitle": subtitle,
        "full_title": title,
        "lineage": None,
        "start": start,
        "overview_meta": meta_range,
        "one_line": "",
        "explain": [],
        "examples": [],
        "compare": None,
        "glossary": [],
        "check_questions": check_qs,
        "passage": [],
        "passage_questions": passage_qs,
        "passage_groups": groups,
        "flow": None,
        "difference_table": None,
        "confused_pairs": [],
        "warnings": warnings,
        "counts": {
            "check": len(check_qs),
            "passage_questions": len(passage_qs),
            "glossary": 0,
            "expected_check": len(check_qs),
            "expected_passage": len(passage_qs),
        },
        "answer_key": {"check": got_check, "passage": got_pass},
    }


def parse_unit(
    path: Path,
    era_dir: str,
    *,
    force_kind: str | None = None,
) -> dict:
    meta = ERA_META[era_dir]
    doc = Document(path)
    blocks = list(iter_blocks(doc))
    warnings: list[str] = []

    title = ""
    lineage = None
    sections: dict[str, list] = {}
    current = "preamble"
    for b in blocks:
        kind, style, text, rows = b
        if kind == "para" and style == "Title" and text:
            title = text
            continue
        if (
            kind == "para"
            and style.startswith("Heading")
            and (
                style.endswith("1")
                or (text and text[0] in "①②③④⑤⑥⑦⑧⑨⑩⑪")
                or "정답과 해설" in text
            )
            and text
        ):
            if section_key(current) == "answers" and text in {
                "확인 문제",
                "통합 비교",
                "비문학 실전",
            }:
                sections.setdefault(current, []).append(
                    (kind, "Heading 2", text, rows)
                )
                continue
            current = text
            sections.setdefault(current, [])
            continue
        if current == "preamble":
            if kind == "para" and text and lineage is None:
                lineage = parse_lineage(text)
                if lineage is None and text:
                    warnings.append(f"unparsed preamble: {text[:60]}")
            continue
        sections.setdefault(current, []).append(b)

    if era_dir == "05_총괄" or "총괄" in path.name or title.startswith("총괄"):
        return parse_overview_unit(path, doc, blocks, title, meta)
    kind = force_kind or (
        "summary" if "총정리" in path.name or "총정리" in title else "philosopher"
    )
    # number from filename
    m_num = re.search(r"-(\d+)_", path.name)
    number = int(m_num.group(1)) if m_num else 0
    unit_id = f"{meta['prefix']}-{number:02d}"

    # split title: "고대-1 탈레스: 세상의 근본은 물이다"
    subtitle = ""
    short_title = title
    if ":" in title:
        left, right = title.split(":", 1)
        short_title = left.strip()
        subtitle = right.strip()

    def texts_of(key_pred) -> tuple[str, list]:
        for heading, bl in sections.items():
            if key_pred(heading):
                return heading, bl
        return "", []

    def paras(bl: list) -> list[str]:
        return [t for k, s, t, r in bl if k == "para" and t and not s.startswith("Heading")]

    def first_table(bl: list) -> list[list[str]] | None:
        for k, s, t, r in bl:
            if k == "table":
                return r
        return None

    def note_after_table(bl: list) -> str:
        seen = False
        notes = []
        for k, s, t, r in bl:
            if k == "table":
                seen = True
                continue
            if seen and k == "para" and t and not s.startswith("Heading"):
                notes.append(t)
        return "\n".join(notes)

    start_h, start_b = texts_of(lambda h: section_key(h) == "start")
    one_h, one_b = texts_of(lambda h: section_key(h) == "one_line")
    exp_h, exp_b = texts_of(lambda h: section_key(h) == "explain")
    ex_h, ex_b = texts_of(lambda h: section_key(h) == "examples")
    cmp_h, cmp_b = texts_of(lambda h: section_key(h) == "compare")
    gl_h, gl_b = texts_of(lambda h: section_key(h) == "glossary")
    ch_h, ch_b = texts_of(lambda h: section_key(h) == "check")
    passage_sections = [
        (heading, blocks)
        for heading, blocks in sections.items()
        if section_key(heading) == "passage"
    ]
    pa_h = passage_sections[0][0] if passage_sections else ""
    pa_b = [block for _, blocks in passage_sections for block in blocks]
    an_h, an_b = texts_of(lambda h: section_key(h) == "answers")
    fl_h, fl_b = texts_of(lambda h: section_key(h) == "flow")
    df_h, df_b = texts_of(lambda h: section_key(h) == "difference")
    cf_h, cf_b = texts_of(lambda h: section_key(h) == "confused")

    examples = []
    for line in paras(ex_b):
        examples.append(re.sub(r"^[•·]\s*", "", line).strip())

    glossary = []
    gl_table = first_table(gl_b)
    if gl_table and len(gl_table) > 2:
        glossary = glossary_from_table(gl_table)
    else:
        glossary = parse_glossary_lines(paras(gl_b))
        if any(g.get("warning") for g in glossary):
            warnings.append("glossary line could not be split")

    check_qs, check_shared, w1 = parse_questions(ch_b)
    passage_qs, passage_paras, w2 = parse_questions(
        pa_b,
        leading_text_is_passage=True,
    )
    warnings.extend(w1)
    warnings.extend(w2)
    if check_shared:
        warnings.append("unexpected shared passage in 확인 문제 section")
    answers = parse_answers(an_b)
    attach_answers(check_qs, answers.get("check", {}), "확인", warnings)
    attach_answers(passage_qs, answers.get("passage", {}), "비문학", warnings)

    # leftover answers
    used_c = {q["no"] for q in check_qs}
    used_p = {q["no"] for q in passage_qs}
    for no in answers.get("check", {}):
        if no not in used_c:
            warnings.append(f"확인 answer without question: {no}")
    for no in answers.get("passage", {}):
        if no not in used_p:
            warnings.append(f"비문학 answer without question: {no}")

    expected_check = 8 if kind == "summary" else (5 if meta["era"] == "ancient" else 6)
    expected_passage = 5 if kind == "summary" else 4
    if len(check_qs) != expected_check:
        warnings.append(f"확인 count {len(check_qs)} expected {expected_check}")
    if len(passage_qs) != expected_passage:
        warnings.append(f"비문학 count {len(passage_qs)} expected {expected_passage}")
    if kind != "summary" and not passage_paras:
        warnings.append("missing 비문학 지문")
    if kind == "summary" and not passage_paras:
        warnings.append("missing 복합 비문학 지문")

    warnings.extend(option_issues(check_qs, "확인", 15, 20, 2))
    warnings.extend(option_issues(passage_qs, "비문학", 15, 32, 2))

    unit = {
        "id": unit_id,
        "era": meta["era"],
        "era_ko": meta["era_ko"],
        "number": number,
        "kind": kind,
        "source_file": path.name,
        "source_path": str(path),
        "title": short_title,
        "subtitle": subtitle,
        "full_title": title,
        "lineage": lineage,
        "start": "\n".join(paras(start_b)),
        "one_line": "\n".join(paras(one_b)) if kind == "philosopher" else "",
        "explain": paras(exp_b) if kind == "philosopher" else [],
        "examples": examples if kind == "philosopher" else [],
        "compare": None,
        "glossary": glossary,
        "check_questions": check_qs,
        "passage": passage_paras,
        "passage_questions": passage_qs,
        "flow": None,
        "difference_table": None,
        "confused_pairs": [],
        "warnings": warnings,
        "counts": {
            "check": len(check_qs),
            "passage_questions": len(passage_qs),
            "glossary": len(glossary),
            "expected_check": expected_check,
            "expected_passage": expected_passage,
        },
    }

    if kind == "philosopher":
        tbl = first_table(cmp_b)
        unit["compare"] = {
            "heading": cmp_h,
            "headers": tbl[0] if tbl else [],
            "rows": tbl[1:] if tbl else [],
            "note": note_after_table(cmp_b),
        }
        if not tbl:
            warnings.append("missing compare table")
    else:
        fl = first_table(fl_b)
        unit["flow"] = {
            "heading": fl_h,
            "headers": fl[0] if fl else [],
            "rows": fl[1:] if fl else [],
            "note": note_after_table(fl_b),
        }
        df = first_table(df_b)
        unit["difference_table"] = {
            "heading": df_h,
            "headers": df[0] if df else [],
            "rows": df[1:] if df else [],
        }
        # confused pairs: H2 + table + note
        pairs = []
        current_title = None
        current_blocks: list = []

        def flush_pair():
            if current_title is None:
                return
            tblp = first_table(current_blocks)
            note = note_after_table(current_blocks)
            pairs.append(
                {
                    "title": current_title,
                    "headers": tblp[0] if tblp else [],
                    "rows": tblp[1:] if tblp else [],
                    "note": note,
                }
            )

        intro = []
        for b in cf_b:
            k, s, t, r = b
            if k == "para" and s.startswith("Heading") and s.endswith("2") and t:
                flush_pair()
                current_title = t
                current_blocks = []
                continue
            if current_title is None:
                if k == "para" and t:
                    intro.append(t)
            else:
                current_blocks.append(b)
        flush_pair()
        unit["confused_intro"] = "\n".join(intro)
        unit["confused_pairs"] = pairs
        unit["warnings"] = warnings

    return unit


def answer_spread(questions: list[dict]) -> dict[str, int]:
    c: Counter[str] = Counter()
    for q in questions:
        lab = q.get("answer_label") or "?"
        c[lab] += 1
    return dict(c)


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    units_dir = OUT / "units"
    units_dir.mkdir(parents=True, exist_ok=True)

    all_units: list[dict] = []
    report_lines = ["# 철학 계보 추출 보고", ""]
    total_check = 0
    total_passage_q = 0
    all_warnings = []

    for era_dir, meta in ERA_META.items():
        paths = sorted(
            p
            for p in (ROOT / era_dir).glob("*.docx")
            if ".bak_" not in p.name
        )
        report_lines.append(f"## {meta['era_ko']} ({len(paths)}단원)")
        report_lines.append("")
        for path in paths:
            unit = parse_unit(path, era_dir)
            all_units.append(unit)
            out = units_dir / f"{unit['id']}.json"
            # strip source_path absolute if we want portability? keep for audit
            out.write_text(json.dumps(unit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            total_check += unit["counts"]["check"]
            total_passage_q += unit["counts"]["passage_questions"]
            ch_spread = answer_spread(unit["check_questions"])
            pa_spread = answer_spread(unit["passage_questions"])
            flag = " ⚠" if unit["warnings"] else ""
            report_lines.append(
                f"- **{unit['id']}** {unit['full_title']} — "
                f"확인 {unit['counts']['check']}(기대 {unit['counts']['expected_check']}), "
                f"비문학 {unit['counts']['passage_questions']}(기대 {unit['counts']['expected_passage']}), "
                f"지문문단 {len(unit['passage'])}, 개념어 {unit['counts']['glossary']}, "
                f"확인정답 {ch_spread}, 비문학정답 {pa_spread}{flag}"
            )
            for w in unit["warnings"]:
                report_lines.append(f"  - {w}")
                all_warnings.append(f"{unit['id']}: {w}")
        report_lines.append("")

    catalog = {
        "subject": "비문학훈련소 · 철학 계보 · 서양철학",
        "eras": [
            {
                "id": meta["era"],
                "id_ko": meta["era_ko"],
                "prefix": meta["prefix"],
                "backdrop": f"assets/image/nonfiction/phil_tree_{meta['era']}.webp",
                "units": [
                    {
                        "id": u["id"],
                        "title": u["title"],
                        "subtitle": u["subtitle"],
                        "kind": u["kind"],
                        "number": u["number"],
                        "check_count": u["counts"]["check"],
                        "passage_question_count": u["counts"]["passage_questions"],
                    }
                    for u in all_units
                    if u["era"] == meta["era"]
                ],
            }
            for meta in ERA_META.values()
        ],
        "totals": {
            "units": len(all_units),
            "philosopher_units": sum(1 for u in all_units if u["kind"] == "philosopher"),
            "summary_units": sum(1 for u in all_units if u["kind"] == "summary"),
            "overview_units": sum(1 for u in all_units if u["kind"] == "overview"),
            "check_questions": total_check,
            "passage_questions": total_passage_q,
            "questions": total_check + total_passage_q,
            "warnings": len(all_warnings),
        },
        "notes": {
            "총괄": "총괄-1 개념확인 10+지문 8, 총괄-2 지문 10, 총괄-3 지문 10.",
            "고대_확인": "고대 철학자 단원 확인 문제는 5문항, 중세 이후는 6문항이다.",
        },
    }
    (OUT / "catalog.json").write_text(
        json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    report_lines += [
        "## 합계",
        "",
        f"- 단원 {catalog['totals']['units']} (철학자 {catalog['totals']['philosopher_units']} + 총정리 {catalog['totals']['summary_units']} + 총괄 {catalog['totals'].get('overview_units', 0)})",
        f"- 확인 문제 {total_check} + 비문학 문항 {total_passage_q} = 전체 {total_check + total_passage_q}문항",
        f"- 경고 {len(all_warnings)}건",
        "",
    ]
    if all_warnings:
        report_lines.append("## 경고 모음")
        report_lines.append("")
        for w in all_warnings:
            report_lines.append(f"- {w}")
        report_lines.append("")
    else:
        report_lines.append("경고 없이 29단원 모두 문항 수·정답 수·보기 5개가 맞았다.")
        report_lines.append("")

    report_path = OUT / "EXTRACT_REPORT.md"
    report_path.write_text("\n".join(report_lines) + "\n", encoding="utf-8")
    print("\n".join(report_lines))
    print(f"Wrote {len(all_units)} units to {units_dir}")
    print(f"Catalog: {OUT / 'catalog.json'}")
    print(f"Report: {report_path}")
    return 1 if all_warnings else 0


if __name__ == "__main__":
    raise SystemExit(main())
