# -*- coding: utf-8 -*-
"""v5 공통 보조: 실전→심화 분리, 난이도 표시 정리, 정답 위치 균형, 심화 문항 생성기"""
import random
from collections import Counter
from sci_build import *

def find_spec(specs, key):
    c = [s for s in specs if key in s['stem']]
    assert len(c) == 1, (key, len(c))
    return c[0]

def retag(spec, label):
    spec = dict(spec)
    spec['stem'] = re.sub(r'^\[(쉬움|보통|어려움|심화) ·', f'[{label} ·', spec['stem'])
    return spec

def to_adv(spec, comm, pos=None, **kw):
    spec = retag(spec, '심화'); spec['commentary'] = comm; spec['diff'] = '어'
    if pos is not None and not spec.get('fixed'): spec['pos'] = pos
    spec.update(kw); return spec

def split_exam(exam, move_keys):
    """move_keys 에 해당하는 실전 문항을 빼 내고(원본 spec 리스트 반환), 나머지 '어려움' 표시는 '보통'으로 바꾼다."""
    moved = []; rest = []
    mk = [find_spec(exam, k) for k in move_keys]
    ids = {id(s) for s in mk}
    for s in exam:
        if id(s) in ids: continue
        if s['diff'] == '어': s = retag(s, '보통'); s['diff'] = '보'
        rest.append(s)
    return mk, rest

def _cur(U, specs):
    return [mk_item(U, s, 'Z', Counter())['answerIndex'] for s in specs]

def _allowed(U, s, cur):
    kind = s.get('kind', 'single')
    if kind in ('single', 'custom'):
        return {cur} if s.get('fixed') else set(range(5))
    al = {cur}
    for p in range(5):
        s2 = dict(s); s2.pop('opts', None); s2['pos'] = p
        it = mk_item(U, s2, 'Z', Counter())
        idx = [COMBO_POOL.index(o['text']) for o in it['options']]
        if it['answerIndex'] == p and idx == sorted(idx): al.add(p)
    return al

def rebalance(U, specs, seed=7, tries=30000):
    """정답 위치를 max-min <= 1 로 맞춘다(바꾸는 문항 수 최소, 이웃 문항 같은 번호 피함)."""
    n = len(specs); cur = _cur(U, specs); al = [_allowed(U, s, c) for s, c in zip(specs, cur)]
    q, r = divmod(n, 5); rnd = random.Random(seed); best = None
    for _ in range(tries):
        extra = set(rnd.sample(range(5), r)); cap = {p: q + (1 if p in extra else 0) for p in range(5)}
        order = list(range(n)); rnd.shuffle(order); asg = [None] * n; ok = True
        # fixed 먼저
        order.sort(key=lambda i: len(al[i]))
        for i in order:
            opts = [p for p in al[i] if cap[p] > 0]
            if not opts: ok = False; break
            keep = [p for p in opts if p == cur[i]]
            p = keep[0] if keep and rnd.random() < 0.85 else rnd.choice(opts)
            asg[i] = p; cap[p] -= 1
        if not ok: continue
        ch = sum(1 for i in range(n) if asg[i] != cur[i]); adj = sum(1 for i in range(n - 1) if asg[i] == asg[i + 1])
        sc = ch + 6 * adj
        if best is None or sc < best[0]: best = (sc, asg)
    assert best, 'rebalance 실패'
    out = []
    for s, p, c in zip(specs, best[1], cur):
        s = dict(s)
        if p != c:
            s['pos'] = p
            if s.get('kind') == 'combo': s.pop('opts', None)
        out.append(s)
    return out

DN = {'쉬': '쉬움', '보': '보통', '어': '어려움'}
def make_adv(U):
    """심화 신규 문항 생성기: A(fig, kind, stem, comm, **kw). fig 가 None 이면 '종합'."""
    def secinfo(fig):
        for t in U.topics:
            for s in t['sections']:
                if s['figureId'] == fig: return t['topicId'], s['conceptRef']
        raise KeyError(fig)
    def A(fig, kind, stem, comm, **kw):
        tp, cr = secinfo(fig)
        tag = '[심화 · {%s}] ' % fig
        d_ = dict(topic=tp, diff='어', fig=fig, concept=cr, kind=kind, stem=tag + stem, commentary=comm)
        d_.update(kw); return d_
    return A
