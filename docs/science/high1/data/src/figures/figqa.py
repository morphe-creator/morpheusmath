# -*- coding: utf-8 -*-
"""그림 검수(단원별).  사용: python3 figqa.py U01 [step1|step2]
 1단계: 라벨 ↔ 원고(json·docx) 대조 + 반응식 원자·전하 균형 + 숫자 계산
 2단계: tesseract OCR (라벨별 크롭 + 페이지 전체) + base 침범·글자 겹침·가장자리 픽셀 검사"""
import json, re, sys, os, glob, zipfile, unicodedata, subprocess, difflib
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageOps, ImageColor
sys.path.insert(0, '/workspace/h1s2/concept_map/src')
from maplib import label_boxes, W, font as _f
UNIT = sys.argv[1]; STEP = sys.argv[2] if len(sys.argv) > 2 else 'all'
SRCDIR = {'U01': 'out1b', 'U02': 'out2b', 'U03': 'out3b', 'U04': 'out4', 'U05': 'out5', 'U06': 'out6', 'U07': 'out7'}[UNIT]
SD = f'/workspace/h1s2/{SRCDIR}'; FD = f'/workspace/h1s2/figures/{UNIT}'
os.makedirs(f'{FD}/qa', exist_ok=True)
IDS = json.load(open(f'/workspace/h1s2/figures/src/ids_{UNIT}.json')); FIDS = list(IDS.values())
PLAIN = {**dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789')), **dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻', '0123456789+-'))}
def norm(s):
    s = unicodedata.normalize('NFC', s); s = ''.join(PLAIN.get(c, c) for c in s).replace('−', '-').replace('–', '-')
    return re.sub(r'[\s\u00a0]+', '', s)
def docx_text(p):
    x = zipfile.ZipFile(p).read('word/document.xml').decode('utf8'); return re.sub(r'<[^>]+>', '', re.sub(r'</w:p>', '\n', x))
def corpus():
    js = glob.glob(f'{SD}/*_data.json')[0]
    # 백업(.bak)이 있으면 원본(그림 연결 전) 원고를 기준으로 삼는다
    bak = sorted(glob.glob(js + '.bak_*')); js = bak[0] if bak else js
    parts = [json.dumps(json.load(open(js, encoding='utf8')), ensure_ascii=False)]
    for d in glob.glob(f'{SD}/*.docx'): parts.append(docx_text(d))
    parts.append(json.dumps(json.load(open('/workspace/h1s2/figures/src/fig_specs.json', encoding='utf8')), ensure_ascii=False))
    return norm('|'.join(parts))

# ---------------- 화학식 파서 (괄호 지원) ----------------
SUBS = dict(zip('₀₁₂₃₄₅₆₇₈₉', range(10))); SUPS = dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹', range(10)))
def parse(f):
    pos = [0]
    def grp():
        tot = {}
        while pos[0] < len(f):
            ch = f[pos[0]]
            if ch == '(':
                pos[0] += 1; g = grp(); assert f[pos[0]] == ')'; pos[0] += 1; n = num()
                for k, v in g.items(): tot[k] = tot.get(k, 0) + v*n
            elif ch == ')': break
            elif ch.isupper():
                el = ch; pos[0] += 1
                if pos[0] < len(f) and f[pos[0]].islower(): el += f[pos[0]]; pos[0] += 1
                n = num(); tot[el] = tot.get(el, 0) + n
            else: raise ValueError(f)
        return tot
    def num():
        s = ''
        while pos[0] < len(f) and f[pos[0]] in SUBS: s += str(SUBS[f[pos[0]]]); pos[0] += 1
        return int(s) if s else 1
    m = re.fullmatch(r'(.*?)([⁰¹²³⁴⁵⁶⁷⁸⁹]*)([⁺⁻]?)', f); body, mag, sg = m.groups()
    f = body; a = grp(); assert pos[0] == len(f), f
    q = 0
    if sg: q = (int(''.join(str(SUPS[c]) for c in mag)) if mag else 1) * (1 if sg == '⁺' else -1)
    return a, q
