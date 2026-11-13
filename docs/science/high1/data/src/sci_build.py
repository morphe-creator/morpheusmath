# -*- coding: utf-8 -*-
"""고1 통합과학2 단원 빌더(중1 sci_build.py를 고1용으로 복사·수정): 데이터(파이썬) -> 검증 -> docx + json."""
COURSE = '고1 통합과학2'
import json, re, sys, os
from collections import Counter, OrderedDict
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement, parse_xml

CIRC = "①②③④⑤"
DIFFS = {'쉬': '쉬움', '보': '보통', '어': '어려움'}

# ---------------- 아래/위 첨자 문자 → 실제 Word 아래·위 첨자 ----------------
import copy
SUBCH = dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789'))
SUPCH = dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻', '0123456789+−'))
SS_PAT = re.compile('[₀-₉]+|[⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻]+')
def split_subsup(text):
    """text -> [(조각, None|'sub'|'sup')]"""
    out = []; pos = 0
    for m in SS_PAT.finditer(text):
        if m.start() > pos: out.append((text[pos:m.start()], None))
        g = m.group()
        if g[0] in SUBCH: out.append((''.join(SUBCH[c] for c in g), 'sub'))
        else: out.append((''.join(SUPCH[c] for c in g), 'sup'))
        pos = m.end()
    if pos < len(text): out.append((text[pos:], None))
    return out

# ---------------- 그래프(matplotlib) ----------------
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import font_manager as _fm
def _setup_font():
    for cand in ('NanumGothic', 'Gothic A1', 'Malgun Gothic', 'NanumBarunGothic'):
        if any(f.name == cand for f in _fm.fontManager.ttflist):
            matplotlib.rcParams['font.family'] = cand; break
    matplotlib.rcParams['axes.unicode_minus'] = False
_setup_font()
GRAPH_COLORS = ['#2E8B57', '#D64545', '#3B6EA8', '#E0A030']
GRAPH_MARK = ['o', 's', '^', 'D']
GRAPH_HATCH = [None, '//', '..', 'xx']

def render_graph(g, path):
    """g: dict(kind='line'|'bar', title, xlabel, ylabel, x(범주 또는 숫자), series=[{name, values}], ylim=(a,b), ystep,
              shade=[(x0,x1,label,color)], annotate=bool, xticks_label(옵션))"""
    fig, ax = plt.subplots(figsize=(6.4, 3.7), dpi=200)
    xs = g['x']; n = len(g['series'])
    if g['kind'] == 'line':
        for i, sr in enumerate(g['series']):
            ax.plot(xs, sr['values'], color=GRAPH_COLORS[i], marker=GRAPH_MARK[i], linestyle='-' if i == 0 else '--', linewidth=2, markersize=6, label=sr['name'])
            if g.get('annotate'):
                for x_, y_ in zip(xs, sr['values']): ax.annotate(str(y_), (x_, y_), textcoords='offset points', xytext=(0, 7), ha='center', fontsize=8)
        ax.set_xticks(xs)
        for (x0, x1, lab, col) in g.get('shade', []):
            ax.axvspan(x0, x1, color=col, alpha=0.18, lw=0)
            ax.text((x0 + x1) / 2, g['ylim'][1] * 0.97, lab, ha='center', va='top', fontsize=9, color='#333333')
    else:
        w = 0.8 / n; idx = list(range(len(xs)))
        for i, sr in enumerate(g['series']):
            pos = [k - 0.4 + w * (i + 0.5) for k in idx]
            ax.bar(pos, sr['values'], width=w * 0.92, color=GRAPH_COLORS[i], hatch=GRAPH_HATCH[i], edgecolor='white', label=sr['name'])
            if g.get('annotate'):
                for p_, v_ in zip(pos, sr['values']): ax.text(p_, v_ + (g['ylim'][1] - g['ylim'][0]) * 0.012, str(v_), ha='center', va='bottom', fontsize=8)
        ax.set_xticks(idx); ax.set_xticklabels(xs)
    ax.set_ylim(*g['ylim'])
    if g.get('ystep'):
        import numpy as np
        ax.set_yticks(np.arange(g['ylim'][0], g['ylim'][1] + 1e-9, g['ystep']))
    ax.set_xlabel(g.get('xlabel', ''), fontsize=10); ax.set_ylabel(g.get('ylabel', ''), fontsize=10)
    if g.get('title'): ax.set_title(g['title'], fontsize=11, fontweight='bold')
    ax.grid(axis='y', color='#CCCCCC', linewidth=0.7); ax.set_axisbelow(True)
    for sp_ in ('top', 'right'): ax.spines[sp_].set_visible(False)
    ax.legend(fontsize=9, frameon=False, loc='upper center', bbox_to_anchor=(0.5, -0.22), ncol=n)
    fig.tight_layout(); fig.savefig(path, facecolor='white', bbox_inches='tight'); plt.close(fig)

def graph_rows(g):
    """그래프의 수치를 표로(접근성·검수용)"""
    head = [g.get('xlabel') or '구분'] + [sr['name'] for sr in g['series']]
    rows = [head]
    for j, x in enumerate(g['x']): rows.append([str(x)] + [str(sr['values'][j]) for sr in g['series']])
    return rows
GRAPH_DIR = os.environ.get('GRAPH_DIR', '/tmp/graphs')
def graph_path(it): return f"{GRAPH_DIR}/{it['itemId']}.png"

# ---------------- 수식 DSL ----------------
M_NS = 'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"'
SUBS = str.maketrans('0123456789', '₀₁₂₃₄₅₆₇₈₉')
def R(t): return {'r': t}
def SUB(b, s): return {'sub': [b, s]}
def FRAC(n, d): return {'frac': [n, d]}   # n, d: list of parts
def parts_plain(ps):
    out = ''
    for p in ps:
        if 'r' in p: out += p['r']
        elif 'sub' in p: out += p['sub'][0] + p['sub'][1].translate(SUBS)
        elif 'frac' in p: out += '(' + parts_plain(p['frac'][0]) + ') ÷ (' + parts_plain(p['frac'][1]) + ')'
    return out
def parts_omml(ps):
    out = ''
    for p in ps:
        if 'r' in p: out += f'<m:r><m:t xml:space="preserve">{p["r"]}</m:t></m:r>'
        elif 'sub' in p:
            out += f'<m:sSub><m:e><m:r><m:t>{p["sub"][0]}</m:t></m:r></m:e><m:sub><m:r><m:t>{p["sub"][1]}</m:t></m:r></m:sub></m:sSub>'
        elif 'frac' in p:
            out += f'<m:f><m:num>{parts_omml(p["frac"][0])}</m:num><m:den>{parts_omml(p["frac"][1])}</m:den></m:f>'
    return out
def FORMULA(*segs, note=None):
    """segs: str(텍스트) 또는 list(수식 parts)"""
    s = []
    for g in segs:
        s.append({'t': g} if isinstance(g, str) else {'m': g})
    plain = ''.join(x['t'] if 't' in x else parts_plain(x['m']) for x in s)
    return {'segments': s, 'plain': plain, 'note': note}

