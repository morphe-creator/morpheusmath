# -*- coding: utf-8 -*-
"""중1 과학 단원 빌더: 데이터(파이썬) -> 검증 -> docx + json. (Phase 1)"""
import json, re, sys
from collections import Counter, OrderedDict
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement, parse_xml

CIRC = "①②③④⑤"
DIFFS = {'쉬': '쉬움', '보': '보통', '어': '어려움'}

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
                why=None, formulas=None, tables=None, examples_table=None):
        self.sec_no += 1; self.fig_no += 1
        fig = OrderedDict(figureId=figure['id'], figureNo=self.fig_no, title=figure['title'], kind=figure['kind'],
                          slot=figure['slot'], table=figure.get('table'), tableTitle=figure.get('tableTitle'))
        self.figures[fig['figureId']] = fig
        sec = OrderedDict(sectionNo=self.sec_no, conceptRef=f"{t['topicId']}-T#{self.sec_no}", title=title,
                          point=point, story=story, examples=examples, examplesTable=examples_table,
                          formulas=formulas or [], figureId=fig['figureId'], figureExplain=fig_explain,
                          why=why, caution=caution, checks=checks)
        t['sections'].append(sec); return sec
    def pt(self, pid, name, topic_id):
        self.pts[pid] = OrderedDict(problemTypeId=pid, name=name, topicId=topic_id)
    def group(self, fig_id, pt_id, cond, rows):
        """rows: (text, 'O'/'X', correction, reason, diff) ; 번호는 자동"""
        fam = fig_id.split('-')[1]; fno = int(fig_id.split('-')[2])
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
    def stmts(self):
        return [s for g in self.groups for s in g[3]]
    def sid(self, ref):
        r = ref.rstrip('c')
        return self.keymap[r]
    def sget(self, ref):
        sid = self.sid(ref)
        return next(s for s in self.stmts() if s['statementId'] == sid)

# ---------------- 선택형 (연습 MC / 실전) ----------------
def mk_item(U, spec, prefix, seqmap):
    """spec dict: topic, diff, fig, stem, material(str|table list), kind(single|combo|custom), ask, ... -> item dict"""
    topic = spec['topic']; seqmap[topic] += 1
    iid = f"{topic}-{prefix}{seqmap[topic]}"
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
            s = U.sget(ref); usecor = ref.endswith('c')
            boxes.append(OrderedDict(label=lab, text=(s['correction'] if usecor else s['text']),
                                     truth=(True if usecor else s['isTrue']), reason=f"{s['reason']} ({s['statementId']})",
                                     basis=[s['statementId']], basisForm=('correction' if usecor else 'text')))
        truth = {b['label'] for b in boxes if b['truth']}
        for o in spec['opts']:
            labs = {x.strip() for x in o.split(',')}
            ok = (labs == truth)
            if ok: why = '옳은 것(' + ', '.join(sorted(truth)) + ')만 모두 포함한 선지이다.'
            else:
                miss = sorted(truth - labs); extra = sorted(labs - truth); w = []
                if miss: w.append('옳은 보기 ' + ', '.join(miss) + '이 빠졌다')
                if extra: w.append('옳지 않은 보기 ' + ', '.join(extra) + '이 포함되었다')
                why = '; '.join(w) + '.'
            opts.append(OrderedDict(text=o, isAnswer=ok, reason=why, basis=[], basisForm='combo', truthOfOption=ok))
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
                     stage=('exam' if prefix == 'X' else 'practice'))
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
    for it in d['practiceMc'] + d['exam']:
        if len(it['options']) != 5: errs.append(f"{it['itemId']}: 선지 {len(it['options'])}개")
        if sum(o['isAnswer'] for o in it['options']) != 1: errs.append(f"{it['itemId']}: 정답 개수 오류")
        if it['form'] == 'single':
            for o in it['options']:
                if it['askType'] == 'true':
                    if o['isAnswer'] != o['truthOfOption']: errs.append(f"{it['itemId']}: 옳은 것 문항 정오 불일치 '{o['text'][:20]}'")
                else:
                    if o['isAnswer'] == o['truthOfOption']: errs.append(f"{it['itemId']}: 옳지 않은 것 문항 정오 불일치 '{o['text'][:20]}'")
        if len({o['text'] for o in it['options']}) != 5: errs.append(f"{it['itemId']}: 선지 문구 중복")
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
def finalize(U, practice_specs, exam_specs, essay):
    practice = add_items(U, practice_specs, 'PM')
    exam = add_items(U, exam_specs, 'X')
    for i, it in enumerate(exam, 1): it['examNo'] = i
    for i, it in enumerate(practice, 1): it['practiceNo'] = i
    # 그림 사용처
    for f in U.figures.values():
        f['usedByStatements'] = [s['statementId'] for s in U.stmts() if s['figureId'] == f['figureId']]
        f['usedByItems'] = [it['itemId'] for it in practice + exam if it['figureId'] == f['figureId']]
    d = OrderedDict(schemaVersion='1.0', unit=U.d, topics=U.topics, figures=list(U.figures.values()),
                    problemTypes=list(U.pts.values()),
                    statementGroups=[OrderedDict(figureId=g[0], problemTypeId=g[1], condition=g[2],
                                                 statementIds=[s['statementId'] for s in g[3]]) for g in U.groups],
                    statements=U.stmts(), practiceMc=practice, exam=exam, essaySlots=essay)
    return d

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
    def box(self, label, lines, fill, labcolor='333333', style='single'):
        t = self.doc.add_table(rows=1, cols=1); self.borders(t, 'BBBBBB', style); c = t.cell(0, 0); self.shade(c, fill)
        trPr = t.rows[0]._tr.get_or_add_trPr(); cs = OxmlElement('w:cantSplit'); trPr.append(cs)
        c.paragraphs[0].paragraph_format.space_after = Pt(2)
        self.setfont(c.paragraphs[0].add_run(label), 10.5, True, labcolor)
        for ln in lines:
            p = c.add_paragraph(); p.paragraph_format.space_after = Pt(2); p.paragraph_format.line_spacing = 1.3
            self.setfont(p.add_run(ln), 10.5)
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
    def formula(self, f):
        p = self.doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_after = Pt(4)
        for seg in f['segments']:
            if 't' in seg: self.setfont(p.add_run(seg['t']), 11, True)
            else: p._p.append(parse_xml(f'<m:oMath {M_NS}>{parts_omml(seg["m"])}</m:oMath>'))
        if f.get('note'): self.para(f['note'], 9.5, False, '666666', WD_ALIGN_PARAGRAPH.CENTER, 4)