def side(s):
    tot = {}; q = 0
    for term in s.split(' + '):
        m = re.fullmatch(r'(\d*)(.+)', term.strip()); k = int(m.group(1)) if m.group(1) else 1
        a, c = parse(m.group(2))
        for el, n in a.items(): tot[el] = tot.get(el, 0) + n*k
        q += c*k
    return tot, q
def check_eq(e):
    L, R = e.split('→'); a, qa = side(L.strip()); b, qb = side(R.strip())
    if a == b and qa == qb: return 'OK 균형(원자·전하)'
    if a == b: return f'반쪽 반응식(원자 균형, 전하 {qa:+d}→{qb:+d}, 전자 생략 표기)'
    return '반응식 아님(변화 표기) — 원자 수 불일치: ' + str(a) + ' → ' + str(b)

def labels(fid): return json.load(open(f'{FD}/labels/{fid}.json', encoding='utf8'))

def step1():
    C = corpus(); out = []; nf_all = {}
    for fid in FIDS:
        lab = labels(fid); H = lab['canvas'][1]
        rows = []
        for l in lab['labels']:
            assert l['size']*H >= 31.99, (fid, l['text'], l['size']*H)
            t = l['text']
            for ch in t:
                assert ch not in '\u2013\u2010', (fid, t)           # 하이픈·엔대시 대신 진짜 빼기
            ok = norm(t) in C or all(norm(p) in C for p in t.split('\n') if p.strip()) and norm(t.replace('\n', '')) in C
            rows.append((t, ok))
        nf = [t for t, ok in rows if not ok]
        out.append(f'## {fid}  라벨 {len(rows)}개 — 원고에 그대로 있음 {len(rows)-len(nf)}개 / 원고 문구 아님(그림 보조·요약 문구) {len(nf)}개')
        for t in nf:
            lines = [p for p in t.split('\n') if p.strip()]
            lk = [norm(p) in C for p in lines]
            toks = [k for k in re.findall(r'[A-Za-z0-9₀-₉⁰-⁹⁺⁻]+|[가-힣]+', t) if norm(k) not in C and not k.isdigit()]
            tail = ' → 줄 단위 일치 %s; 원고에 없는 낱말 %s' % (lk, toks if toks else '없음(모든 낱말이 원고에 있음)')
            out.append(f'   · {t!r}{tail}')
        nf_all[fid] = nf
        eqs = [t.replace('\n', ' ') for t, _ in rows if '→' in t and re.search(r'[A-Z]', t)]
        for e in dict.fromkeys(re.sub(r' \([^)]*[가-힣][^)]*\)', '', x) for x in eqs):
            try: out.append(f'   [식] {e}  →  {check_eq(e)}')
            except Exception as ex: out.append(f'   [식] {e}  →  해석 불가({ex}) — 눈으로 확인')
    txt = '\n'.join(out); open(f'{FD}/qa/step1_manuscript_and_equations.txt', 'w', encoding='utf8').write(txt); print(txt)

env = dict(os.environ, LD_LIBRARY_PATH='/workspace/tess_local/root/usr/lib/x86_64-linux-gnu', TESSDATA_PREFIX='/workspace/tess_local/root/usr/share/tesseract-ocr/5/tessdata', OMP_THREAD_LIMIT='1')
TESS = '/workspace/tess_local/root/usr/bin/tesseract'
def nz(s):
    s = ''.join(PLAIN.get(c, c) for c in unicodedata.normalize('NFC', s)).replace('→', '').replace('−', '-').replace('–', '-').replace('℃', 'C').replace('°C', 'C')
    return re.sub(r'[^0-9A-Za-z가-힣=+]', '', s)
def ocr(img, psm, tag):
    p = f'/tmp/_o_{tag}.png'; img.save(p)
    return subprocess.run([TESS, p, 'stdout', '-l', 'kor+eng', '--psm', str(psm)], capture_output=True, text=True, env=env).stdout.strip()