# ---------------- 데이터 생성기 ----------------
class Unit:
    def __init__(self, uid, no, title, file_stem, standards, intro, anchors, fam_pt):
        self.d = OrderedDict(unitId=uid, unitNo=no, title=title, fileStem=file_stem, standards=standards,
                             intro=intro, anchors=anchors)
        self.topics = []; self.figures = OrderedDict(); self.pts = OrderedDict()
        self.groups = []      # (figId, ptId, cond, [stmt dicts])
        self.stmt_seq = Counter(); self.keymap = {}
        self.practice = []; self.exam = []; self.essay = []
        self.sec_no = 0; self.fig_no = 0
    # 토픽/소주제
    def topic(self, tid, status, name, std, recap):
        t = OrderedDict(topicId=tid, status=status, name=name, standards=std, sections=[], recap=recap)
        self.topics.append(t); return t
    def section(self, t, title, point, story, examples, figure, fig_explain, caution, checks,
                why=None, formulas=None, tables=None, examples_table=None, remember=None):
        self.sec_no += 1; self.fig_no += 1
        fig = OrderedDict(figureId=figure['id'], figureNo=self.fig_no, title=figure['title'], kind=figure['kind'],
                          slot=figure['slot'], table=figure.get('table'), tableTitle=figure.get('tableTitle'))
        self.figures[fig['figureId']] = fig
        sec = OrderedDict(sectionNo=self.sec_no, conceptRef=f"{t['topicId']}-T#{self.sec_no}", title=title,
                          point=point, story=story, remember=remember or [], examples=examples, examplesTable=examples_table,
                          formulas=formulas or [], figureId=fig['figureId'], figureExplain=fig_explain,
                          why=why, caution=caution, checks=checks)
        t['sections'].append(sec); return sec
    def fx(self, s):
        """문장 속 {FG-XXX-NN} 을 '그림 N' 으로 바꾼다 (그림 번호는 개념 순서로 정해짐)"""
        if not isinstance(s, str): return s
        return re.sub(r'\{(FG-[A-Z]+-\d+)\}', lambda m: f"그림 {self.figures[m.group(1)]['figureNo']}", s)
    def pt(self, pid, name, topic_id):
        self.pts[pid] = OrderedDict(problemTypeId=pid, name=name, topicId=topic_id)
    def group(self, fig_id, pt_id, cond, rows):
        """rows: (text, 'O'/'X', correction, reason, diff) ; 번호는 자동"""
        fam = fig_id.split('-')[1]; fno = int(fig_id.split('-')[2]); cond = self.fx(cond)
        sec = next(s for t in self.topics for s in t['sections'] if s['figureId'] == fig_id)
        topic_id = next(t['topicId'] for t in self.topics if sec in t['sections'])
        lst = []
        for i, (tx, tf, cor, why, df) in enumerate(rows, 1):
            self.stmt_seq[fam] += 1
            sid = f"ST-{fam}-{self.stmt_seq[fam]:03d}"
            self.keymap[f"{fam}{fno:02d}.{i}"] = sid
            lst.append(OrderedDict(statementId=sid, figureId=fig_id, problemTypeId=pt_id, conceptRef=sec['conceptRef'],
                                   topicId=topic_id, text=tx, isTrue=(tf == 'O'), correction=cor, reason=why,
                                   difficulty=DIFFS[df], kind='ox'))
        self.groups.append((fig_id, pt_id, cond, lst))
    def og(self, fig_id, pt_id, cond, orows, xrows, pat='OXOXOXOX'):
        """O/X 묶음. orows: (text, reason, diff) / xrows: (text, correction, reason, diff). pat: 배열 순서(O/X 문자열)"""
        if not hasattr(self, 'pat'): self.pat = {}
        assert pat.count('O') == len(orows) and pat.count('X') == len(xrows), (fig_id, pat)
        rows = []; oi = xi = 0
        for ch in pat:
            if ch == 'O':
                tx, why, df = orows[oi]; oi += 1; rows.append((tx, 'O', '', why, df))
            else:
                tx, cor, why, df = xrows[xi]; xi += 1; rows.append((tx, 'X', cor, why, df))
        self.pat[fig_id] = pat
        self.group(fig_id, pt_id, cond, rows)
    def _key(self, fig_id, ch, n):
        pat = self.pat[fig_id]; pos = [i for i, c in enumerate(pat, 1) if c == ch][n - 1]
        return f"{fig_id.split('-')[1]}{int(fig_id.split('-')[2]):02d}.{pos}"
    def T(self, fig_id, n): return self._key(fig_id, 'O', n)          # n번째 옳은 지문
    def F(self, fig_id, n): return self._key(fig_id, 'X', n)          # n번째 틀린 지문
    def C(self, fig_id, n): return self._key(fig_id, 'X', n) + 'c'    # n번째 틀린 지문을 고친 문장(옳음)
    def stmts(self):
        return [s for g in self.groups for s in g[3]]
    def sid(self, ref):
        r = ref.rstrip('c')
        return self.keymap[r]
    def sget(self, ref):
        sid = self.sid(ref)
        return next(s for s in self.stmts() if s['statementId'] == sid)

# ---------------- 선택형 (연습 MC / 실전) ----------------
COMBO_POOL = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ']
def auto_combo_opts(truth, pos):
    """보기 조합 5개를 만든다. 정답을 pos(0~4)에 두되, 가능하면 표준 순서(ㄱ<ㄴ<ㄷ<ㄱ,ㄴ<...)를 지킨다."""
    tl = ', '.join(sorted(truth)); rest = [o for o in COMBO_POOL if o != tl]
    ti = COMBO_POOL.index(tl)
    before = [o for o in rest if COMBO_POOL.index(o) < ti]; after = [o for o in rest if COMBO_POOL.index(o) > ti]
    if pos is None: pos = 2
    if pos <= len(before) and 4 - pos <= len(after):
        # 정답 앞에 pos개, 뒤에 4-pos개 (정답에 가까운 것부터 고르지 않고 고르게 퍼뜨림)
        b = before[len(before) - pos:] if pos else []
        a = after[:4 - pos]
        return b + [tl] + a
    d = rest[:4]; d.insert(pos, tl); return d

def mk_item(U, spec, prefix, seqmap):
    """spec dict: topic, diff, fig, stem, material(str|table list), kind(single|combo|custom), ask, ... -> item dict"""
    spec = dict(spec); spec['stem'] = U.fx(spec['stem'])
    if isinstance(spec.get('material'), str): spec['material'] = U.fx(spec['material'])
    topic = spec['topic']; seqmap[topic] += 1
    iid = f"{topic}-{prefix}{seqmap[topic]}"
    mg = spec.get('material')
    if isinstance(mg, dict) and 'graph' in mg:
        g_ = mg['graph']
        spec['material'] = OrderedDict(type='graph', alt=mg['alt'], graph=g_, data=graph_rows(g_), extraTable=mg.get('table'),
                                       imageFile=f'graphs/{iid}.png')
    kind = spec.get('kind', 'single'); ask = spec.get('ask', 'true')
    opts = []
    boxes = None
    if kind == 'single':
        ans = spec['ans']; wrong = spec['wrong']; pos = spec['pos']
        refs = list(wrong); refs.insert(pos, ans)
        for r in refs:
            s = U.sget(r); usecor = r.endswith('c')
            text = s['correction'] if usecor else s['text']
            truth = True if usecor else s['isTrue']
            opts.append(OrderedDict(text=text, isAnswer=(r == ans), reason=f"{s['reason']} ({s['statementId']})",
                                    basis=[s['statementId']], basisForm=('correction' if usecor else 'text'), truthOfOption=truth))
        ansidx = pos
    elif kind == 'combo':
        boxes = []
        for lab, ref in spec['boxes']:
            if isinstance(ref, tuple):   # 새 문장: (text, truth, reason)
                bs_ = [U.sid(b_) for b_ in ref[3]] if len(ref) > 3 else []
                boxes.append(OrderedDict(label=lab, text=U.fx(ref[0]), truth=ref[1], reason=ref[2] + (' (' + ', '.join(bs_) + ')' if bs_ else ''), basis=bs_, basisForm='new'))
                continue
            s = U.sget(ref); usecor = ref.endswith('c')
            boxes.append(OrderedDict(label=lab, text=(s['correction'] if usecor else s['text']),
                                     truth=(True if usecor else s['isTrue']), reason=f"{s['reason']} ({s['statementId']})",
                                     basis=[s['statementId']], basisForm=('correction' if usecor else 'text')))
        truth = {b['label'] for b in boxes if b['truth']}
        if 'opts' not in spec:
            spec['opts'] = auto_combo_opts(truth, spec.get('pos'))
        for o in spec['opts']:
            labs = {x.strip() for x in o.split(',')}
            ok = (labs == truth)
            if ok: why = '옳은 것(' + ', '.join(sorted(truth)) + ')만 모두 포함한 선지이다.'
            else:
                miss = sorted(truth - labs); extra = sorted(labs - truth); w = []
                if miss: w.append('옳은 보기 ' + ', '.join(miss) + '이 빠졌다')
                if extra: w.append('옳지 않은 보기 ' + ', '.join(extra) + '이 포함되었다')
                why = '; '.join(w) + '.'
            opts.append(OrderedDict(text=o, isAnswer=ok, reason=why, basis=list(OrderedDict.fromkeys(x_ for b_ in boxes for x_ in b_['basis'])), basisForm='combo', truthOfOption=ok))
        ansidx = [i for i, o in enumerate(opts) if o['isAnswer']]
        if len(ansidx) != 1: raise SystemExit(f'{iid}: combo 정답 {len(ansidx)}개')
        ansidx = ansidx[0]
    else:  # custom : opts=[(text, ok, why, basis_refs)]
        lst = list(spec['opts'])
        if not spec.get('fixed'):
            a = [o for o in lst if o[1]]; rest = [o for o in lst if not o[1]]
            rest.insert(spec['pos'], a[0]); lst = rest
        for tx, ok, why, bs in lst:
            ids = [U.sid(b) for b in bs]
            opts.append(OrderedDict(text=tx, isAnswer=ok, reason=why + (' (' + ', '.join(ids) + ')' if ids else ''),
                                    basis=ids, basisForm='custom', truthOfOption=ok))
        ansidx = [i for i, o in enumerate(opts) if o['isAnswer']][0]
    it = OrderedDict(itemId=iid, kind='mc5', topicId=topic, figureId=spec.get('fig'),
                     conceptRef=spec.get('concept'), difficulty=DIFFS[spec['diff']], askType=ask, form=kind,
                     stem=spec['stem'], material=spec.get('material'), boxes=boxes, options=opts, answerIndex=ansidx,
                     stage={'X': 'exam', 'A': 'advanced'}.get(prefix, 'practice'))
    if spec.get('commentary'): it['commentary'] = spec['commentary']
    return it

