# -*- coding: utf-8 -*-
"""검수 1단계: labels 문자열을 원고(json·docx)와 대조하고, 반응식의 원자·전하 균형을 계산한다."""
import json, re, sys, zipfile, unicodedata, os
sys.path.insert(0, os.path.dirname(__file__))
FID = os.environ.get('MAPID', 'FG-H1S2-02-MAP')   # FG-H1S2-02-MAP(본 원고 기준) | FG-IRDA-MAP(심화 파일 기준)
IS_ADV = FID == 'FG-IRDA-MAP'
D = '/workspace/h1s2/concept_map'
SRC = '/workspace/h1s2/out2b'
lab = json.load(open(f'{D}/labels/{FID}.json', encoding='utf8'))
H = lab['canvas'][1]

def docx_text(p):
    z = zipfile.ZipFile(p); x = z.read('word/document.xml').decode('utf8')
    x = re.sub(r'</w:p>', '\n', x)
    return re.sub(r'<[^>]+>', '', x)
corpus_raw = open(f'{SRC}/고1통합과학2_U02_data.json', encoding='utf8').read()
corpus_raw = json.dumps(json.loads(corpus_raw), ensure_ascii=False)
docs = [docx_text(f'{SRC}/고1통합과학2_U02_산화와_환원.docx'), docx_text(f'{SRC}/고1통합과학2_U02_산화와_환원_학생용.docx')]
SUBS = dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789'))
PLAIN = {**dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789')), **dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻', '0123456789+-'))}
def norm(s):
    s = unicodedata.normalize('NFC', s)
    s = ''.join(PLAIN.get(c, c) for c in s).replace('−', '-').replace('–', '-')
    return re.sub(r'[\s\u00a0]+', '', s)
CJ = norm(corpus_raw); CD = [norm(d) for d in docs]
# 심화학습 파일(고1통합과학2_U02_심화_산화수로_보는_산화환원) — 개념도의 '심화: 산화수로 보면' 칸은 이 파일을 기준으로 대조한다
ADV = '/workspace/h1s2/advanced'; ASTEM = '고1통합과학2_U02_심화_산화수로_보는_산화환원'
if IS_ADV:
    CA = norm(json.dumps(json.load(open(f'{ADV}/{ASTEM}_data.json', encoding='utf8')), ensure_ascii=False))
    CAD = [norm(docx_text(f'{ADV}/{ASTEM}.docx')), norm(docx_text(f'{ADV}/{ASTEM}_학생용.docx'))]
else:
    CA = ''; CAD = ['', '']   # 본 개념도는 본 원고만 기준(심화 파일은 대조에 쓰지 않음)
ALL = CJ + '|' + CA + '|' + '|'.join(CD) + '|' + '|'.join(CAD)
def where(piece):
    n = norm(piece); m = n in CJ or any(n in d for d in CD); a = n in CA or any(n in d for d in CAD)
    return 'both' if m and a else 'main' if m else 'adv' if a else 'none'

def in_src(piece):
    n = norm(piece)
    return (n in CJ or n in CA, [(n in d) or (n in e) for d, e in zip(CD, CAD)])

# ---- 반응식 균형
def parse_formula(f):
    """'Fe₂O₃', 'Cu²⁺', 'SO₄²⁻' → (원자수 dict, 전하)"""
    m = re.fullmatch(r'((?:[A-Z][a-z]?[₀-₉]*)+)([⁰¹²³⁴⁵⁶⁷⁸⁹]*)([⁺⁻]?)', f)
    if not m: raise ValueError(f)
    atoms = {}
    for el, sub in re.findall(r'([A-Z][a-z]?)([₀-₉]*)', m.group(1)):
        n = int(''.join(SUBS[c] for c in sub)) if sub else 1
        atoms[el] = atoms.get(el, 0) + n
    ch = 0
    if m.group(3):
        sup = m.group(2); mag = int(''.join('0123456789'['⁰¹²³⁴⁵⁶⁷⁸⁹'.index(c)] for c in sup)) if sup else 1
        ch = mag if m.group(3) == '⁺' else -mag
    return atoms, ch