def build_docx(U, d, path, extra_cover=None):
    w = W(); doc = w.doc; u = d['unit']
    n_st = len(d['statements']); n_sec = sum(len(t['sections']) for t in d['topics'])
    w.heading(f"모페스쿨 - 중1 과학 · {u['unitNo']}단원 {u['title']}", 20, '1F3864', 2, 0)
    w.para(f"문서 단원 코드 {u['unitId']} · 성취기준 " + ', '.join(f'[{s}]' for s in u['standards']) +
           " · 구조: 개념 > 연습(O/X 지문 DB + 5지선다) > 실전(5지선다)", 9.5, False, '666666', after=6)
    w.box('이 단원의 구성', [
        f"토픽 {len(d['topics'])}개(기존 {sum(1 for t in d['topics'] if t['status']=='기존')} · 신규 {sum(1 for t in d['topics'] if t['status']=='신규')}) · 개념 소주제 {n_sec}개 · 그림 칸 {len(d['figures'])}개",
        f"연습 O/X 지문 {n_st}개(O {sum(1 for s in d['statements'] if s['isTrue'])} · X {sum(1 for s in d['statements'] if not s['isTrue'])}) + 5지선다 연습 {len(d['practiceMc'])}문항",
        f"실전 5지선다 {len(d['exam'])}문항 (쉬움 {sum(1 for i in d['exam'] if i['difficulty']=='쉬움')} · 보통 {sum(1 for i in d['exam'] if i['difficulty']=='보통')} · 어려움 {sum(1 for i in d['exam'] if i['difficulty']=='어려움')})",
        '개념은 대화체(~야), 연습·실전은 시험체(~다). 캐릭터·말풍선·이름 라벨 없음. 숫자는 깨끗한 정수·간단한 소수. 수식은 Word 수식 개체로 조판했고 빼기는 진짜 −.',
        '그림은 칸(figureId + 한 줄 메모)만 남겼다. 문제에 필요한 값은 칸 아래 자료 표가 원본이다. 인포그래픽은 컨펌 후 마지막에 채운다.',
        '서술형·단답형은 아직 없다(사용자 미정). 넣을 수 있는 자리는 맨 끝 「서술형 자리」에 적었다.'], 'FFF8E1', '7A4B00')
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
            if s.get('examplesTable'): w.grid(s['examplesTable'], True, None, size=9.5)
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

    w.heading('Ⅲ. 실전 — 5지선다 (형성평가 수준)', 17, '1F3864', 10, 6)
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
    if d['essaySlots']:
        w.heading('Ⅳ. 서술형 자리 (아직 작성하지 않음)', 14, '1F3864', 8, 4)
        w.para('사용자 결정 전이라 문항은 쓰지 않았다. 넣는다면 아래 자리에서 `kind: essay`(또는 short)로 추가한다. 연습·실전의 기존 ID는 바꾸지 않는다.', 9.5, False, '666666', after=3)
        w.grid([['자리 ID', '위치', '아이디어 한 줄']] + [[e['slotId'], e['after'], e['idea']] for e in d['essaySlots']], True, [2.8, 4.6, 9.6], size=9.5)
    doc.save(path)

def run(U, d, outdir, docx_name, json_name):
    errs, warns = validate(U, d)
    for w_ in warns: print('WARN', w_)
    if errs:
        for e in errs: print('ERR', e)
        raise SystemExit(f'검증 오류 {len(errs)}건')
    build_docx(U, d, f'{outdir}/{docx_name}')
    with open(f'{outdir}/{json_name}', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, ensure_ascii=False, indent=2); f.write('\n')
    st = d['statements']
    print('saved', docx_name, json_name)
    print('topics', len(d['topics']), 'sections', sum(len(t['sections']) for t in d['topics']), 'figures', len(d['figures']),
          'statements', len(st), 'O', sum(s['isTrue'] for s in st), 'X', sum(not s['isTrue'] for s in st),
          'practiceMc', len(d['practiceMc']), 'exam', len(d['exam']))
    print('exam pos', positions(d['exam']), 'practice pos', positions(d['practiceMc']))
    print('exam diff', Counter(i['difficulty'] for i in d['exam']))