def add_items(U, specs, prefix):
    seqmap = Counter(); out = []
    for sp in specs: out.append(mk_item(U, sp, prefix, seqmap))
    return out

# ---------------- 검증 ----------------
def validate(U, d):
    errs = []; warns = []
    sts = U.stmts(); ids = [s['statementId'] for s in sts]
    if len(ids) != len(set(ids)): errs.append('statementId 중복')
    txts = [s['text'] for s in sts]
    if len(txts) != len(set(txts)): errs.append('지문 text 중복: ' + str([t for t, c in Counter(txts).items() if c > 1]))
    for s in sts:
        if s['isTrue'] and s['correction']: errs.append(f"{s['statementId']}: O인데 correction 있음")
        if (not s['isTrue']) and not s['correction']: errs.append(f"{s['statementId']}: X인데 correction 없음")
        if not s['reason']: errs.append(f"{s['statementId']}: reason 없음")
        if not s['text'].endswith('다.') and not s['text'].endswith('?'): warns.append(f"{s['statementId']}: '다.' 종결 아님")
    for f in U.figures:
        n = sum(1 for g in U.groups if g[0] == f for _ in g[3])
        if n < 5: errs.append(f'{f}: 지문 {n}개 (<5)')
    for g in U.groups:
        o = sum(1 for s in g[3] if s['isTrue']); x = len(g[3]) - o
        if o < 2 or x < 2: errs.append(f'{g[0]}: O {o} / X {x} 불균형')
    # 선택형
    for it in d['practiceMc'] + d['exam'] + d.get('advanced', []):
        if len(it['options']) != 5: errs.append(f"{it['itemId']}: 선지 {len(it['options'])}개")
        if sum(o['isAnswer'] for o in it['options']) != 1: errs.append(f"{it['itemId']}: 정답 개수 오류")
        if it['form'] == 'single':
            for o in it['options']:
                if it['askType'] == 'true':
                    if o['isAnswer'] != o['truthOfOption']: errs.append(f"{it['itemId']}: 옳은 것 문항 정오 불일치 '{o['text'][:20]}'")
                else:
                    if o['isAnswer'] == o['truthOfOption']: errs.append(f"{it['itemId']}: 옳지 않은 것 문항 정오 불일치 '{o['text'][:20]}'")
        if len({o['text'] for o in it['options']}) != 5: errs.append(f"{it['itemId']}: 선지 문구 중복")
    # 실전은 학교 시험 수준 / 심화는 해설 필수
    for it in d['exam']:
        if it['difficulty'] == '어려움': errs.append(f"{it['itemId']}: 실전에 어려움(수능형) 문항 — 심화로 옮길 것")
    for it in d.get('advanced', []):
        cm = it.get('commentary') or {}
        for k, mn in (('concepts', 2), ('strategy', 3), ('traps', 1), ('solution', 2)):
            v = cm.get(k)
            if not isinstance(v, list) or len(v) < mn or not all(isinstance(x, str) and x for x in v): errs.append(f"{it['itemId']}: commentary.{k} (>= {mn}개 문자열) 필요")
    # 타이포
    def walk(x, path=''):
        if isinstance(x, str): yield path, x
        elif isinstance(x, dict):
            for k, v in x.items(): yield from walk(v, path + '/' + str(k))
        elif isinstance(x, list):
            for i, v in enumerate(x): yield from walk(v, path + f'[{i}]')
    bad = [('\\^', '^'), ('√', '√'), (r'\d\s?/\s?\d', '슬래시 분수'), (r'(?<![A-Za-z0-9])-\d', '하이픈 음수'),
           ('은설', '은설'), ('흑설', '흑설'), (r'약\s?\d+\s?%', '약 N %'), ('\ufeff', 'BOM')]
    for p, s in walk(d):
        if p.endswith('/plain'): pass
        for pat, name in bad:
            if re.search(pat, s): errs.append(f'타이포 [{name}] {p}: {s[:40]}')
    return errs, warns

def positions(items):
    c = Counter(it['answerIndex'] for it in items)
    return [c.get(i, 0) for i in range(5)]

# ---------------- 최종 dict ----------------
def finalize(U, practice_specs, exam_specs, essay, advanced_specs=None):
    practice = add_items(U, practice_specs, 'PM')
    exam = add_items(U, exam_specs, 'X')
    advanced = add_items(U, advanced_specs or [], 'A')
    for i, it in enumerate(advanced, 1): it['advancedNo'] = i
    for i, it in enumerate(exam, 1): it['examNo'] = i
    for i, it in enumerate(practice, 1): it['practiceNo'] = i
    # 그림 사용처
    for f in U.figures.values():
        f['usedByStatements'] = [s['statementId'] for s in U.stmts() if s['figureId'] == f['figureId']]
        f['usedByItems'] = [it['itemId'] for it in practice + exam + advanced if it['figureId'] == f['figureId']]
    d = OrderedDict(schemaVersion='1.0', unit=U.d, topics=U.topics, figures=list(U.figures.values()),
                    problemTypes=list(U.pts.values()),
                    statementGroups=[OrderedDict(figureId=g[0], problemTypeId=g[1], condition=g[2],
                                                 statementIds=[s['statementId'] for s in g[3]]) for g in U.groups],
                    statements=U.stmts(), practiceMc=practice, exam=exam, advanced=advanced, essaySlots=essay)
    return d

# ---------------- 그림 파일 연결 ----------------
FIG_DIR = os.environ.get('FIG_DIR', '/nonexistent_fig_dir')   # 인포그래픽은 나중에 채움: 지금은 빈 칸
FIG_W_CM = float(os.environ.get('FIG_W_CM', '14.0'))
FIG_ALIAS = {}
def fig_asset(fid):
    return FIG_ALIAS.get(fid, fid)
def fig_file(fid):
    f = f"{FIG_DIR}/{fig_asset(fid)}.png"
    return f if os.path.exists(f) else None