# '²'는 U+00B2, '³' U+00B3, '¹' U+00B9 (⁰⁴-⁹와 코드 범위가 다름) → 매핑 보정
SUPMAP = {'⁰':0,'¹':1,'²':2,'³':3,'⁴':4,'⁵':5,'⁶':6,'⁷':7,'⁸':8,'⁹':9}
def parse_formula(f):
    m = re.fullmatch(r'((?:[A-Z][a-z]?[₀-₉]*)+)([⁰¹²³⁴⁵⁶⁷⁸⁹]*)([⁺⁻]?)', f)
    if not m: raise ValueError(f)
    atoms = {}
    for el, sub in re.findall(r'([A-Z][a-z]?)([₀-₉]*)', m.group(1)):
        n = int(''.join(SUBS[c] for c in sub)) if sub else 1
        atoms[el] = atoms.get(el, 0) + n
    ch = 0
    if m.group(3):
        mag = int(''.join(str(SUPMAP[c]) for c in m.group(2))) if m.group(2) else 1
        ch = mag if m.group(3) == '⁺' else -mag
    return atoms, ch
def side(s):
    tot = {}; q = 0
    for term in s.split(' + '):
        term = term.strip()
        m = re.fullmatch(r'(\d*)(.+)', term); k = int(m.group(1)) if m.group(1) else 1
        a, c = parse_formula(m.group(2))
        for el, n in a.items(): tot[el] = tot.get(el, 0) + n*k
        q += c*k
    return tot, q
def balance(eq):
    L, R = eq.split('→')
    a, qa = side(L.strip()); b, qb = side(R.strip())
    return a == b and qa == qb, a, qa, b, qb

