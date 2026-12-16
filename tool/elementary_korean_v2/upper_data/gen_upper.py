#!/usr/bin/env python3
"""초3~6 국어 단원 데이터(u31 … u62.py) → lib/src/upper/data/*.dart 생성기.

    python3 tool/upper_data/gen_upper.py

생성된 Dart 파일은 손으로 고치지 말 것. 검사: 정답 칸 범위, 선택지 중복, 순서 문제 섞임, 개념 카드 3종, 금지 문구.
"""
from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
OUT = ROOT / 'lib' / 'src' / 'upper' / 'data'
sys.path.insert(0, str(HERE))

FILES = ['u31', 'u32', 'u41', 'u42', 'u51', 'u52', 'u61', 'u62']
BANNED = ['클레어', '엘리아', '무명', '홍련', '고양이', 'TODO', 'TBD', 'FIXME', 'XXX', 'lorem', 'dummy', 'placeholder', '은설', '흑설', 'ColorBurst', '컬러버스트']
DOM = {'listen': 'listen', 'read': 'read', 'write': 'write', 'grammar': 'grammar', 'lit': 'lit', 'media': 'media'}


def q(s: str) -> str:
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n') + "'"


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f'{name}.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.UNITS


def shuffle_order(n: int, seed: int) -> list[int]:
    # 결정적 섞기: 바른 순서와 같거나 단순히 뒤집힌 순서는 피한다.
    import random
    rnd = random.Random(seed)
    idx = list(range(n))
    while True:
        rnd.shuffle(idx)
        if idx != list(range(n)) and idx != list(reversed(range(n))):
            return list(idx)


def all_strings(u):
    yield u['title']; yield u['goal']; yield from u['learned']
    if u['note']:
        yield u['note']
    for c in u['cards']:
        yield c['title']; yield from c['lines']; yield from c['board']
    for p in u['probs']:
        yield p['stem']; yield from p['opts']; yield p['explain']; yield p['hint']
        if p['passage']:
            yield p['passage']


def check(u):
    code = u['code']
    assert [c['kind'] for c in u['cards']] == ['meaning', 'why', 'remember'], code
    for c in u['cards']:
        assert len(c['lines']) >= 3 and len(c['board']) >= 2, (code, c['title'])
        assert any(l.startswith('나:') for l in c['lines']) or c['kind'] == 'remember', (code, c['title'], '학생 대사 없음')
    assert len(u['probs']) >= 6, code
    kinds = {p['type'] for p in u['probs']}
    assert len(kinds) >= 3, (code, '문제 모양이 3가지 이상이어야 함', kinds)
    for p in u['probs']:
        assert len(set(p['opts'])) == len(p['opts']), (code, p['stem'], '선택지 중복')
        if p['type'] in ('choice', 'pick'):
            assert 3 <= len(p['opts']) <= 5 and 0 <= p['ans'] < len(p['opts']), (code, p['stem'])
        if p['type'] == 'order':
            assert 3 <= len(p['opts']) <= 5, (code, p['stem'])
        for t in (p['explain'], p['hint']):
            assert t.strip(), (code, p['stem'])
    for s in all_strings(u):
        assert s.strip(), code
        for b in BANNED:
            assert b not in s, (code, b, s)


def line(l: str) -> str:
    if l.startswith('나:'):
        return f'ConceptLine({q(l[2:].strip())}, horong: false)'
    return f'ConceptLine({q(l)})'


def unit_dart(u, var, seed):
    code = u['code']
    g, s = int(code[0]), int(code[2])
    out = [f'// ───────── {code} {u["title"]} ─────────', f'const {var} = UpperKoUnit(',
           f"  id: {q(f'초{g}-kor-' + u['slug'])},", f'  unitCode: {q(code)},', f'  grade: {g},', f'  semester: {s},',
           f'  title: {q(u["title"])},', f'  goal: {q(u["goal"])},',
           f'  standards: [{", ".join(q(x) for x in u["std"])}],',
           f'  domains: [{", ".join("UpperDomain." + DOM[d] for d in u["dom"])}],',
           f'  learnedWords: [{", ".join(q(w) for w in u["learned"])}],']
    if u['note']:
        out.append(f'  advancedNote: {q(u["note"])},')
    out.append('  cards: [')
    for c in u['cards']:
        out += ['    ConceptCard(', f'      kind: ConceptKind.{c["kind"]},', f'      title: {q(c["title"])},', '      lines: [']
        out += [f'        {line(l)},' for l in c['lines']]
        out += ['      ],', f'      board: [{", ".join(q(b) for b in c["board"])}],', '    ),']
    out.append('  ],')
    out.append('  problems: [')
    for i, p in enumerate(u['probs']):
        out += ['    UpperProblem(', f'      type: ProblemType.{p["type"]},', f'      stem: {q(p["stem"])},']
        if p['passage']:
            out.append(f'      passage: {q(p["passage"])},')
        out += [f'      options: [{", ".join(q(o) for o in p["opts"])}],', f'      answer: {p["ans"]},']
        if p['type'] == 'order':
            out.append(f'      display: {shuffle_order(len(p["opts"]), seed * 31 + i)},')
        out += [f'      explain: {q(p["explain"])},', f'      hint: {q(p["hint"])},']
        if p['adv']:
            out.append('      advanced: true,')
        out.append('    ),')
    out += ['  ],', ');', '']
    return '\n'.join(out)


def camel(slug):
    return ''.join(w.capitalize() for w in slug.split('-'))


def build():
    OUT.mkdir(parents=True, exist_ok=True)
    bands = {'3_4': ['u31', 'u32', 'u41', 'u42'], '5_6': ['u51', 'u52', 'u61', 'u62']}
    every = []
    seed = 1
    for band, names in bands.items():
        body, terms = [], []
        for name in names:
            units = load(name)
            vars_ = []
            for n, u in enumerate(units):
                check(u)
                exp = f'{name[1]}-{name[2]}-0{n + 1}'
                assert u['code'] == exp, (u['code'], exp)
                var = f'kUpper{camel(u["slug"])}Unit'
                body.append(unit_dart(u, var, seed))
                seed += 1
                vars_.append(var)
                every.append(u)
            terms.append(f'  UpperKoTerm(grade: {name[1]}, semester: {name[2]}, units: [{", ".join(vars_)}]),')
        head = [f'/// 초{band[0]}~{band[2]} 국어 단원 (100% 자체 창작). tool/upper_data/gen_upper.py 가 생성한다 — 직접 고치지 말 것.',
                'library;', '', "import '../upper_models.dart';", '']
        tail = [f'/// 초{band[0]}~{band[2]} 국어 학기 묶음(단원 지도 번호순).', f'const List<UpperKoTerm> kUpper{band.replace("_", "")}Terms = [', *terms, '];', '']
        (OUT / f'upper_units_{band}.dart').write_text('\n'.join(head + body + tail), encoding='utf-8')
        print(f'upper_units_{band}.dart', len(body), '단원')
    ids = [u['slug'] for u in every]
    assert len(set(ids)) == len(ids), '슬러그 중복'
    return every


if __name__ == '__main__':
    build()