# ---------------- DOCX ----------------
class W:
    def __init__(self):
        self.doc = Document(); doc = self.doc
        sec = doc.sections[0]; sec.page_width, sec.page_height = Cm(21), Cm(29.7)
        sec.left_margin = sec.right_margin = Cm(2); sec.top_margin = sec.bottom_margin = Cm(1.8)
        st = doc.styles['Normal']; st.font.name = '맑은 고딕'; st.font.size = Pt(10.5)
        st.element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
    def setfont(self, run, size=10.5, bold=False, color=None):
        run.font.name = '맑은 고딕'; run._element.rPr.rFonts.set(qn('w:eastAsia'), '맑은 고딕')
        run.font.size = Pt(size); run.bold = bold
        if color: run.font.color.rgb = RGBColor.from_string(color)
        self._apply_subsup(run)
    def _apply_subsup(self, run):
        txt = run.text
        if not SS_PAT.search(txt): return
        from docx.text.run import Run
        pieces = split_subsup(txt); r0 = run._r; parent = run._parent; last = r0
        for k, (tx, kind) in enumerate(pieces):
            if k == 0: el = r0; r_ = run
            else:
                el = copy.deepcopy(r0); last.addnext(el); r_ = Run(el, parent); last = el
            r_.text = tx
            r_.font.subscript = (kind == 'sub'); r_.font.superscript = (kind == 'sup')
    def para(self, text='', size=10.5, bold=False, color=None, align=None, after=3):
        p = self.doc.add_paragraph(); p.paragraph_format.space_after = Pt(after); p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.line_spacing = 1.3
        if align is not None: p.alignment = align
        if text: self.setfont(p.add_run(text), size, bold, color)
        return p
    def shade(self, cell, hexcolor):
        tcPr = cell._tc.get_or_add_tcPr(); shd = OxmlElement('w:shd')
        shd.set(qn('w:val'), 'clear'); shd.set(qn('w:color'), 'auto'); shd.set(qn('w:fill'), hexcolor); tcPr.append(shd)
    def borders(self, tbl, color='BBBBBB', style='single', sz=6):
        tblPr = tbl._tbl.tblPr; b = OxmlElement('w:tblBorders')
        for e in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
            x = OxmlElement(f'w:{e}'); x.set(qn('w:val'), style); x.set(qn('w:sz'), str(sz)); x.set(qn('w:color'), color); b.append(x)
        tblPr.append(b)
    def box(self, label, lines, fill, labcolor='333333', style='single', keep_next=False):
        t = self.doc.add_table(rows=1, cols=1); self.borders(t, 'BBBBBB', style); c = t.cell(0, 0); self.shade(c, fill)
        trPr = t.rows[0]._tr.get_or_add_trPr(); cs = OxmlElement('w:cantSplit'); trPr.append(cs)
        c.paragraphs[0].paragraph_format.space_after = Pt(2)
        self.setfont(c.paragraphs[0].add_run(label), 10.5, True, labcolor)
        for ln in lines:
            p = c.add_paragraph(); p.paragraph_format.space_after = Pt(2); p.paragraph_format.line_spacing = 1.3
            self.setfont(p.add_run(ln), 10.5)
        if keep_next:
            for p_ in c.paragraphs: p_.paragraph_format.keep_with_next = True
        sp = self.para('', after=2)
        if keep_next: sp.paragraph_format.keep_with_next = True
    def picture(self, path, alt, width_cm=None, keep_next=True):
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_after = Pt(2); p.paragraph_format.space_before = Pt(4)
        p.paragraph_format.keep_with_next = keep_next
        sh = p.add_run().add_picture(path, width=Cm(width_cm or FIG_W_CM))
        dp = sh._inline.docPr; dp.set('descr', alt); dp.set('name', '그림')
        return p
    def box2(self, boxes):
        """여러 상자를 한 표(여러 행)로 묶는다 — 행마다 cantSplit + 앞 행 keep-with-next 로 쪽 사이가 갈라지지 않게 한다.
        boxes = [(label, lines, fill, labcolor), ...]"""
        t = self.doc.add_table(rows=len(boxes), cols=1); self.borders(t, 'BBBBBB', 'single')
        for i, (label, lines, fill, labcolor) in enumerate(boxes):
            c = t.cell(i, 0); self.shade(c, fill)
            t.rows[i]._tr.get_or_add_trPr().append(OxmlElement('w:cantSplit'))
            c.paragraphs[0].paragraph_format.space_after = Pt(2)
            self.setfont(c.paragraphs[0].add_run(label), 10.5, True, labcolor)
            for ln in lines:
                p = c.add_paragraph(); p.paragraph_format.space_after = Pt(2); p.paragraph_format.line_spacing = 1.3
                self.setfont(p.add_run(ln), 10.5)
            if i < len(boxes) - 1:
                for p_ in c.paragraphs: p_.paragraph_format.keep_with_next = True
        self.para('', after=2)
    def heading(self, text, size=15, color='1F3864', after=4, before=8):
        p = self.doc.add_paragraph(); p.paragraph_format.space_before = Pt(before); p.paragraph_format.space_after = Pt(after)
        p.paragraph_format.keep_with_next = True
        self.setfont(p.add_run(text), size, True, color); return p
    def grid(self, rows, header=True, widths=None, fill='EEF3FA', size=10):
        t = self.doc.add_table(rows=len(rows), cols=len(rows[0])); self.borders(t, '999999')
        if widths:
            t.autofit = False
            for j, w in enumerate(widths): t.columns[j].width = Cm(w)
        for i, r in enumerate(rows):
            for j, v in enumerate(r):
                c = t.cell(i, j); c.paragraphs[0].paragraph_format.space_after = Pt(1)
                self.setfont(c.paragraphs[0].add_run(str(v)), size, header and i == 0)
                if header and i == 0: self.shade(c, fill)
                if widths: c.width = Cm(widths[j])
        for r_ in t.rows:
            r_._tr.get_or_add_trPr().append(OxmlElement('w:cantSplit'))
        self.para('', after=3); return t
    math_mode = 'omml'
    def formula(self, f):
        if self.math_mode == 'table': return self.formula_table(f)
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_after = Pt(4)
        for seg in f['segments']:
            if 't' in seg: self.setfont(p.add_run(seg['t']), 11, True)
            else: p._p.append(parse_xml(f'<m:oMath {M_NS}>{parts_omml(seg["m"])}</m:oMath>'))
        if f.get('note'): self.para(f['note'], 9.5, False, '666666', WD_ALIGN_PARAGRAPH.CENTER, 4)

def render_comm(w, it, student):
    """심화 문항의 「개념과 풀이」 블록(교사용·학생용 공용)"""
    cm = it['commentary']; cl = clean if student else (lambda x: x)
    w.box('핵심 개념 — 이 문제에 결합된 개념', ['• ' + cl(x) for x in cm['concepts']], 'E3F0FF', '1F3F7A')
    w.box('풀이 전략', [f"{i}단계. " + cl(x) for i, x in enumerate(cm['strategy'], 1)], 'E6F4EA', '1E6B3A')
    w.box('함정 포인트', ['• ' + cl(x) for x in cm['traps']], 'FDE7E7', '8A1C1C')
    w.box(f"풀이 · 정답 {CIRC[it['answerIndex']]}", [cl(x) for x in cm['solution']], 'FFF8E1', '7A4B00')

