#!/usr/bin/env python3
"""단원 지도(md+docx)와 단원별 Word 문서를 만든다.

    python3 tool/upper_data/gen_docs.py

- docs/초34_국어_단원지도.md/.docx, docs/초56_국어_단원지도.md/.docx, docs/초12_더하기_단원지도.md/.docx
- docs/units/<번호>_<단원명>.docx  (초3~6 48단원 + 1·2학년 더하기 6단원)
번호·제목은 앱 데이터(u31~u62.py, sp.py)에서 그대로 읽으므로 앱과 문서가 어긋나지 않는다.
"""
from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn
from docx.shared import Pt, RGBColor

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
DOCS = ROOT / 'docs'
UNITS_DIR = DOCS / 'units'
sys.path.insert(0, str(HERE))
from ud import DOMAINS  # noqa: E402

KIND = {'meaning': '뜻 · 무엇일까?', 'why': '왜 · 왜 그럴까?', 'remember': '기억 · 꼭 기억해!'}
PTYPE = {'choice': '고르기', 'ox': 'O·X', 'order': '순서 맞추기', 'pick': '문장 찾기'}
PLUS_STD = {'P-01': ['2국01-03'], 'P-02': ['2국01-04', '2국01-05'], 'P-03': ['2국04-02'], 'P-04': ['2국03-03'],
            'P-05': ['2국03-04', '2국06-02'], 'P-06': ['2국06-01']}