def step2_fig(fid):
    lab = labels(fid); H = lab['canvas'][1]
    full = Image.open(f'{FD}/{fid}.png').convert('RGB'); base = Image.open(f'{FD}/base/{fid}.webp').convert('RGB').resize((W, H), Image.LANCZOS)
    rows = []; boxes = []
    for i, t0 in enumerate(lab['labels']):
        t = dict(s=t0['text'], x=t0['x']*W, y=t0['y']*H, size=t0['size']*H, ha=t0['ha'], va=t0['va'], bold=t0['bold'])
        for ln, x0, y0, x1, y1, bl in label_boxes(t, H):
            boxes.append((ln, x0, y0, x1, y1))
            crop = full.crop((int(x0)-14, int(y0)-8, int(x1)+14, int(y1)+8)); arr = np.asarray(crop).astype(int)
            tc = np.array(ImageColor.getrgb(t0['color'])); m = np.abs(arr-tc).max(axis=2) < 90
            bw = Image.fromarray(np.where(m, 0, 255).astype('uint8')).resize((crop.width*3, crop.height*3), Image.LANCZOS); bw = ImageOps.expand(bw, border=30, fill=255)
            g = crop.resize((crop.width*3, crop.height*3), Image.LANCZOS).convert('L'); g = ImageOps.expand(g, border=30, fill=int(np.median(np.asarray(g)[:3])))
            exp = nz(ln); cands = [ocr(bw, 7, fid+'a'), ocr(g, 7, fid+'a')]
            best = max(cands, key=lambda c: difflib.SequenceMatcher(None, nz(c), exp).ratio()); r = difflib.SequenceMatcher(None, nz(best), exp).ratio()
            if r < 0.85:
                cands += [ocr(bw, 13, fid+'a'), ocr(g, 13, fid+'a')]
                best = max(cands, key=lambda c: difflib.SequenceMatcher(None, nz(c), exp).ratio()); r = difflib.SequenceMatcher(None, nz(best), exp).ratio()
            rows.append((ln, best.replace('\n', ' '), round(r, 3)))
    pg = '\n'.join(ocr(full, p, fid+'p') for p in (11, 6)); open(f'{FD}/qa/{fid}_ocr_page.txt', 'w', encoding='utf8').write(pg)
    b = np.asarray(base).astype(int); issues = []
    for (ln, x0, y0, x1, y1) in boxes:
        if x0 < 10 or x1 > W-10 or y0 < 6 or y1 > H-6: issues.append(('가장자리', ln))
        reg = b[max(int(y0)+3, 0):int(y1)-3, max(int(x0)+2, 0):int(x1)-2].reshape(-1, 3)
        if reg.size == 0: continue
        med = np.median(reg, axis=0); frac = (np.abs(reg-med).max(axis=1) > 40).mean()
        if frac > 0.02: issues.append(('그림 침범 %.0f%%' % (frac*100), ln))
    for a in range(len(boxes)):
        for c_ in range(a+1, len(boxes)):
            A, B = boxes[a], boxes[c_]
            if min(A[3], B[3]) - max(A[1], B[1]) > 2 and min(A[4], B[4]) - max(A[2], B[2]) > 2: issues.append(('글자끼리 겹침', A[0]+' | '+B[0]))
    pgn = nz(pg); miss = [r[0] for r in rows if len(nz(r[0])) >= 4 and nz(r[0]) not in pgn]
    json.dump(rows, open(f'{FD}/qa/{fid}_ocr_per_label.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
    return fid, rows, issues, miss

def step2():
    with ProcessPoolExecutor(8) as ex: res = list(ex.map(step2_fig, FIDS))
    out = []
    for fid, rows, issues, miss in res:
        low = [r for r in rows if r[2] < 0.85]
        out.append(f'## {fid}  라벨 줄 {len(rows)} · 유사도 평균 {np.mean([r[2] for r in rows]):.3f} · 0.85 미만 {len(low)} · 페이지 OCR에 줄 전체가 안 잡힘 {len(miss)} · 그림 침범/겹침/가장자리 지적 {len(issues)}')
        for r in sorted(low, key=lambda r: r[2]): out.append(f'   저유사도 {r[2]:.2f} 기대={r[0]!r} OCR={r[1]!r}')
        for k, s in issues: out.append(f'   지적 {k}: {s}')
    txt = '\n'.join(out); open(f'{FD}/qa/step2_ocr_summary.txt', 'w', encoding='utf8').write(txt); print(txt)

if STEP in ('all', 'step1'): step1()
if STEP in ('all', 'step2'): step2()