def build_docx(U, d, path, extra_cover=None):
    w = W(); doc = w.doc; u = d['unit']
    n_st = len(d['statements']); n_sec = sum(len(t['sections']) for t in d['topics'])
    w.heading(f"모페스쿨 - {COURSE} · {u['unitNo']}단원 {u['title']}", 20, '1F3864', 2, 0)
    w.para(f"문서 단원 코드 {u['unitId']} · 성취기준 " + ', '.join(f'[{s}]' for s in u['standards']) +
           " · 구조: 개념 > 연습(O/X 지문 DB + 5지선다) > 실전(5지선다) > 심화(개념과 풀이)", 9.5, False, '666666', after=6)
    w.box('이 단원의 구성', [
        f"토픽 {len(d['topics'])}개(기존 {sum(1 for t in d['topics'] if t['status']=='기존')} · 신규 {sum(1 for t in d['topics'] if t['status']=='신규')}) · 개념 소주제 {n_sec}개 · 그림 칸 {len(d['figures'])}개",
        f"연습 O/X 지문 {n_st}개(O {sum(1 for s in d['statements'] if s['isTrue'])} · X {sum(1 for s in d['statements'] if not s['isTrue'])}) + 5지선다 연습 {len(d['practiceMc'])}문항",
        f"실전 5지선다 {len(d['exam'])}문항 (쉬움 {sum(1 for i in d['exam'] if i['difficulty']=='쉬움')} · 보통 {sum(1 for i in d['exam'] if i['difficulty']=='보통')} · 어려움 {sum(1 for i in d['exam'] if i['difficulty']=='어려움')})",
        (f"심화 5지선다 {len(d.get('advanced', []))}문항(수능형 · 문항마다 핵심 개념·풀이 전략·함정·풀이)"),
        '개념은 대화체(~야), 연습·실전·심화 문제는 시험체(~다). 캐릭터·말풍선·이름 라벨 없음. 숫자는 깨끗한 정수·간단한 소수. 수식은 Word 수식 개체로 조판했고 빼기는 진짜 −.',
        ('그림은 인포그래픽(라벨 포함 PNG)으로 채웠다. 그림 위에는 figureId·형식·칸 메모를 한 줄로 남겼다. 문제에 필요한 값은 그림 아래 자료 표가 원본이다.' if all(fig_file(f['figureId']) for f in d['figures']) else '그림은 칸(figureId + 한 줄 메모)만 남겼다. 문제에 필요한 값은 칸 아래 자료 표가 원본이다. 인포그래픽은 컨펌 후 마지막에 채운다.'),
        '서술형·단답형 문항은 쓰지 않았고, 넣을 수 있는 자리만 맨 끝 「서술형 자리」에 적었다.'], 'FFF8E1', '7A4B00')
    if u.get('intro'): w.para(u['intro'], 10.5, False, '444444', after=6)
    rows = [['토픽 ID', '구분', '이름', '소주제', '그림 칸']]
    for t in d['topics']:
        rows.append([t['topicId'], t['status'], t['name'], ', '.join(str(s['sectionNo']) for s in t['sections']),
                     ', '.join(s['figureId'] for s in t['sections'])])
    w.grid(rows, True, [2.6, 1.2, 4.2, 2.0, 7.0], size=9.5)
    if u.get('anchors'): w.box('기존 앵커와 신규 ID', u['anchors'], 'F2F2F2')

    w.heading('Ⅰ. 개념', 17, '1F3864', 4, 6)
    for t in d['topics']:
        w.heading(f"{t['topicId']} · {t['name']}  [{t['status']}]", 14, '2E5597', 6, 10)
        w.para('성취기준 ' + ', '.join(f'[{s}]' for s in t['standards']), 9.5, False, '666666', after=4)
        for s in t['sections']:
            fig = d['figures'][[f['figureId'] for f in d['figures']].index(s['figureId'])]
            w.heading(f"{s['sectionNo']}. {s['title']}", 13)
            w.box('요점', [s['point']], 'FFF3C4', '7A4B00')
            w.para('이야기', 11, True, '1F3864')
            for ln in s['story']: w.para(ln)
            for f in s['formulas']: w.formula(f)
            if s['examples']: w.box('예시 정리', ['• ' + e for e in s['examples']], 'FFFFFF')
            if s.get('remember'): w.box('꼭 기억하기', ['• ' + e for e in s['remember']], 'FFF3C4', '7A4B00')
            if s.get('examplesTable'): w.grid(s['examplesTable'], True, None, size=9.5)
            _ff = fig_file(fig['figureId'])
            if _ff:
                w.para(f"[그림 {fig['figureNo']}] {fig['figureId']} · {fig['kind']} · 칸 메모: {fig['slot']}", 9, False, '7A4B00', after=1).paragraph_format.keep_with_next = True
                w.picture(_ff, fig['title'])
            else:
                w.box(f"[그림 자리 {fig['figureNo']}] {fig['figureId']} · 인포그래픽 칸 · 4:3 · 나중에 채움(컨펌 후)",
                      [f"제목(질문형): {fig['title']}", f"형식: {fig['kind']}", f"칸 메모(한 줄): {fig['slot']}",
                       '문제 자료로 재사용: ' + (fig['usedByStatements'][0] + '~' + fig['usedByStatements'][-1].split('-')[-1] if fig['usedByStatements'] else '-') +
                       (', 실전 ' + ', '.join(f"X{next(i['examNo'] for i in d['exam'] if i['itemId']==x)}" for x in fig['usedByItems'] if x in [i['itemId'] for i in d['exam']]) if any(x in [i['itemId'] for i in d['exam']] for x in fig['usedByItems']) else '')],
                      'F7F7F7', '7A4B00', style='dashed')
            w.para(f"그림 {fig['figureNo']}. " + fig['title'], 10, True, '444444', WD_ALIGN_PARAGRAPH.CENTER, 4)
            if fig.get('table'):
                w.para(f"자료 표(그림 {fig['figureNo']}에 들어갈 값" + (f" · {fig['tableTitle']}" if fig.get('tableTitle') else '') + ')', 10, True, '444444', after=2)
                w.grid(fig['table'], True)
            w.box('그림 설명', [s['figureExplain']], 'E6F4EA', '1E6B3A')
            if s['why']: w.box('Why? 그럴까?  ' + s['why'][0], [s['why'][1]], 'E3F0FF', '1F3F7A')
            w.box('주의하기', s['caution'] if isinstance(s['caution'], list) else [s['caution']], 'FDE7E7', '8A1C1C')
            lines = []
            for q, a in s['checks']: lines += [q, '→ ' + a]
            w.box('짧은 점검', lines, 'F2F2F2')
        w.box(f"한눈에 정리 · {t['name']}", ['• ' + r for r in t['recap']], 'FFF8E1', '7A4B00')

    w.heading('Ⅱ. 연습 — O/X 지문 데이터베이스', 17, '1F3864', 10, 6)
    w.box('연습 단계의 사용법', [
        '각 묶음은 「그림 1장 + 고정 조건」이다. 같은 그림에서 나올 수 있는 지문을 여러 각도로 O/X로 익힌다.',
        'O면 이유를 확인하고, X면 바르게 고쳐 쓴 문장을 확인한다. ☆를 누르면 즐겨찾기에 담기고, 모음에서 그림별·유형별로 다시 본다.',
        '지문 한 줄의 데이터: statementId, figureId, problemTypeId, text, isTrue, correction(X일 때), reason(+ conceptRef, difficulty, kind).',
        '문제 유형: ' + ' / '.join(f"{p['problemTypeId']} {p['name']}" for p in d['problemTypes'])], 'FFF8E1', '7A4B00')
    for g in d['statementGroups']:
        fig = next(f for f in d['figures'] if f['figureId'] == g['figureId'])
        pt = next(p for p in d['problemTypes'] if p['problemTypeId'] == g['problemTypeId'])
        w.para(f"{g['figureId']} · {pt['problemTypeId']} {pt['name']}  (그림 {fig['figureNo']})", 12, True, '1F3864', after=1)
        w.para(g['condition'] if g['condition'].startswith('조건') else '조건: ' + g['condition'], 9.5, False, '666666', after=3)
        data = [['☆', '번호', '지문', 'O/X', '바르게 고쳐 쓰기', '이유']]
        for sid in g['statementIds']:
            s = next(x for x in d['statements'] if x['statementId'] == sid)
            data.append(['☆', sid.split('-')[-1], s['text'], 'O' if s['isTrue'] else 'X', s['correction'] or '—', s['reason']])
        w.grid(data, True, [0.7, 1.1, 5.6, 1.1, 4.8, 3.7], size=9.5)

    def render_item(it, tag, label):
        mat = it.get('material')
        title = f"{label} · {it['itemId']} · {it['difficulty']}" + (f" · {it['figureId']}" if it.get('figureId') else '')
        if isinstance(mat, list):
            w.para(f"{title}", 10.5, True, '1F3864', after=2); w.para('자료', 10, True, '444444', after=2); w.grid(mat, True); mat = None; title = '문제'
        elif isinstance(mat, dict):
            w.para(f"{title}", 10.5, True, '1F3864', after=2); w.para('자료(그래프)', 10, True, '444444', after=2)
            w.picture(graph_path(it), mat["alt"], 13.0, keep_next=True)
            w.para('그래프 수치: ' + ' / '.join(', '.join(r_) for r_ in mat['data']), 9, False, '777777', after=2)
            if mat.get('extraTable'): w.grid(mat['extraTable'], True)
            mat = None; title = '문제'
        lines = ([mat] if mat else []) + [it['stem']]
        if it.get('boxes'):
            lines += [f"{b['label']}. {b['text']}" for b in it['boxes']]
        lines += [f"{CIRC[i]} {o['text']}" for i, o in enumerate(it['options'])]
        w.box(title, lines, 'FFFFFF')
        rows = [['선지', '판정', '이유']]
        if it.get('boxes'):
            for b in it['boxes']: rows.append([b['label'], '○' if b['truth'] else '×', b['reason']])
        for i, o in enumerate(it['options']):
            rows.append([CIRC[i], '○' if o['isAnswer'] else '×', o['reason']])
        w.grid(rows, True, [1.2, 1.2, 14.6], size=9.5)
        w.para(f"정답 {CIRC[it['answerIndex']]}", 10, True, '1E6B3A', after=4)

    w.para('5지선다 연습 (연습 단계의 선택형)', 12, True, '1F3864', after=3)
    for it in d['practiceMc']: render_item(it, '연습', f"연습 {it['practiceNo']}")

    w.heading('Ⅲ. 실전 — 5지선다 (학교 시험 수준)', 17, '1F3864', 10, 6)
    w.box('실전 단계의 약속', ['연습 지문(ST-…)을 엮어 만든 시험 문제이다. 선지 ①~⑤마다 판정(○ = 정답 선지)과 이유를 적고, 근거 지문 번호를 붙였다.',
        '유형: 옳은 것/옳지 않은 것, 순서·짝짓기, ㄱㄴㄷ 조합, 표·그래프 자료 해석, 생활 사례 적용. 정답 위치는 앱에서 실행 시 섞는다. 이 문서는 ①~⑤가 고르게 나오도록 배치했다.'], 'FFF8E1', '7A4B00')
    for it in d['exam']: render_item(it, '실전', f"실전 {it['examNo']}")
    pos = positions(d['exam']); pp = positions(d['practiceMc'])
    dif = Counter(i['difficulty'] for i in d['exam'])
    w.box('난이도·유형 점검표', [
        f"난이도: 쉬움 {dif['쉬움']} · 보통 {dif['보통']} · 어려움 {dif['어려움']}",
        '정답 위치(실전): ' + ' / '.join(f"{CIRC[i]} {pos[i]}문항" for i in range(5)),
        '정답 위치(5지선다 연습): ' + ' / '.join(f"{CIRC[i]} {pp[i]}문항" for i in range(5)),
        '문항 → 정답: ' + ', '.join(f"{it['examNo']}번 {CIRC[it['answerIndex']]}" for it in d['exam'])], 'F2F2F2')
    if d.get('advanced'):
        w.heading('Ⅳ. 심화 — 개념과 풀이 (수능형)', 17, '1F3864', 10, 6)
        w.box('심화 단계의 약속', ['실전보다 한 단계 어려운 수능형 문항이다. 여러 개념을 한 문제에서 엮어 자료를 해석하고 계산하는 문제가 많다.',
            '문항마다 「핵심 개념(어떤 개념이 결합되었나) → 풀이 전략(단계별) → 함정 포인트 → 풀이」를 붙였다. 학생용은 문제 쪽 다음 장에 개념과 풀이를 둔다.'], 'FFF8E1', '7A4B00')
        for it in d['advanced']:
            render_item(it, '심화', f"심화 {it['advancedNo']}"); render_comm(w, it, False)
        pa = positions(d['advanced'])
        w.box('심화 점검표', ['정답 위치(심화): ' + ' / '.join(f"{CIRC[i]} {pa[i]}문항" for i in range(5)),
            '문항 → 정답: ' + ', '.join(f"{it['advancedNo']}번 {CIRC[it['answerIndex']]}" for it in d['advanced'])], 'F2F2F2')
    if d['essaySlots']:
        w.heading('Ⅴ. 서술형 자리 (아직 작성하지 않음)', 14, '1F3864', 8, 4)
        w.para('사용자 결정 전이라 문항은 쓰지 않았다. 넣는다면 아래 자리에서 `kind: essay`(또는 short)로 추가한다. 연습·실전의 기존 ID는 바꾸지 않는다.', 9.5, False, '666666', after=3)
        w.grid([['자리 ID', '위치', '아이디어 한 줄']] + [[e['slotId'], e['after'], e['idea']] for e in d['essaySlots']], True, [2.8, 4.6, 9.6], size=9.5)
    doc.save(path)