def load(path: Path, attr: str):
    spec = importlib.util.spec_from_file_location(path.stem, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return getattr(mod, attr)


def fname(code: str, title: str) -> str:
    return f"{code}_{title.replace(' ', '_').replace('·', '').replace(',', '')}.docx"


def new_doc() -> Document:
    d = Document()
    st = d.styles['Normal']
    st.font.name = 'Malgun Gothic'
    st.font.size = Pt(10.5)
    st.element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    for s in ('Heading 1', 'Heading 2', 'Heading 3', 'Title'):
        h = d.styles[s]
        h.font.name = 'Malgun Gothic'
        h.element.rPr.rFonts.set(qn('w:eastAsia'), 'Malgun Gothic')
    return d


def para(d, text, bold=False, color=None, style=None):
    p = d.add_paragraph(style=style)
    r = p.add_run(text)
    r.bold = bold
    if color:
        r.font.color.rgb = RGBColor.from_string(color)
    return p


def table(d, head, rows):
    t = d.add_table(rows=1, cols=len(head))
    t.style = 'Table Grid'
    for i, h in enumerate(head):
        t.rows[0].cells[i].text = h
        for r in t.rows[0].cells[i].paragraphs[0].runs:
            r.bold = True
    for row in rows:
        cells = t.add_row().cells
        for i, v in enumerate(row):
            cells[i].text = v
    return t


# ───────── 초3~6 단원 문서 ─────────
def upper_unit_doc(u) -> Path:
    d = new_doc()
    d.add_heading(f"{u['code']} {u['title']}", 0)
    g, s, n = u['code'][0], u['code'][2], int(u['code'][4:])
    para(d, f"{g}학년 {s}학기 {n}단원 · 모페스쿨 초등 국어 개념 교실 (2022 개정 국어과 성취기준 바탕 자체 구성)", color='6B5646')
    table(d, ['항목', '내용'], [
        ('성취기준', ', '.join(u['std'])),
        ('영역', ', '.join(DOMAINS[x] for x in u['dom'])),
        ('학습 목표', u['goal']),
        ('배운 말', ', '.join(u['learned'])),
    ])
    if u['note']:
        para(d, '심화 알림: ' + u['note'], color='7B3FA6')
    d.add_heading('1. 개념 대화 (뜻 → 왜 → 기억)', 1)
    for c in u['cards']:
        d.add_heading(f"{KIND[c['kind']]} — {c['title']}", 2)
        for l in c['lines']:
            if l.startswith('나:'):
                para(d, '나: ' + l[2:].strip(), color='2E6AA3')
            else:
                para(d, '호롱: ' + l)
        para(d, '개념 칠판', bold=True, color='2F5D50')
        for b in c['board']:
            d.add_paragraph(b, style='List Bullet')
    d.add_heading('2. 문제', 1)
    for i, p in enumerate(u['probs'], 1):
        tag = PTYPE[p['type']] + (' · 심화' if p['adv'] else '')
        para(d, f"문제 {i} [{tag}] {p['stem']}", bold=True)
        if p['passage']:
            para(d, p['passage'], color='5A4A3A')
        if p['type'] == 'order':
            para(d, '바른 순서: ' + ' → '.join(p['opts']))
        elif p['type'] == 'ox':
            para(d, '정답: ' + p['opts'][p['ans']])
        else:
            for k, o in enumerate(p['opts'], 1):
                mark = ' ✔' if k - 1 == p['ans'] else ''
                d.add_paragraph(f"{k}. {o}{mark}")
        para(d, '해설: ' + p['explain'], color='3F7A4A')
        para(d, '힌트(첫 오답 뒤): ' + p['hint'], color='8A5A00')
    path = UNITS_DIR / fname(u['code'], u['title'])
    d.save(path)
    return path


# ───────── 1·2학년 더하기 단원 문서 ─────────
def plus_unit_doc(c) -> Path:
    d = new_doc()
    d.add_heading(f"{c['code']} {c['title']}", 0)
    para(d, '1·2학년 더하기 · 모페스쿨 초1~2 국어 그림책 놀이 (기존 24단원이 약하게 다룬 성취기준 보충)', color='6B5646')
    table(d, ['항목', '내용'], [
        ('성취기준', ', '.join(PLUS_STD[c['code']])),
        ('놀이 목표', c['hint']),
        ('도감 카드', f"{c['card']} — {c['caption']}"),
        ('배운 말', ', '.join(c['learned'])),
    ])
    d.add_heading('1. 그림책 모험 (3장면)', 1)
    for st in c['stories']:
        title, _art, narr, question, _b, _a, full, choices = st[:8]
        d.add_heading(title, 2)
        para(d, narr)
        para(d, '물음: ' + question, bold=True)
        for word, ok, _mood, react, says in choices:
            d.add_paragraph(f"{'✔ ' if ok else ''}{word} — {react} / 호롱: {says}", style='List Bullet')
        para(d, '완성 문장: ' + full, color='3F7A4A')
    d.add_heading('2. 말덩어리 (3문항)', 1)
    for i, it in enumerate(c['sentences'], 1):
        para(d, f"{i}. {it[1]} → {' '.join(it[2])}")
    d.add_heading('3. 표정·말풍선 탐정 (3문항)', 1)
    for i, it in enumerate(c['detectives'], 1):
        _art, clue, _mood, lines, correct, punct = it[:6]
        para(d, f"{i}. {clue}", bold=True)
        for k, l in enumerate(lines):
            d.add_paragraph(f"{'✔ ' if k == correct else ''}{l}{punct if k == correct else ''}", style='List Bullet')
    d.add_heading('4. 동화 도감', 1)
    para(d, c['says'])
    path = UNITS_DIR / fname(c['code'], c['title'])
    d.save(path)
    return path


# ───────── 단원 지도 ─────────
def unit_map(name, title, principles, sections, has_std=True):
    md = [f'# {title}', '', f'지도 번호는 같은 폴더의 Word 파일(`{name}.docx`)과 앱 데이터의 단원 번호와 같다. 단원별 자세한 내용은 `docs/units/` 의 Word 문서에 있다.', '', '## 운영 원칙', '']
    md += [f'- {p}' for p in principles] + ['']
    d = new_doc()
    d.add_heading(title, 0)
    d.add_heading('운영 원칙', 1)
    for p in principles:
        d.add_paragraph(p, style='List Bullet')
    head = ['번호', '단원', '성취기준', '영역', '학습 목표', '상태']
    for sec, rows in sections:
        md += [f'## {sec}', '', '| ' + ' | '.join(head) + ' |', '| ' + ' | '.join('---' for _ in head) + ' |']
        md += ['| ' + ' | '.join(r) + ' |' for r in rows] + ['']
        d.add_heading(sec, 1)
        table(d, head, rows)
    (DOCS / f'{name}.md').write_text('\n'.join(md), encoding='utf-8')
    d.save(DOCS / f'{name}.docx')


UPPER_PRINCIPLES = [
    '대화형 개념 교실이다. 단원마다 호롱과 학생이 주고받는 개념 대화 3장(뜻 → 왜 → 꼭 기억해)으로 개념을 세운 뒤 문제로 확인한다.',
    '개념 대화 옆(좁은 화면에서는 아래)에는 개념 칠판이 있어 예시와 정리를 한눈에 본다.',
    '문제는 단원마다 6개 이상, 고르기 · O·X · 순서 맞추기 · 문장 찾기 가운데 3가지 이상을 섞어 같은 모양이 되풀이되지 않게 한다.',
    '첫 오답에는 호롱이 힌트를 주고 다시 풀게 한다. 두 번째 오답에는 정답과 해설을 보여 준다. 보상은 첫 도전 정답 수로 정한다.',
    '단원명은 2022 개정 국어과 성취기준을 바탕으로 한 모페스쿨 자체 구성이며 특정 출판사 교과서 단원명을 옮기지 않았다. 학년군 성취기준을 빠짐없이 한 번 이상 다룬다.',
    '2022 개정 초등 교육과정 밖 내용(중학교 수준 등)은 지우지 않고 「심화」로 표시한다. 문제에는 심화 배지가, 단원 정리에는 심화 알림이 붙는다.',
    '앱에서는 학년군(1·2 / 3·4 / 5·6)을 고른 뒤 학기 탭에서 단원을 고른다. 각 학기 첫 단원은 늘 열려 있고, 앞 단원을 마치면 다음 단원이 열린다.',
]


def main():
    UNITS_DIR.mkdir(parents=True, exist_ok=True)
    made = []
    for band, files, gname in (('초34', ['u31', 'u32', 'u41', 'u42'], '3~4'), ('초56', ['u51', 'u52', 'u61', 'u62'], '5~6')):
        sections = []
        for f in files:
            units = load(HERE / f'{f}.py', 'UNITS')
            rows = []
            for u in units:
                made.append(upper_unit_doc(u))
                status = '완성 · 심화 포함' if u['note'] else '완성'
                rows.append((u['code'], u['title'], ', '.join(u['std']), ', '.join(DOMAINS[x] for x in u['dom']), u['goal'], status))
            sections.append((f'{f[1]}학년 {f[2]}학기', rows))
        unit_map(f'{band}_국어_단원지도', f'모페스쿨 초{gname} 국어 단원 지도 (2022 개정)', UPPER_PRINCIPLES, sections)
    plus = load(ROOT / 'tool' / 'chapter_data' / 'sp.py', 'CHAPTERS')
    rows = []
    for c in plus:
        made.append(plus_unit_doc(c))
        rows.append((c['code'], c['title'], ', '.join(PLUS_STD[c['code']]), '1·2학년군', c['hint'], '완성'))
    unit_map('초12_더하기_단원지도', '모페스쿨 초1~2 국어 · 1·2학년 더하기 단원 지도 (2022 개정)', [
        '초1~2 24단원(초12_국어_단원지도)을 2022 개정 1~2학년군 성취기준 23개와 맞춰 본 뒤, 약하게 다룬 성취기준을 6단원으로 보충했다.',
        '놀이 틀은 24단원과 같다: 그림책 모험 3장면 → 말덩어리 3문항 → 표정·말풍선 탐정 3문항 → 동화 도감. 한 호흡 3~5분.',
        '앱에서는 1·2학년 챕터 고르기의 마지막 탭 「1·2학년 더하기」에 있다. 번호는 P-01 ~ P-06.',
    ], [('1·2학년 더하기', rows)])
    print(len(made), '단원 문서 생성')


if __name__ == '__main__':
    main()