if __name__ == '__main__':
    out = []; notfound = []; eqs = []
    for i, l in enumerate(lab['labels']):
        t = l['text']
        assert l['size']*H >= 31.99, (t, l['size']*H)
        for line in t.split('\n'):
            line0 = line
            core = re.sub(r'\([^)]*\)$', '', line.split(':  ')[0] if ('산화제' in line and '→' in line) else line).strip()   # 끝 괄호·역할 설명 제거
            if '→' in core and re.search(r'[A-Z]', core) and ' + ' in core or re.fullmatch(r'[^ ]+ → [^ ]+', core.strip()) and re.search(r'[A-Z]', core):
                eqs.append(core)
    # 1) 원고 용어·식 대조
    res = []
    for l in lab['labels']:
        for line in l['text'].split('\n'):
            parts = [p for p in re.split(r'[,:()=→+·×—]', line)]
            parts = [p.strip() for p in parts if p.strip()]
            full_j, full_d = in_src(line)
            res.append((line, full_j, full_d[0], full_d[1]))
    json.dump([(a, b, c, d) for a, b, c, d in res], open(f'{D}/qa/{FID}_term_check_raw.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
    print('라벨', len(lab['labels']), '줄', len(res))
    nf = [r for r in res if not (r[1] or r[2])]
    print('원고에 줄 전체가 그대로 있는 것:', len(res)-len(nf), ' / 없는 것(조각 대조 필요):', len(nf))
    # 조각 대조: 한글 어절과 화학식 토큰
    TOK = re.compile(r'[A-Za-z][A-Za-z₀-₉⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻]*|[가-힣]+(?:[·][가-힣]+)*|\d+')
    miss = {}
    for line, *_ in nf:
        for tkn in TOK.findall(line):
            if tkn.isdigit(): continue
            ok = norm(tkn) in ALL
            # 조사가 붙은 어절은 어간만 대조 (예: 'Mg는' 'Cu²⁺이')
            if not ok:
                m = re.fullmatch(r'([A-Za-z₀-₉⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻]+)([가-힣]*)', tkn)
                if m and norm(m.group(1)) in ALL and (norm(tkn) in ALL or norm(m.group(1)+m.group(2)[:1]) in ALL): ok = True
            if not ok: miss.setdefault(tkn, []).append(line)
    print('원고에서 그대로 찾지 못한 낱말/식 조각:', len(miss))
    for k, v in miss.items(): print('  ', k, '←', v[0])
    # 2) 반응식 균형
    print('\n반응식 균형 계산')
    seen = set()
    for e in eqs:
        if e in seen: continue
        seen.add(e)
        try:
            ok, a, qa, b, qb = balance(e)
            ing = in_src(e)
            half = (not ok) and ('→' in e) and qb-qa > 0 and a == b
            print(('OK ' if ok else ('반쪽(전자 %d개 잃음) ' % (qb-qa) if half else 'XX ')), e, '| 원자', a, '전하', qa, '→', qb, '| 원고 json:', ing[0], 'docx:', ing[1])
        except Exception as ex:
            print('?? 해석 불가', e, ex)

    # 3) 산화수 계산·증감·균형 검사 (프로그램) — 심화 개념도에서만
    if not IS_ADV:
        cnt = {}
        for l in lab['labels']:
            for line in l['text'].split('\n'): cnt[where(line)] = cnt.get(where(line), 0) + 1
        print('전체 줄 출처 분포:', cnt); sys.exit(0)
    print('\n심화 개념도 산화수 계산')
    def ox(formula, target, charge=0):
        a, _ = parse_formula(formula)
        n_t = a[target]; rest = charge - (-2*a.get('O', 0) if target != 'O' else 0) - (1*a.get('H', 0) if target != 'H' else 0)
        return rest, n_t           # (대상 원자 전체 합, 원자 수)
    chk = []
    for f, el, exp_sum, exp_n, claim in [('CO₂', 'C', 4, 1, 'CO₂의 C +4'), ('CH₄', 'C', -4, 1, 'CH₄의 C −4'), ('C₆H₁₂O₆', 'C', 0, 6, '포도당의 C 평균 0'),
                                         ('Fe₂O₃', 'Fe', 6, 2, 'Fe₂O₃의 Fe +3'), ('CO', 'C', 2, 1, 'CO의 C +2')]:
        tot, n = ox(f, el); chk.append((claim, tot == exp_sum and n == exp_n, f'{el} 합 {tot}, {n}개 → 평균 {tot/n:+g}'))
    # CH₄ + 2O₂ → CO₂ + 2H₂O : C −4 → +4 (+8), O 4개 0 → −2 (−8)
    chk.append(('CH₄ 연소 증가 8 = 감소 8', (4-(-4)) == 4*(0-(-2)), 'C +8, O 4개 × 2 = 8'))
    # 광합성: C 6개 +4 → 0 (−24), O₂ 12개 −2 → 0 (+24)
    chk.append(('광합성 C 감소 24 = O 증가 24', 6*(4-0) == 12*(0-(-2)), '4 × 6 = 24, 2 × 12 = 24'))
    chk.append(('Fe₂O₃ + 3CO: Fe 감소 6 = C 증가 6', 2*(3-0) == 3*(4-2), '3 × 2 = 6, 2 × 3 = 6'))
    chk.append(('전기 음성도 O > C > H (폴링 3.44 > 2.55 > 2.20)', 3.44 > 2.55 > 2.20, '표준값'))
    for claim, ok, det in chk: print(('OK ' if ok else 'XX '), claim, '|', det)
    assert all(ok for _, ok, _ in chk)
    # 심화 칸 줄의 출처 분류
    print('\n심화 칸 줄별 출처(main=본 원고, adv=심화 파일, both, none=조각 대조)')
    y0 = [l for l in lab['labels'] if l['y']*H > 3300 and l['y']*H < 3300+900]
    cnt = {}
    for l in lab['labels']:
        for line in l['text'].split('\n'): cnt[where(line)] = cnt.get(where(line), 0) + 1
    print('전체 줄 출처 분포:', cnt)