# ---------------- 학생용 (Student edition) ----------------
import subprocess, os
ID_PAT = re.compile(r'\s*\((?:ST-[A-Z]+-\d+(?:,\s*)?)+\)')
ANY_ID = re.compile(r'\b(?:ST|FG|PT|ES)-[A-Z0-9]+-?\d*\b|\b[A-Z]-[A-Z]+-\d{2}(?:-[A-Z]+\d*)?\b|\bIS2-[A-Z]+-\d{2}(?:-[A-Z]+\d*)?\b|\bH1S2-\d{2}\b')
def clean(t):
    if not isinstance(t, str): return t
    return ID_PAT.sub('', t).replace('(고시 해설)', '')
def strip_tag(stem):
    return re.sub(r'^\[[^\]]*\]\s*', '', stem)

class SW(W):
    """학생용 전용 보조: 그림 빈 칸, 답 칸, 쪽 나눔, 쪽 번호"""
    def formula_table(self, f):
        segs = f['segments']
        cells = []   # ('t', text) | ('frac', num, den) | ('sub', b, s)
        for seg in segs:
            if 't' in seg: cells.append(('t', seg['t']))
            else:
                for p in seg['m']:
                    if 'r' in p: cells.append(('t', p['r']))
                    elif 'sub' in p: cells.append(('sub', p['sub'][0], p['sub'][1]))
                    elif 'frac' in p: cells.append(('frac', parts_plain_runs(p['frac'][0]), parts_plain_runs(p['frac'][1])))
        t = self.doc.add_table(rows=1, cols=1); t.alignment = 1
        # 한 줄 표: 필요한 만큼 칸을 만든다(앞뒤 글자 칸은 이어 붙여 하나로)
        merged = []
        for c in cells:
            if c[0] in ('t', 'sub') and merged and merged[-1][0] == 'run':
                merged[-1][1].append(c)
            elif c[0] in ('t', 'sub'): merged.append(['run', [c]])
            else: merged.append(['frac', c])
        t2 = self.doc.add_table(rows=1, cols=len(merged)); t2.alignment = 1
        # 첫 번째 임시 표 제거
        t._tbl.getparent().remove(t._tbl)
        t2.autofit = False
        for j, m in enumerate(merged):
            if m[0] == 'run': wd = max(1.2, 0.36 * sum(len(c[1]) + (len(c[2]) if c[0] == 'sub' else 0) for c in m[1]) + 0.4)
            else: wd = max(len(m[1][1]), len(m[1][2])) * 0.34 + 0.8
            t2.columns[j].width = Cm(wd); t2.cell(0, j).width = Cm(wd)
        for j, m in enumerate(merged):
            cell = t2.cell(0, j); pp = cell.paragraphs[0]; pp.paragraph_format.space_after = Pt(0)
            tcPr = cell._tc.get_or_add_tcPr(); va = OxmlElement('w:vAlign'); va.set(qn('w:val'), 'center'); tcPr.append(va)
            if m[0] == 'run':
                pp.alignment = WD_ALIGN_PARAGRAPH.CENTER
                for c in m[1]:
                    if c[0] == 't': self.setfont(pp.add_run(c[1]), 11, True)
                    else:
                        self.setfont(pp.add_run(c[1]), 11, True)
                        r = pp.add_run(c[2]); self.setfont(r, 11, True); r.font.subscript = True
            else:
                num, den = m[1][1], m[1][2]
                cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
                self.setfont(cell.paragraphs[0].add_run(num), 11, True)
                # 가는 선: 분자 문단 아래 테두리
                pPr = cell.paragraphs[0]._p.get_or_add_pPr(); bd = OxmlElement('w:pBdr'); bt = OxmlElement('w:bottom')
                bt.set(qn('w:val'), 'single'); bt.set(qn('w:sz'), '6'); bt.set(qn('w:space'), '1'); bt.set(qn('w:color'), '000000'); bd.append(bt); pPr.append(bd)
                p2 = cell.add_paragraph(); p2.alignment = WD_ALIGN_PARAGRAPH.CENTER; p2.paragraph_format.space_after = Pt(0)
                self.setfont(p2.add_run(den), 11, True)
        if f.get('note'): self.para(f['note'], 9.5, False, '666666', WD_ALIGN_PARAGRAPH.CENTER, 4)
        else: self.para('', after=2)
    def pagebreak(self):
        from docx.enum.text import WD_BREAK
        p = self.doc.add_paragraph(); p.paragraph_format.space_after = Pt(0)
        p.add_run().add_break(WD_BREAK.PAGE)
    def page_break_before(self, par):
        par.paragraph_format.page_break_before = True
    def blank_box(self, height_cm=5.2):
        t = self.doc.add_table(rows=1, cols=1); self.borders(t, 'AAAAAA', 'dashed', 6)
        tr = t.rows[0]._tr; trPr = tr.get_or_add_trPr(); h = OxmlElement('w:trHeight')
        h.set(qn('w:val'), str(int(height_cm * 567))); h.set(qn('w:hRule'), 'exact'); trPr.append(h)
        trPr.append(OxmlElement('w:cantSplit'))
        c = t.cell(0, 0); self.shade(c, 'FAFAFA')
        return t
    def tall_grid(self, rows, widths, min_h_cm=1.4, size=10, header=True):
        t = self.grid(rows, header, widths, size=size)
        for i, r_ in enumerate(t.rows):
            if i == 0 and header: continue
            h = OxmlElement('w:trHeight'); h.set(qn('w:val'), str(int(min_h_cm * 567))); h.set(qn('w:hRule'), 'atLeast')
            r_._tr.get_or_add_trPr().append(h)
        return t
    def footer(self, text):
        sec = self.doc.sections[0]; fp = sec.footer.paragraphs[0]; fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
        self.setfont(fp.add_run(text + '   ·   '), 8.5, False, '888888')
        r = fp.add_run(); self.setfont(r, 8.5, False, '888888')
        for typ, txt in (('begin', None), (None, 'PAGE'), ('end', None)):
            if typ:
                e = OxmlElement('w:fldChar'); e.set(qn('w:fldCharType'), typ); r._r.append(e)
            else:
                e = OxmlElement('w:instrText'); e.set(qn('xml:space'), 'preserve'); e.text = txt; r._r.append(e)

