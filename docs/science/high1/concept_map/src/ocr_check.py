# -*- coding: utf-8 -*-
"""검수 2단계: 완성본 PNG를 tesseract(kor+eng)로 읽어 labels와 비교한다.
 (가) 라벨 한 줄씩 잘라 OCR → 기대 문자열과 유사도 비교
 (나) 페이지 전체 OCR → 라벨 줄이 페이지 어딘가에 나타나는지 확인
 (다) 글자 영역 안에 base 그림(도형·점 등)이 침범했는지 픽셀로 확인 + 글자끼리 겹침 확인"""
import json, re, sys, os, subprocess, difflib, unicodedata
import numpy as np
from PIL import Image, ImageOps
sys.path.insert(0, os.path.dirname(__file__))
from maplib import label_boxes, W
FID = os.environ.get('MAPID', 'FG-H1S2-02-MAP'); D = '/workspace/h1s2/concept_map'
env = dict(os.environ, LD_LIBRARY_PATH='/workspace/tess_local/root/usr/lib/x86_64-linux-gnu',
           TESSDATA_PREFIX='/workspace/tess_local/root/usr/share/tesseract-ocr/5/tessdata')
TESS = '/workspace/tess_local/root/usr/bin/tesseract'
lab = json.load(open(f'{D}/labels/{FID}.json', encoding='utf8')); H = lab['canvas'][1]
full = Image.open(f'{D}/{FID}.png').convert('RGB')
base = Image.open(f'{D}/base/{FID}.webp').convert('RGB').resize((W, H), Image.LANCZOS)
PLAIN = {**dict(zip('₀₁₂₃₄₅₆₇₈₉', '0123456789')), **dict(zip('⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻', '0123456789+-'))}
def nz(s):
    s = ''.join(PLAIN.get(c, c) for c in unicodedata.normalize('NFC', s))
    s = s.replace('→', '').replace('−', '-').replace('–', '-')
    return re.sub(r'[^0-9A-Za-z가-힣=+]', '', s)    # 공백·구두점·화살표 제외 비교
def ocr(img, psm):
    TMPF = f'/tmp/_o_{os.getpid()}.png'; img.save(TMPF)
    r = subprocess.run([TESS, TMPF, 'stdout', '-l', 'kor+eng', '--psm', str(psm)], capture_output=True, text=True, env=env)
    return r.stdout.strip()

def tl(t):  # PIL 라벨 → 예전 형식 dict
    return dict(s=t['text'], x=t['x']*W, y=t['y']*H, size=t['size']*H, ha=t['ha'], va=t['va'], bold=t['bold'])

rows = []; bad = []
boxes_all = []
for i, t0 in enumerate(lab['labels']):
    t = tl(t0)
    for ln, x0, y0, x1, y1, bl in label_boxes(t, H):
        boxes_all.append((i, ln, x0, y0, x1, y1))
        pad = 14
        crop = full.crop((int(x0)-pad, int(y0)-8, int(x1)+pad, int(y1)+8))
        arr = np.asarray(crop).astype(int)
        from PIL import ImageColor
        tc = np.array(ImageColor.getrgb(t0['color']))
        # 글자색에 가까운 화소만 검정으로, 나머지는 흰색으로 (OCR이 색 배경에 흔들리지 않게)
        m = np.abs(arr - tc).max(axis=2) < 90
        bw = Image.fromarray(np.where(m, 0, 255).astype('uint8'))
        bw = bw.resize((bw.width*3, bw.height*3), Image.LANCZOS)
        bw = ImageOps.expand(bw, border=30, fill=255)
        gray = crop.resize((crop.width*3, crop.height*3), Image.LANCZOS).convert('L')
        g2 = ImageOps.expand(gray, border=30, fill=int(np.median(np.asarray(gray)[:3])))
        cands = [ocr(bw, 7), ocr(g2, 7), ocr(bw, 13), ocr(g2, 13)]
        exp = nz(ln)
        best = max(cands, key=lambda c: difflib.SequenceMatcher(None, nz(c), exp).ratio())
        ratio = difflib.SequenceMatcher(None, nz(best), exp).ratio()
        rows.append((i, ln, best.replace('\n', ' '), ratio))
json.dump(rows, open(f'{D}/qa/{FID}_ocr_per_label.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
print('라벨 줄', len(rows), ' 유사도 평균 %.3f' % np.mean([r[3] for r in rows]))
low = [r for r in rows if r[3] < 0.85]
print('유사도 0.85 미만:', len(low))
for r in sorted(low, key=lambda r: r[3]): print('  %.2f 기대=%r OCR=%r' % (r[3], r[1], r[2]))

# (나) 페이지 전체
pg = ''
for psm in (11, 6):
    pg += '\n' + ocr(full.resize((W*1, H*1)), psm)
open(f'{D}/qa/{FID}_ocr_page.txt', 'w', encoding='utf8').write(pg)
pgn = nz(pg)
miss = [r[1] for r in rows if len(nz(r[1])) >= 4 and nz(r[1]) not in pgn]
print('\n페이지 전체 OCR에서 줄 전체가 그대로 안 잡힌 라벨(첨자·작은 글자 오인식 포함):', len(miss))

# (다) base 침범 검사 + 글자끼리 겹침
b = np.asarray(base).astype(int); issues = []
for (i, ln, x0, y0, x1, y1) in boxes_all:
    if x0 < 10 or x1 > W-10 or y0 < 6 or y1 > H-6: issues.append(('가장자리', ln))
    reg = b[max(int(y0)+3, 0):int(y1)-3, max(int(x0)+2, 0):int(x1)-2].reshape(-1, 3)
    if reg.size == 0: continue
    med = np.median(reg, axis=0); frac = (np.abs(reg-med).max(axis=1) > 40).mean()
    if frac > 0.02: issues.append(('그림 침범 %.0f%%' % (frac*100), ln))
for a in range(len(boxes_all)):
    for c_ in range(a+1, len(boxes_all)):
        A, B = boxes_all[a], boxes_all[c_]
        ox = min(A[4], B[4]) - max(A[2], B[2]); oy = min(A[5], B[5]) - max(A[3], B[3])
        if ox > 2 and oy > 2: issues.append(('글자끼리 겹침', A[1] + ' | ' + B[1]))
print('\n그림 침범·겹침·가장자리 검사 지적:', len(issues))
for k, s in issues: print('  ', k, s)