def parts_plain_runs(ps):
    out = ''
    for p in ps:
        if 'r' in p: out += p['r']
        elif 'sub' in p: out += p['sub'][0] + p['sub'][1].translate(SUBS)
    return out

def build_student_docx(d, path, math_mode='omml'):
    w = SW(); w.math_mode = math_mode; doc = w.doc; u = d['unit']
    w.footer(f"모페스쿨 · {COURSE} · {u['unitNo']}단원 {u['title']}")
    fig_by_id = {f['figureId']: f for f in d['figures']}
    # ---- 표지 ----
    w.para(f'모페스쿨 · {COURSE}', 11, True, '2E5597', after=2)
    w.heading(f"{u['unitNo']}단원  {u['title']}", 22, '1F3864', 4, 0)
    w.para('이름 ____________________     날짜 ____________     점수 ________', 10.5, False, '444444', after=8)
    if u.get('intro'): w.para(clean(u['intro']), 10.5, False, '444444', after=8)
    w.box('이 단원의 공부 순서', ['Ⅰ 개념 — 생활 속 장면에서 출발해 뜻과 이유를 이해한다.',
        'Ⅱ 연습 — 지문이 맞는지 O/X로 판단하고, 틀린 지문은 바르게 고쳐 쓴다.',
        'Ⅲ 실전 — 5지선다 문제로 실력을 확인한다.',
        *(['Ⅳ 심화 — 수능형 문제를 풀고, 다음 쪽의 「개념과 풀이」로 어떻게 풀지 익힌다.'] if d.get('advanced') else []),
        '정답과 해설 — 맨 뒤에 모았다. 먼저 풀어 보고 확인하자.'], 'FFF8E1', '7A4B00')
    rows = [['번호', '소주제']]
    for t in d['topics']:
        for s in t['sections']: rows.append([str(s['sectionNo']), s['title']])
    w.para('차례 (개념)', 11, True, '1F3864', after=2)
    w.grid(rows, True, [1.6, 15.4], size=10)

    # ---- Ⅰ 개념 ----
    first = True
    for t in d['topics']:
        for k, s in enumerate(t['sections']):
            fig = fig_by_id[s['figureId']]
            h = w.heading(f"Ⅰ 개념 · {t['name']}", 10, '2E5597', 2, 0)
            w.page_break_before(h)
            w.heading(f"{s['sectionNo']}. {s['title']}", 15, '1F3864', 4, 2)
            w.box('요점', [clean(s['point'])], 'FFF3C4', '7A4B00')
            for ln in s['story']: w.para(clean(ln))
            for f in s['formulas']: w.formula(f)
            if s['examples']: w.box('예시 정리', ['• ' + clean(e) for e in s['examples']], 'FFFFFF')
            if s.get('remember'): w.box('꼭 기억하기', ['• ' + clean(e) for e in s['remember']], 'FFF3C4', '7A4B00')
            if s.get('examplesTable'): w.grid(s['examplesTable'], True, None, size=9.5)
            _ff = fig_file(fig['figureId'])
            if _ff: w.picture(_ff, fig['title'])
            else: w.blank_box(5.2)
            cp = w.para(f"그림 {fig['figureNo']}. {fig['title']}", 10, True, '444444', WD_ALIGN_PARAGRAPH.CENTER, 6); cp.paragraph_format.space_before = Pt(4)
            if fig.get('table'):
                w.para(f"그림 {fig['figureNo']}의 자료" + (f" ({fig['tableTitle']})" if fig.get('tableTitle') else ''), 10, True, '444444', after=2)
                w.grid(fig['table'], True, None, size=9.5)
            w.box('그림 설명', [clean(s['figureExplain'])], 'E6F4EA', '1E6B3A')
            if s['why']: w.box('Why? 그럴까?  ' + s['why'][0], [clean(s['why'][1])], 'E3F0FF', '1F3F7A')
            lines = []
            for i, (q, a) in enumerate(s['checks']):
                lines += [clean(q), '답: ______________________________________________']
            _bx = [('주의하기', [clean(x) for x in (s['caution'] if isinstance(s['caution'], list) else [s['caution']])], 'FDE7E7', '8A1C1C'),
                   ('짧은 점검', lines, 'F2F2F2', '333333')]
            if k == len(t['sections']) - 1:
                _bx.append((f"한눈에 정리 · {t['name']}", ['• ' + clean(r) for r in t['recap']], 'FFF8E1', '7A4B00'))
            w.box2(_bx)

    # ---- Ⅱ 연습 ----
    h = w.heading('Ⅱ 연습 — O/X 판단하기', 18, '1F3864', 6, 0); w.page_break_before(h)
    w.box('이렇게 풀어 보자', [
        '각 지문이 옳으면 O, 옳지 않으면 X를 쓴다.',
        'X라고 판단한 지문은 「바르게 고쳐 쓰기」 칸에 옳은 문장으로 고쳐 쓴다.',
        '다 풀면 맨 뒤 「정답과 해설」에서 맞았는지, 왜 그런지 확인한다.'], 'FFF8E1', '7A4B00')
    num = 0; ox_numbers = []
    for gi, g in enumerate(d['statementGroups'], 1):
        fig = fig_by_id[g['figureId']]
        pt = next(p for p in d['problemTypes'] if p['problemTypeId'] == g['problemTypeId'])
        hh = w.heading(f"연습 {gi}.  {pt['name']}", 12.5, '1F3864', 2, 8)
        cond = g['condition']; cond = cond[3:].lstrip(' :') if cond.startswith('조건') else cond
        w.para('조건: ' + clean(cond), 9.5, False, '555555', after=3)
        data = [['번호', '지문', 'O/X', '바르게 고쳐 쓰기']]
        nums = []
        for sid in g['statementIds']:
            s = next(x for x in d['statements'] if x['statementId'] == sid)
            num += 1; nums.append((num, s))
            data.append([str(num), clean(s['text']), '', ''])
        ox_numbers.append((gi, pt['name'], nums))
        w.tall_grid(data, [1.1, 7.4, 1.4, 7.1], min_h_cm=1.5, size=10)

    # ---- 5지선다 렌더 ----
    def render_q(it, no, answer_slot=True):
        mat = it.get('material')
        stem = strip_tag(clean(it['stem']))
        p = w.para(f"{no}. {stem}", 10.5, True, None, after=3); p.paragraph_format.keep_with_next = True
        if isinstance(mat, list):
            t = w.grid(mat, True, None, size=9.5)
            for r_ in t.rows:
                for c in r_.cells:
                    for pp in c.paragraphs: pp.paragraph_format.keep_with_next = True
        elif isinstance(mat, dict):
            pp_ = w.picture(graph_path(it), mat["alt"], 13.0, keep_next=True)
            if mat.get('extraTable'):
                t = w.grid(mat['extraTable'], True, None, size=9.5)
                for r_ in t.rows:
                    for c in r_.cells:
                        for pp in c.paragraphs: pp.paragraph_format.keep_with_next = True
        elif mat:
            lines = [x for x in clean(mat).replace('  (', '\n(').split('\n')]
            w.box('자료', lines, 'F7F7F7')
        if it.get('boxes'):
            w.box('<보기>', [f"{b['label']}. {clean(b['text'])}" for b in it['boxes']], 'FFFFFF')
        for i, o in enumerate(it['options']):
            p = w.para(f"{CIRC[i]}  {clean(o['text'])}", 10.5, False, None, after=2)
            p.paragraph_format.left_indent = Cm(0.6); p.paragraph_format.keep_with_next = (i < 4)
        p = w.para('정답 (      )', 10, True, '444444', WD_ALIGN_PARAGRAPH.RIGHT, 8)
    w.para('', after=2)
    pheading = w.heading('5지선다 확인 문제', 13, '1F3864', 4, 10)
    for i, it in enumerate(d['practiceMc'], 1): render_q(it, i)

    h = w.heading('Ⅲ 실전 — 5지선다', 18, '1F3864', 6, 0); w.page_break_before(h)
    w.para('학교 시험 수준의 문제이다. 알맞은 답을 하나 고른다.', 10, False, '555555', after=6)
    for i, it in enumerate(d['exam'], 1): render_q(it, i)

    # ---- Ⅳ 심화 ----
    if d.get('advanced'):
        h = w.heading('Ⅳ 심화 — 수능형 문제와 개념과 풀이', 18, '1F3864', 6, 0); w.page_break_before(h)
        w.para('수능형 문제이다. 한 문제 안에 여러 개념이 섞여 있다. 먼저 스스로 풀고, 다음 쪽의 「개념과 풀이」에서 어떤 개념이 쓰였고 어떤 순서로 풀며 어디서 틀리기 쉬운지 확인한다.', 10, False, '555555', after=6)
        for i, it in enumerate(d['advanced'], 1):
            if i > 1:
                h = w.heading(f"Ⅳ 심화 {i}", 10, '2E5597', 2, 0); w.page_break_before(h)
            render_q(it, i)
            h = w.heading(f"심화 {i}.  개념과 풀이", 14, '1F3864', 2, 0); w.page_break_before(h)
            render_comm(w, it, True)
    # ---- 정답과 해설 ----
    h = w.heading('정답과 해설', 18, '1F3864', 6, 0); w.page_break_before(h)
    w.heading('Ⅰ 개념 · 짧은 점검', 13, '2E5597', 2, 4)
    for t in d['topics']:
        for s in t['sections']:
            lines = []
            for q, a in s['checks']: lines += [clean(q), '→ ' + clean(a)]
            w.box(f"{s['sectionNo']}. {s['title']}", lines, 'F7F7F7')
    h = w.heading('Ⅱ 연습 · O/X', 13, '2E5597', 6, 4); w.page_break_before(h)
    for gi, nm, nums in ox_numbers:
        w.heading(f"연습 {gi}.  {nm}", 11.5, '1F3864', 2, 6)
        rows = [['번호', 'O/X', '바르게 고쳐 쓰기', '이유']]
        for n, s in nums:
            rows.append([str(n), 'O' if s['isTrue'] else 'X', clean(s['correction']) or '—', clean(s['reason'])])
        w.grid(rows, True, [1.1, 1.3, 7.3, 7.3], size=9.5)
    h = w.heading('5지선다 확인 문제 · 정답과 해설', 13, '2E5597', 6, 4); w.page_break_before(h)
    def render_ans(it, no):
        p = w.para(f"{no}번   정답 {CIRC[it['answerIndex']]}", 10.5, True, '1E6B3A', after=2); p.paragraph_format.keep_with_next = True
        rows = [['선지', '판정', '이유']]
        if it.get('boxes'):
            for b in it['boxes']: rows.append([b['label'], '○' if b['truth'] else '×', clean(b['reason'])])
        for i, o in enumerate(it['options']):
            rows.append([CIRC[i], '○' if o['isAnswer'] else '×', clean(o['reason'])])
        w.grid(rows, True, [1.2, 1.2, 14.6], size=9.5)
    for i, it in enumerate(d['practiceMc'], 1): render_ans(it, i)
    h = w.heading('Ⅲ 실전 · 정답과 해설', 13, '2E5597', 6, 4); w.page_break_before(h)
    for i, it in enumerate(d['exam'], 1): render_ans(it, i)
    w.para('', after=2)
    w.para('실전 정답 한눈에 보기:  ' + ',  '.join(f"{i}번 {CIRC[it['answerIndex']]}" for i, it in enumerate(d['exam'], 1)), 10, True, '1E6B3A', after=2)
    if d.get('advanced'):
        w.para('심화 정답 한눈에 보기(풀이는 심화 장에 있다):  ' + ',  '.join(f"{i}번 {CIRC[it['answerIndex']]}" for i, it in enumerate(d['advanced'], 1)), 10, True, '1E6B3A', after=2)
    doc.save(path)
    # 점검: 내부 ID 노출 금지
    leaked = []
    for p_ in doc.paragraphs:
        if ANY_ID.search(p_.text): leaked.append(p_.text[:60])
    for t_ in doc.tables:
        for r_ in t_.rows:
            for c_ in r_.cells:
                if ANY_ID.search(c_.text): leaked.append(c_.text[:60])
    if leaked: raise SystemExit('학생용에 내부 ID 노출: ' + str(leaked[:5]))

def make_student(d, outdir, stem):
    """학생용 docx(Word 수식) + PDF(수식은 표로 조판한 동일 레이아웃 판) 생성"""
    docx_path = f'{outdir}/{stem}_학생용.docx'
    build_student_docx(d, docx_path, 'omml')
    tmp = f'{outdir}/_pdfsrc_{stem}.docx'
    build_student_docx(d, tmp, 'table')
    r = subprocess.run(['soffice', '--headless', '--convert-to', 'pdf', '--outdir', outdir, tmp], capture_output=True, text=True, timeout=300)
    pdf_tmp = f'{outdir}/_pdfsrc_{stem}.pdf'
    if os.path.exists(pdf_tmp):
        os.replace(pdf_tmp, f'{outdir}/{stem}_학생용.pdf')
    os.remove(tmp)
    return docx_path

def run(U, d, outdir, docx_name, json_name):
    for f_ in d['figures']:
        a_ = fig_asset(f_['figureId'])
        if fig_file(f_['figureId']):
            f_['assetId'] = a_
            f_['imageFile'] = f'infographics/{a_}.png'
            f_['imageWebp'] = f'infographics/webp/{a_}.webp'
            if not a_.startswith('FG-TH-0') or a_ in ('FG-TH-04_v2', 'FG-TH-05_v3'):
                f_['imageBase'] = f'infographics/base/{a_}.webp'
                f_['imageLabels'] = f'infographics/labels/{a_}.json'
    global GRAPH_DIR
    GRAPH_DIR = f'{outdir}/graphs'; os.makedirs(GRAPH_DIR, exist_ok=True)
    for it_ in d['exam'] + d['practiceMc'] + d.get('advanced', []):
        if isinstance(it_.get('material'), dict): render_graph(it_['material']['graph'], graph_path(it_))
    errs, warns = validate(U, d)
    for w_ in warns: print('WARN', w_)
    if errs:
        for e in errs: print('ERR', e)
        raise SystemExit(f'검증 오류 {len(errs)}건')
    build_docx(U, d, f'{outdir}/{docx_name}')
    make_student(d, outdir, docx_name[:-5])
    with open(f'{outdir}/{json_name}', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, ensure_ascii=False, indent=2); f.write('\n')
    st = d['statements']
    print('saved', docx_name, json_name)
    print('topics', len(d['topics']), 'sections', sum(len(t['sections']) for t in d['topics']), 'figures', len(d['figures']),
          'statements', len(st), 'O', sum(s['isTrue'] for s in st), 'X', sum(not s['isTrue'] for s in st),
          'practiceMc', len(d['practiceMc']), 'exam', len(d['exam']), 'advanced', len(d.get('advanced', [])))
    print('exam pos', positions(d['exam']), 'practice pos', positions(d['practiceMc']), 'advanced pos', positions(d.get('advanced', [])))
    print('exam diff', Counter(i['difficulty'] for i in d['exam']))

# ---------------- Phase 3 보조: 수치 선지 정렬, 정답 위치 일괄 지정 ----------------
def numsort(spec):
    """수치를 담은 custom 선지를 값 순서(오름차순)로 고정한다. 정답 위치는 정렬 결과로 정해진다."""
    k = lambda o: (float(re.search(r'\d+(?:\.\d+)?', o[0]).group()), o[0])
    spec['opts'] = sorted(spec['opts'], key=k); spec['fixed'] = True
    return spec

def apply_pos(specs, plist):
    """plist 길이 = specs 길이. None 이거나 fixed 인 항목은 건너뛴다."""
    assert len(plist) == len(specs)
    for sp, p in zip(specs, plist):
        if p is not None and not sp.get('fixed'): sp['pos'] = p
